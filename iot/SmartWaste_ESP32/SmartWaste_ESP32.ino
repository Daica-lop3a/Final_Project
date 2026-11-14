/*
 * =========================================================================
 * SMARTWASTE IOT SENSOR - ESP32 DIRECT WI-FI TELEMETRY
 * Project: Smart Waste Management System (FPT University HCM - PRJ301)
 * Hardware: ESP32 NodeMCU (WROOM-32) + HC-SR04 Ultrasonic Sensor
 * Target API: POST http://<SERVER_IP>:8080/SmartWaste/api/bin/update-fill
 * =========================================================================
 */

#include <WiFi.h>
#include <HTTPClient.h>

// =========================================================================
// 1. WI-FI & SERVER CREDENTIALS
// =========================================================================
// Credentials are decoupled from source code into secrets.h.
// Copy secrets.example.h to secrets.h and fill in your actual network credentials.
#if __has_include("secrets.h")
#include "secrets.h"
#else
#include "secrets.example.h"
#endif

// =========================================================================
// 2. DEMO WASTE BIN SPECIFICATIONS & CALIBRATION PARAMETERS
// =========================================================================
// Waste bin identifier in SmartWasteDB
const char* BIN_ID        = "BIN-001";

// Bin depth in centimeters (distance from lid-mounted sensor to bin bottom = 15.0 cm)
// When distance >= BIN_DEPTH_CM (empty bin or open space scanning) -> 0% fill level
const float BIN_DEPTH_CM  = 15.0;

// Minimum blind-spot distance for ultrasonic sensor (~2.0 cm from sensor -> 100% full/overflow)
const float MIN_DIST_CM   = 2.0;

// Telemetry reporting interval (3000 ms = 3 seconds per transmission for smooth demo)
const unsigned long SEND_INTERVAL_MS = 3000;
unsigned long lastSendTime = 0;

// =========================================================================
// 3. SENSOR PIN DEFINITIONS (4 WIRES REQUIRED)
// =========================================================================
const int TRIG_PIN = 5;   // Connect to HC-SR04 TRIG pin (GPIO 5 on ESP32)
const int ECHO_PIN = 18;  // Connect to HC-SR04 ECHO pin (GPIO 18 on ESP32)

// =========================================================================
// SYSTEM INITIALIZATION
// =========================================================================
void setup() {
  Serial.begin(115200);
  delay(1000);

  pinMode(TRIG_PIN, OUTPUT);
  pinMode(ECHO_PIN, INPUT);
  digitalWrite(TRIG_PIN, LOW);

  Serial.println("\n=============================================");
  Serial.println("   SMARTWASTE - ESP32 WI-FI IOT SENSOR NODE   ");
  Serial.println("=============================================");

  connectWiFi();
}

// Function to handle Wi-Fi connection
void connectWiFi() {
  Serial.print("[WIFI] Connecting to: ");
  Serial.println(WIFI_SSID);

  WiFi.mode(WIFI_STA);
  WiFi.begin(WIFI_SSID, WIFI_PASSWORD);

  int attempts = 0;
  while (WiFi.status() != WL_CONNECTED && attempts < 20) {
    delay(500);
    Serial.print(".");
    attempts++;
  }

  if (WiFi.status() == WL_CONNECTED) {
    Serial.println("\n[WIFI] Connected successfully!");
    Serial.print("[WIFI] ESP32 IP Address: ");
    Serial.println(WiFi.localIP());
  } else {
    Serial.println("\n[WIFI] Connection failed. Will retry automatically in main loop.");
  }
}

// Function to measure distance using ultrasonic sensor (in centimeters)
float measureDistanceCm() {
  digitalWrite(TRIG_PIN, LOW);
  delayMicroseconds(2);
  digitalWrite(TRIG_PIN, HIGH);
  delayMicroseconds(10);
  digitalWrite(TRIG_PIN, LOW);

  // Measure Echo pulse duration in microseconds (timeout at 30000 us ~ 5 meters)
  long duration = pulseIn(ECHO_PIN, HIGH, 30000);
  if (duration == 0) {
    return -1.0; // Sensor error or out of range
  }

  // Speed of sound: 343 m/s = 0.0343 cm/microsecond
  float distance = (duration * 0.0343) / 2.0;
  return distance;
}

