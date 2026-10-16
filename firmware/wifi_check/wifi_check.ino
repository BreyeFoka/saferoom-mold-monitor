#include <WiFi.h>
#include <HTTPClient.h>
#include <DHT.h>
// DHT Sensor Configuration
#define DHTPIN 17
#define DHTTYPE DHT11
DHT dht(DHTPIN, DHTTYPE);

// Wi-Fi settings live in secrets.h (git-ignored).
#include "secrets.h"

const char* ssid = WIFI_SSID;
const char* password = WIFI_PASSWORD;

// A simple open API endpoint that returns a test JSON object
const char* apiEndpoint = "https://jsonplaceholder.typicode.com/todos/1";

void setup() {
  Serial.begin(115200);

  // Initialize the DHT sensor
  dht.begin();

  WiFi.begin(ssid, password);
  while (WiFi.status() != WL_CONNECTED) {
    delay(500);
    Serial.print(".");
  }
  Serial.println("\nConnected to Wi-Fi");
  Serial.print("IP Address: ");
  Serial.println(WiFi.localIP());
}

void loop() {
  // Read temperature as Celsius and humidity
  float humidity = dht.readHumidity();
  float temperature = dht.readTemperature();

  // Check if any reads failed and print an error if so
  if (isnan(humidity) || isnan(temperature)) {
    Serial.println("Failed to read from DHT sensor!");
  } else {
    // Print the sensor readings to the Serial monitor
    Serial.print("Humidity: ");
    Serial.print(humidity);
    Serial.print("%  Temperature: ");
    Serial.print(temperature);
    Serial.println("°C");
  }

//  if (WiFi.status() == WL_CONNECTED) {
//    HTTPClient http;

//    Serial.println("Making HTTP GET request...");

    // 1. Initialize the connection to the endpoint
//    http.begin(apiEndpoint);
//
//    // 2. Execute the GET request
//    int httpResponseCode = http.GET();
//
//    // 3. Check the response
//    if (httpResponseCode > 0) {
//      Serial.print("HTTP Response code: ");
//      Serial.println(httpResponseCode);
//
//      // 4. Retrieve and print the JSON payload
//      String payload = http.getString();
//      Serial.println("Response Payload: ");
//      Serial.println(payload);
//    } else {
//      Serial.print("Error on HTTP request. Code: ");
//      Serial.println(httpResponseCode);
//    }
//
//    // 5. Close the connection to free up memory
//    http.end();
//  } else {
//    Serial.println("WiFi Disconnected");
//  }

  // Wait 10 seconds before reading the sensor and making the next request.
  // The DHT11 is a slow sensor and requires at least 2 seconds between reads.
  delay(2000);
}
