# mold_detectiom

A new Flutter project.

## Operational Rules

- Alert and detection rules for app + ESP32: see ALERT_RULES.md

## ESP32 Actuator Control (Fan + Humidifier)

The app can now send ON/OFF commands from the Devices screen to an internet endpoint that your ESP32 listens to (directly or through your backend relay).

### 1) Start the app with command endpoint config

```bash
flutter run \
  --dart-define=ESP_API_BASE_URL=https://your-domain-or-ip \
  --dart-define=ESP_COMMAND_PATH=/api/actuators/command \
  --dart-define=ESP_NODE_ID=esp32-room-1 \
  --dart-define=ESP_API_TOKEN=your-shared-token
```

If `ESP_API_BASE_URL` is not set, toggles still change in the UI but no real command is sent.

### 2) Command payload sent by the app

`POST {ESP_API_BASE_URL}{ESP_COMMAND_PATH}`

```json
{
  "nodeId": "esp32-room-1",
  "actuator": "fan",
  "command": "ON",
  "requestedAt": "2026-06-29T10:00:00.000Z",
  "source": "mobile-app"
}
```

For the second toggle, `actuator` is `humidifier`.

### 3) ESP32-side expectation

Your ESP32 firmware should accept these commands and map them to GPIO control for the relay/transistor driving the fan and humidifier.

Recommended minimum behavior:

- Validate `Authorization: Bearer <token>` if used.
- Validate `nodeId` before applying a command.
- Switch GPIO HIGH/LOW based on `command`.
- Return HTTP `200` with an acknowledgement body.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
