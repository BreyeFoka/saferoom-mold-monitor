# Alert Detection, Issuing, and Notification Rules

This document defines the operational rules for environmental risk detection and alert notification handling across:
- ESP32 edge node
- Mobile application

It is designed to work with the current architecture where:
- ESP32 reads sensors and pushes telemetry to Firestore
- Mobile app fetches telemetry, manages per-room settings, and sends actuator commands

## 1. Identity and Scope Rules

1. Each phone install must have a unique phone ID.
2. Each room must have a unique room ID in app storage.
3. Each room must map to one ESP node ID.
4. All alerts must be scoped by room ID and node ID.
5. Alert deduplication must be performed per room and per alert type.

## 2. Severity Model

Use three levels:

- SAFE: all monitored metrics are below warning thresholds.
- WARNING: one or more metrics exceed configured thresholds but not high-risk thresholds.
- HIGH_RISK: one or more metrics exceed high-risk thresholds or persist in warning too long.

## 3. Sensor Validity Rules (ESP32)

Before any risk decision:

1. Reject NaN, inf, or missing readings.
2. Reject out-of-range values:
   - Temperature: below -20 C or above 80 C
   - Humidity: below 0% or above 100%
3. If a reading is invalid:
   - do not emit a risk transition from that sample
   - emit a diagnostic status event with reason invalid_reading
4. If invalid readings continue for 3 consecutive cycles, emit a sensor_fault warning event.

## 4. Detection Rules (ESP32 edge)

Sampling baseline:

1. Sensor sample interval: 5 seconds.
2. Risk evaluation window: last 3 valid samples.
3. Use median of the 3 samples per metric to reduce spikes.

Threshold sources:

1. Primary: per-room thresholds configured from app.
2. Fallback: default thresholds if room config is unavailable.

Recommended default thresholds:

- Max temperature: 35 C
- Max humidity: 70%
- Max CO2: 1000 ppm
- Max AQI: 100

High-risk thresholds:

- Temperature high-risk: maxTemperature + 5 C
- Humidity high-risk: maxHumidity + 10%
- CO2 high-risk: maxCO2 + 300 ppm
- AQI high-risk: maxAqi + 40

State transition rules:

1. SAFE to WARNING:
   - any metric exceeds max threshold for 2 consecutive evaluations.
2. WARNING to HIGH_RISK:
   - any metric exceeds high-risk threshold for 1 evaluation, or
   - warning remains active for 3 minutes continuously.
3. WARNING to SAFE:
   - all metrics stay below max threshold minus hysteresis for 2 consecutive evaluations.
4. HIGH_RISK to WARNING:
   - no metrics exceed high-risk threshold for 2 consecutive evaluations, but at least one metric still above max threshold.
5. HIGH_RISK to SAFE:
   - all metrics below max threshold minus hysteresis for 3 consecutive evaluations.

Hysteresis:

- Temperature hysteresis: 1.0 C
- Humidity hysteresis: 3%
- CO2 hysteresis: 80 ppm
- AQI hysteresis: 8

## 5. Local Actuation Rules (ESP32)

Actuator policy for fan and humidifier:

1. On WARNING:
   - Fan: ON
   - Humidifier: OFF if humidity exceeded threshold, otherwise no change
2. On HIGH_RISK:
   - Fan: ON
   - Humidifier: OFF
3. On SAFE for 2 minutes stable:
   - Return actuators to last user-intended state stored for room

Manual override rules:

1. A manual app command has precedence for 10 minutes unless safety lock is triggered.
2. Safety lock triggers when HIGH_RISK persists over 5 minutes.
3. During safety lock:
   - hazardous commands are rejected, for example turning fan OFF while humidity remains high-risk.

## 6. Alert Issuing Rules (ESP32)

ESP32 should issue an alert event whenever there is:

1. Risk state transition.
2. Sensor fault entering or clearing.
3. Safety lock entering or clearing.
4. Manual command rejection due to safety lock.

Alert event payload fields:

- eventId
- nodeId
- roomId if available on edge, otherwise empty
- severity
- riskState
- triggerMetric list
- snapshot values
- timestamp UTC
- source value esp32

Deduplication rule:

- Do not emit the same transition event more than once in 60 seconds.

## 7. Notification Rules (Mobile App)

The app decides when and how to notify users.

Notification channels:

1. In-app timeline item (always when event accepted).
2. Push notification if room setting Push on HIGH RISK is enabled.
3. Sound if room setting Alert sound is enabled and app is foreground.

Push rules:

1. HIGH_RISK transition: immediate push.
2. WARNING transition: optional push, disabled by default.
3. SAFE recovery after HIGH_RISK: send single recovery push.

Cooldown and dedup:

1. Same room + same severity + same trigger metrics:
   - suppress repeated push within 10 minutes.
2. HIGH_RISK reminders:
   - send at most once every 15 minutes while unresolved.

Escalation rules:

1. If HIGH_RISK lasts longer than 20 minutes:
   - issue escalated notification text with urgent label.
2. If HIGH_RISK lasts longer than 60 minutes:
   - issue hourly reminder until cleared.

## 8. Multi-Room Notification Rules

1. Notifications must include room name and node ID.
2. Badge count is aggregate unread alerts across all rooms.
3. In-room screen views only show alerts for selected room by default.
4. Global Alerts screen can filter by room and severity.
5. Acknowledging an alert in one room must not affect alerts in other rooms.

## 9. Storage Rules

On mobile app:

1. Persist phone ID once and never rotate automatically.
2. Persist per-room:
   - thresholds
   - push and sound settings
   - actuator last intended state
   - last acknowledged alert timestamp
3. Persist selected room ID.

On backend and telemetry stream:

1. Every alert and command acknowledgement should include room and node identities.
2. Timestamps must be UTC ISO-8601.

## 10. Reliability and Offline Rules

1. If app is offline:
   - queue manual actuator commands with timestamp and room ID
   - replay in order when online
2. If ESP32 loses internet:
   - continue local detection and local actuation
   - buffer recent alert transitions up to fixed capacity and flush when reconnected
3. If app data feed is stale for more than 60 seconds:
   - show stale-data banner in room dashboard

## 11. Security Rules

1. All command requests must include bearer token.
2. ESP32 must validate node ID and authorization token.
3. Reject malformed command payloads with 400 status.
4. Reject unauthorized requests with 401 status.
5. Never allow wildcard room routing from app to edge.

## 12. Minimum Acceptance Tests

ESP32 detection tests:

1. SAFE to WARNING transition occurs only after required consecutive evaluations.
2. WARNING to SAFE uses hysteresis and does not flap.
3. HIGH_RISK immediate trigger works on threshold breach.
4. Sensor fault warning appears after 3 invalid cycles.

App notification tests:

1. HIGH_RISK push sent once immediately.
2. Duplicate HIGH_RISK push suppressed inside cooldown.
3. Recovery push sent when returning to SAFE.
4. Room A alerts do not appear as Room B alerts.

Persistence tests:

1. Phone ID remains stable after app restart.
2. Added room remains after app restart.
3. Per-room thresholds and toggles remain after restart.

## 13. Current Implementation Mapping

Already implemented in project:

1. Unique phone ID persistence.
2. Multi-room storage and room selection.
3. Per-room threshold and setting persistence.
4. ESP32 command endpoint for fan and humidifier with node ID and optional token checks.

Still to implement for full compliance with this document:

1. Explicit ESP32 risk state machine and transition event publishing.
2. App-side notification cooldown and escalation scheduler.
3. Room-based alert filtering backed by persisted/remote alert records.
4. Offline command queue and replay.
