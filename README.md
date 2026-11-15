# SmartWaste - Smart Waste Bin Monitoring and Collection System
## FPT University HCMC - PRJ301 (Java Web Application Development)

An enterprise-grade IoT-enabled smart waste monitoring, management, and dispatch platform integrated with real-time GIS mapping for FPT University HCMC Campus.

---

## 📂 Project Structure

The project has been organized to provide clear navigation for evaluation and ongoing development:

```
Final_Project/
├── src/                      # Java EE source code (Controllers, DAOs, Models, Filters, Utils)
├── web/                      # Web presentation layer (JSP views, CSS, JavaScript, assets, WEB-INF, web.xml)
├── lib/                      # Bundled dependencies (JARs: JSTL, Microsoft JDBC Driver for SQL Server, etc.)
├── iot/                      # IoT microcontroller & telemetry subsystem
│   ├── SmartWaste_ESP32/     # Official firmware (ESP32 NodeMCU + HC-SR04 direct Wi-Fi HTTP telemetry)
│   │   ├── SmartWaste_ESP32.ino
│   │   └── secrets.example.h # Decoupled Wi-Fi and server configuration template
│   ├── README.md             # Hardware pinout and flashing documentation
│   ├── iot_bridge.ps1        # Fallback USB Serial-to-HTTP bridge (PowerShell, zero Python dependency)
│   ├── iot_bridge.py         # Optional USB Serial-to-HTTP bridge (Python - for non-Wi-Fi boards)
│   └── simulate_test.ps1     # Automated IoT telemetry simulation script
├── test/                     # Unit test suites
├── nbproject/                # NetBeans project configuration
├── docs/                     # Project documentation and reports
│   ├── images/               # Architectural diagrams, measurement principles, flowcharts
│   ├── report/               # Final academic report (SmartWaste_FinalReport.docx)
│   ├── 01_INSTALLATION_GUIDE.md
│   ├── 02_ROLE_FUNCTIONAL_SPEC.md
│   ├── 03_DATABASE_SCHEMA_ERD.md
│   ├── 04_DEMO_SCRIPT.md
│   └── 05_TEST_CASES_REPORT.md
├── 01_schema.sql             # Database schema initialization script (18 normalized tables)
├── 02_sample_data.sql        # Standardized sample dataset and RBAC accounts
├── 03_test_queries.sql       # Relational integrity and query verification script
├── build.xml                 # Apache Ant build script
└── .gitignore                # Git exclusions (build/, dist/, secrets.h, temporary files)
```

---

## 🚀 Quick Start Guide for Evaluators

1. **Database Setup**: Execute SQL scripts in the following order:
   - `01_schema.sql` (Creates tables & foreign key constraints)
   - `02_sample_data.sql` (Seeds sample data & 8 verified RBAC accounts)
2. **Database Credentials (Adapting for Different Environments)**:
   - Default configuration: **User `sa` / Password `12345`** (port `1433`).
   - If your SQL Server instance uses different credentials, adjust [`src/java/dao/DBContext.java`](src/java/dao/DBContext.java) as detailed in the [Database Credentials](#-database-connection-credentials) section prior to compilation.
3. **Application Deployment**:
   - Open the project in **NetBeans IDE 8.2 / Apache NetBeans 12+**.
   - Configure the **Apache Tomcat 9.0.x** server runtime.
   - Right-click the project node and select **Clean and Build**.
   - Select **Run** (or press `F6`).
4. **Verified Sample Accounts (Default Password: `123456`)**:
   - Super Admin: `superadmin@smartwaste.com`
   - Campus Admin: `admin@smartwaste.com`
   - Area Manager: `manager@smartwaste.com`
   - Area Supervisor: `supervisor@smartwaste.com`
   - Collection Staff: `staff1@smartwaste.com`
   - Field Technician: `tech@smartwaste.com`
   - Independent Auditor: `auditor@smartwaste.com`
   - Campus Citizen: `citizen1@smartwaste.com`

---

## 🗄️ Database Connection Credentials

All Microsoft SQL Server connection settings are centralized in a single file:
👉 **[`src/java/dao/DBContext.java`](src/java/dao/DBContext.java)**

The demo repository maintains default lab credentials for rapid evaluation:
```java
private static final String URL =
    "jdbc:sqlserver://localhost:1433;databaseName=SmartWasteDB";
private static final String USER = "sa";
private static final String PASS = "12345";
```

### 📝 Updating Credentials for Other Machines:
1. Open [`src/java/dao/DBContext.java`](src/java/dao/DBContext.java).
2. Adjust the constants to match your local SQL Server instance:
   - **`USER`**: SQL Server username (default: `"sa"`).
   - **`PASS`**: SQL Server password (default: `"12345"`).
   - **`URL`**: JDBC connection URL:
     - Default port 1433: `"jdbc:sqlserver://localhost:1433;databaseName=SmartWasteDB"`
     - Custom port (e.g., 14330): `"jdbc:sqlserver://localhost:14330;databaseName=SmartWasteDB"`
     - SQL Server Express named instance: `"jdbc:sqlserver://localhost;instanceName=SQLEXPRESS;databaseName=SmartWasteDB"`
3. **Save the file** and execute **Clean and Build** in NetBeans before launching the application.

---

## 📡 IoT Telemetry Configuration (ESP32 Firmware)

- **Official Firmware Sketch:** [`iot/SmartWaste_ESP32/SmartWaste_ESP32.ino`](iot/SmartWaste_ESP32/SmartWaste_ESP32.ino).
- **Telemetry Mechanism:** The ESP32 node transmits HTTP POST telemetry packets directly over Wi-Fi to Apache Tomcat (`/SmartWaste/api/bin/update-fill`).
- **Lab & Examination Environment Notes:**
   - `iot/iot_bridge.py` is an **optional fallback** bridge for non-Wi-Fi microcontrollers requiring Python and `pyserial`/`requests`.
   - On **standard exam machines (without Python)**: The project **does NOT require `iot_bridge.py`** because the ESP32 communicates autonomously via Wi-Fi.
   - To simulate sensor telemetry without physical hardware, execute the included PowerShell script [`iot/simulate_test.ps1`](iot/simulate_test.ps1).
- **Firmware Flashing Steps:**
   1. Copy `iot/SmartWaste_ESP32/secrets.example.h` to `secrets.h`.
   2. Configure Wi-Fi SSID, password, and the host Tomcat server IP.
   3. Open the sketch in Arduino IDE with the ESP32 board package installed, and flash the microcontroller.

For detailed documentation, refer to [`docs/`](docs/) and [`iot/`](iot/).
