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

### ⚠️ Lưu ý quan trọng về `iot_bridge.py` (Exam Lab Environment Notice):
- [`iot_bridge.py`](iot_bridge.py) là **công cụ tuỳ chọn (optional fallback)** dùng để đọc dữ liệu Serial từ cổng USB và chuyển tiếp thành HTTP POST, ban đầu thiết kế cho các dòng bo mạch **không có kết nối Wi-Fi** (như Arduino Uno).
- Script này yêu cầu môi trường **Python 3** cùng thư viện bên ngoài `pyserial` và `requests` (`pip install pyserial requests`).
- **Trên máy phòng thi/thực hành (không cài sẵn Python):** Dự án **KHÔNG CẦN** chạy tệp này vì bo mạch chính thức **ESP32 NodeMCU đã tự động gửi thẳng gói tin viễn trắc qua Wi-Fi** tới máy chủ Tomcat (`/SmartWaste/api/bin/update-fill`).
- Nếu trong trường hợp phòng thi không có Wi-Fi và buộc phải dùng cáp USB để nạp số liệu trực tiếp vào máy tính thi, hãy dùng [`iot_bridge.ps1`](iot_bridge.ps1) (sử dụng PowerShell thuần và .NET `System.IO.Ports.SerialPort`, chạy trực tiếp trên Windows mà không cần cài đặt Python hay bất kỳ thư viện ngoài nào).

### Danh mục công cụ phụ trợ:
- [`iot_bridge.ps1`](iot_bridge.ps1): Cầu nối USB Serial sang HTTP bằng PowerShell thuần (không phụ thuộc Python, sẵn sàng cho môi trường máy thi).
- [`iot_bridge.py`](iot_bridge.py): Cầu nối USB Serial sang HTTP bằng Python (chỉ là công cụ tuỳ chọn tham khảo cho bo không có Wi-Fi).
- [`simulate_test.ps1`](simulate_test.ps1): Kịch bản PowerShell giả lập viễn trắc IoT tự động (bắn các giá trị mức rác ngẫu nhiên hoặc theo kịch bản để kiểm thử API và giao diện Dashboard mà không cần phần cứng thực tế).
