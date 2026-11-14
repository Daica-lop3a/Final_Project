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
├── iot/                      # Mã nguồn vi điều khiển / telemetry IoT (ESP8266/ESP32, HC-SR04)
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
└── .gitignore                # Bỏ qua build/, dist/, private/ và file tạm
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

Chi tiết xem tại thư mục [`docs/`](docs/).