// Function to transmit telemetry directly to SmartWaste server via HTTP POST/GET
void sendDataToSmartWaste(int fillPercent, float distanceCm) {
  if (WiFi.status() != WL_CONNECTED) {
    Serial.println("[WIFI] Connection lost. Attempting reconnection...");
    connectWiFi();
    return;
  }

  HTTPClient http;
  http.begin(SERVER_URL);
  http.addHeader("Content-Type", "application/x-www-form-urlencoded");

  // Standard URL-encoded payload: binID=BIN-001&fillPercent=85
  String postData = "binID=" + String(BIN_ID) + "&fillPercent=" + String(fillPercent);

  Serial.println("[HTTP] Sending payload to: " + String(SERVER_URL));
  Serial.printf("[HTTP] Bin: %s | Fill: %d%% | Distance: %.1f cm\n", BIN_ID, fillPercent, distanceCm);

  int httpResponseCode = http.POST(postData);

  if (httpResponseCode > 0) {
    String response = http.getString();
    Serial.printf("[HTTP] Success (HTTP %d) -> Server response: %s\n", httpResponseCode, response.c_str());
  } else {
    Serial.printf("[HTTP] POST failed (%s), falling back to GET...\n", http.errorToString(httpResponseCode).c_str());
    http.end();
    String getUrl = String(SERVER_URL) + "?" + postData;
    http.begin(getUrl);
    httpResponseCode = http.GET();
    if (httpResponseCode > 0) {
      Serial.printf("[HTTP] GET success (HTTP %d) -> Server response: %s\n", httpResponseCode, http.getString().c_str());
    } else {
      Serial.printf("[HTTP ERROR] Both POST and GET failed! Error: %s (%d)\n", http.errorToString(httpResponseCode).c_str(), httpResponseCode);
    }
  }

  http.end();
}

// =========================================================================
// MAIN EXECUTION LOOP
// =========================================================================
void loop() {
  unsigned long currentMillis = millis();

  if (currentMillis - lastSendTime >= SEND_INTERVAL_MS) {
    lastSendTime = currentMillis;

    // Collect 3 consecutive distance samples to filter noise
    float totalDist = 0.0;
    int validSamples = 0;

    for (int i = 0; i < 3; i++) {
      float d = measureDistanceCm();
      // Accept all valid echo responses within realistic range (< 400 cm / 4 m)
      if (d > 0.0 && d <= 400.0) {
        totalDist += d;
        validSamples++;
      }
      delay(30);
    }

    if (validSamples > 0) {
      float avgDistance = totalDist / validSamples;

      // Calculate fill level percentage based on calibrated depth bounds
      float fill = 0.0;
      if (avgDistance <= MIN_DIST_CM) {
        fill = 100.0; // Obstacle close to sensor face (<= 2.0 cm) -> 100% Full
      } else if (avgDistance >= BIN_DEPTH_CM) {
        fill = 0.0;   // No obstacle or bottom of bin reached -> 0% Empty
      } else {
        fill = ((BIN_DEPTH_CM - avgDistance) / (BIN_DEPTH_CM - MIN_DIST_CM)) * 100.0;
      }

      // Filter slight baseline noise near the bottom (below 3% is treated as 0% empty)
      if (fill <= 3.0) fill = 0.0;
      if (fill > 100.0) fill = 100.0;

      int fillPercent = (int)(fill + 0.5);

      Serial.println("---------------------------------------------");
      Serial.printf("[SENSOR] Measured distance: %.1f cm | Calculated fill level: %d%%\n", avgDistance, fillPercent);

      // Output JSON to Serial for optional USB Bridge monitoring
      Serial.printf("{\"bin_id\":\"%s\",\"distance_cm\":%.1f,\"fill_level\":%d}\n", BIN_ID, avgDistance, fillPercent);

      // Transmit telemetry to server via Wi-Fi
      sendDataToSmartWaste(fillPercent, avgDistance);
    } else {
      Serial.println("[SENSOR WARNING] Failed to read sensor. Check 4-wire connection (VCC 5V, GND, TRIG GPIO5, ECHO GPIO18)!");
    }
  }
}
