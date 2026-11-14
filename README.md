# SmartWaste - Smart Waste Bin Monitoring and Collection System
## FPT University HCM - PRJ301 (Java Web Application Development)

Hệ thống quản lý, giám sát và thu gom rác thông minh tích hợp cảm biến IoT và bản đồ số tại cơ sở Đại học FPT TP.HCM.

---

## 📂 Cấu trúc thư mục dự án (Project Structure)

Dự án đã được dọn dẹp gọn gàng nhằm giúp người chấm và phát triển dễ dàng định vị mã nguồn:

```
Final_Project/
├── src/                      # Mã nguồn Java chính (Controllers, DAOs, Models, Filters, Utils)
├── web/                      # Giao diện Web (JSP views, CSS, JavaScript, assets, WEB-INF, web.xml)
├── lib/                      # Các thư viện phụ thuộc (JARs: JSTL, JDBC SQL Server, ...)
├── iot/                      # Phân hệ vi điều khiển IoT & Telemetry
│   ├── SmartWaste_ESP32/     # Firmware chính thức duy nhất (ESP32 + HC-SR04 gửi HTTP Wi-Fi)
│   │   ├── SmartWaste_ESP32.ino
│   │   └── secrets.example.h # Mẫu cấu hình Wi-Fi và server endpoint (bảo mật)
│   ├── README.md             # Hướng dẫn đấu nối và nạp firmware ESP32
│   ├── iot_bridge.ps1        # Cầu nối USB Serial dự phòng (PowerShell, không cần Python)
│   ├── iot_bridge.py         # Cầu nối USB Serial tuỳ chọn (Python - chỉ cho bo không có Wi-Fi)
│   └── simulate_test.ps1     # Giả lập viễn trắc IoT tự động
├── test/                     # Kiểm thử đơn vị (Unit Tests)
├── nbproject/                # Cấu hình dự án NetBeans
├── docs/                     # Toàn bộ tài liệu hướng dẫn và báo cáo
│   ├── images/               # Sơ đồ kiến trúc, nguyên lý đo lường, quy trình hệ thống
│   ├── report/               # Báo cáo tổng kết dự án (SmartWaste_FinalReport.docx)
│   ├── 01_INSTALLATION_GUIDE.md
│   ├── 02_ROLE_FUNCTIONAL_SPEC.md
│   ├── 03_DATABASE_SCHEMA_ERD.md
│   ├── 04_DEMO_SCRIPT.md
│   └── 05_TEST_CASES_REPORT.md
├── 01_schema.sql             # Kịch bản khởi tạo CSDL (18 bảng)
├── 02_sample_data.sql        # Kịch bản dữ liệu mẫu chuẩn hóa
├── 03_test_queries.sql       # Kịch bản truy vấn kiểm thử CSDL
├── build.xml                 # Cấu hình build Ant / NetBeans
└── .gitignore                # Bỏ qua build/, dist/, secrets.h, private/ và file tạm
```

---

## 🚀 Hướng dẫn nhanh cho người chấm (Quick Start)

1. **Cơ sở dữ liệu (Database)**: Chạy lần lượt các script SQL theo thứ tự:
   - `01_schema.sql` (Tạo bảng & quan hệ)
   - `02_sample_data.sql` (Chèn dữ liệu mẫu & 8 tài khoản mẫu)
2. **Khởi chạy ứng dụng**:
   - Mở dự án bằng **NetBeans IDE 8.2 / Apache NetBeans 12+**.
   - Cấu hình server **Apache Tomcat 9.0.x**.
   - Chuột phải vào project chọn **Clean and Build** (các thư mục `build/` và `dist/` sẽ tự động được sinh khi build).
   - Chọn **Run**.
3. **Tài khoản đăng nhập mẫu (Mật khẩu: `123456`)**:
   - Super Admin: `superadmin@smartwaste.com`
   - Campus Admin: `admin@smartwaste.com`
   - Area Manager: `manager@smartwaste.com`
   - Area Supervisor: `supervisor@smartwaste.com`
   - Collection Staff: `staff1@smartwaste.com`
   - Field Technician: `tech@smartwaste.com`
   - Independent Auditor: `auditor@smartwaste.com`
   - Campus Citizen: `citizen1@smartwaste.com`

---

## 📡 Cấu hình viễn trắc IoT (ESP32 Firmware)

- **Bản sketch chính thức:** [`iot/SmartWaste_ESP32/SmartWaste_ESP32.ino`](iot/SmartWaste_ESP32/SmartWaste_ESP32.ino).
- Bản sketch cũ trùng lặp (Arduino Uno) đã được loại bỏ để thống nhất cấu trúc.
- **Cơ chế gửi dữ liệu:** Mạch ESP32 gửi gói tin HTTP POST trực tiếp qua Wi-Fi về Tomcat (`/SmartWaste/api/bin/update-fill`).
- **Lưu ý về môi trường máy phòng thi:**
  - `iot/iot_bridge.py` là **công cụ tuỳ chọn** ban đầu dùng làm cầu nối Serial sang HTTP cho các bo mạch không có Wi-Fi, yêu cầu cài đặt Python và thư viện `pyserial`, `requests`.
  - Trên **máy phòng thi (không cài Python)**: Dự án **hoàn toàn không cần đến `iot_bridge.py`** vì ESP32 truyền dữ liệu độc lập qua sóng Wi-Fi.
  - Nếu cần giả lập dữ liệu trên máy thi mà không có phần cứng, có thể chạy kịch bản PowerShell có sẵn [`iot/simulate_test.ps1`](iot/simulate_test.ps1).
- **Để nạp code:**
  1. Sao chép `iot/SmartWaste_ESP32/secrets.example.h` thành `secrets.h`.
  2. Điền SSID, mật khẩu Wi-Fi và IP máy chủ Tomcat.
  3. Mở bằng Arduino IDE, cài ESP32 Board package và nạp vào ESP32.

Chi tiết xem tại thư mục [`docs/`](docs/) và [`iot/`](iot/).
