# SafeRoom mold monitor

SafeRoom watches the temperature and humidity in a room and warns you when the conditions favour mold. An ESP32 with a DHT11 sensor sends a reading every 5 seconds to Firestore, and a Flutter app shows the current state, the history and alerts.

```
DHT11 sensor ──> ESP32 ──(Wi-Fi, HTTPS)──> Firestore (sensor_data) <── Flutter app
```

## What's in this repo

| Folder | What it is |
| --- | --- |
| `firmware/sensor_to_firestore/` | ESP32 sketch: reads the DHT11, gets the time over NTP, and writes each reading to Firestore through its REST API. |
| `firmware/wifi_check/` | Small ESP32 sketch for checking Wi-Fi, the sensor and outbound HTTPS before flashing the main one. |
| `mobile/` | Flutter app: safe and high-risk dashboards, reading history, devices, alerts and settings. |
| `docs/design/` | UI and wireframe references the app was built from. |

## Hardware

- ESP32 dev board
- DHT11 temperature and humidity sensor, data pin on **GPIO 17**

## Run the firmware

1. Install the Arduino IDE (or arduino-cli) with the ESP32 board package and the **DHT sensor library** by Adafruit.
2. In `firmware/sensor_to_firestore/`, copy `secrets.h.example` to `secrets.h` and fill in your Wi-Fi name, password and Firebase project ID. `secrets.h` is git-ignored.
3. Flash the sketch and open the serial monitor at 115200 baud. You should see a reading and a Firestore response code every 5 seconds.

## Run the app

```bash
cd mobile
flutter pub get
flutter run
```

The Firebase project ID is set in `lib/screens/dashboard_safe_screen.dart` and `lib/screens/history_screen.dart`.

## Known limitations

- **Open database.** The firmware writes and the app reads through Firestore's REST API without authentication, so the `sensor_data` collection only works with open security rules. Anyone who knows the project ID can read or write readings. The next step is a device token for the ESP32 and Firebase Auth in the app.
- **Mold risk is threshold-based.** The app flags risk from humidity and temperature levels; it doesn't model how long a room has stayed damp.
- **DHT11 accuracy** is about ±2 °C and ±5 % humidity. A DHT22 or SHT31 would give steadier readings.
