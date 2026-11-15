# SmartWaste IoT Telemetry Subsystem
## FPT University HCM - PRJ301 (Fall 2026)

This directory contains the IoT hardware firmware and helper utilities for the SmartWaste real-time waste bin monitoring system.

---

## 📌 Selected Official Firmware: `SmartWaste_ESP32`

The official and only supported firmware sketch for this project is:
👉 **[`SmartWaste_ESP32/SmartWaste_ESP32.ino`](SmartWaste_ESP32/SmartWaste_ESP32.ino)**

### Why ESP32 NodeMCU?
- **Direct Wi-Fi Connectivity**: The ESP32 communicates directly with the Tomcat backend via HTTP REST POST (`/SmartWaste/api/bin/update-fill`) over Wi-Fi without requiring an intermediary host PC bridge or serial tethering.
- **Dual Telemetry Modes**: In addition to direct Wi-Fi HTTP transmission, it outputs structured JSON over Serial (`115200` baud), allowing optional offline USB debugging with `iot_bridge.ps1` / `iot_bridge.py`.

*(Note: The legacy duplicate sketch for Arduino Uno has been decommissioned to maintain a clean codebase.)*

---

## 🔌 Hardware Wiring & Pinout

| HC-SR04 Sensor Pin | ESP32 NodeMCU Pin | Wire Color | Notes |
|---|---|---|---|
| **VCC** | **5V / VIN** | Red | 5V DC power supply |
| **GND** | **GND** | Black | Common ground |
| **TRIG** | **GPIO 5** (D5) | Blue / Yellow | 10µs ultrasonic trigger pulse |
| **ECHO** | **GPIO 18** (D18) | Green / White | Ultrasonic echo return pulse |

---

## ⚙️ Configuration & Secrets Management

Network credentials (Wi-Fi SSID, password) and the server URL are decoupled into a dedicated header file:

1. Locate the template: [`SmartWaste_ESP32/secrets.example.h`](SmartWaste_ESP32/secrets.example.h)
2. Create your local `secrets.h` file:
   ```bash
   cp iot/SmartWaste_ESP32/secrets.example.h iot/SmartWaste_ESP32/secrets.h
   ```
3. Update `secrets.h` with your network settings:
   ```cpp
   const char* WIFI_SSID     = "Your_WiFi_Name";
   const char* WIFI_PASSWORD = "Your_WiFi_Password";
   const char* SERVER_URL    = "http://<YOUR_COMPUTER_IP>:8080/SmartWaste/api/bin/update-fill";
   ```
4. `secrets.h` is protected by `.gitignore` and will never be committed to Git.

---

## 📏 Measurement & Calibration Principle

- **Bin Depth (`BIN_DEPTH_CM`)**: `15.0 cm` (Lid sensor to empty bin bottom)
- **Sensor Blind Spot (`MIN_DIST_CM`)**: `2.0 cm` (Obstacle within $\le 2.0\text{ cm}$ indicates $100\%$ full / overflow)
- **Calculation Formula**:
  $$\text{FillLevel} = \frac{\text{BIN\_DEPTH\_CM} - \text{MeasuredDistance}}{\text{BIN\_DEPTH\_CM} - \text{MIN\_DIST\_CM}} \times 100\%$$
- **Sampling**: Takes 3 consecutive ultrasonic samples every 3 seconds to filter ambient acoustic noise.

---

## 🛠️ Helper Utilities

### ⚠️ Important Notice on `iot_bridge.py` (Exam & Lab Environment Notice):
- [`iot_bridge.py`](iot_bridge.py) is an **optional fallback tool** designed to read Serial data from a USB COM port and forward it via HTTP POST, originally designed for microcontrollers **lacking Wi-Fi connectivity** (such as Arduino Uno).
- This script requires a **Python 3** environment with third-party libraries `pyserial` and `requests` (`pip install pyserial requests`).
- **In examination or laboratory environments (without Python pre-installed):** The project **DOES NOT** require running this script because the official **ESP32 NodeMCU microcontroller automatically transmits telemetry packets directly over Wi-Fi** to the Tomcat backend (`/SmartWaste/api/bin/update-fill`).
- If Wi-Fi is restricted in the exam room and direct USB cable telemetry is mandatory, use [`iot_bridge.ps1`](iot_bridge.ps1) instead (built with pure PowerShell and .NET `System.IO.Ports.SerialPort`, executing natively on Windows with zero external dependencies).

### Helper Utilities Directory:
- [`iot_bridge.ps1`](iot_bridge.ps1): Native PowerShell USB Serial-to-HTTP bridge (zero Python dependency, lab/exam machine ready).
- [`iot_bridge.py`](iot_bridge.py): Python USB Serial-to-HTTP bridge (optional reference tool for non-Wi-Fi boards).
- [`simulate_test.ps1`](simulate_test.ps1): Automated IoT telemetry simulation script (generates randomized or scripted fill-level readings to validate backend APIs and dashboard interfaces without physical hardware).
