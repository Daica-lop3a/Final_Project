# 01. SYSTEM INSTALLATION & DEPLOYMENT GUIDE
## COURSE PROJECT: PRJ301 – FPT UNIVERSITY HO CHI MINH CITY
### SMARTWASTE: IOT-ENABLED SMART WASTE MANAGEMENT SYSTEM (VERSION 2.0 - ESP32 WI-FI)

---

## 1. System Requirements & Prerequisites

The SmartWaste system is developed, benchmarked, and verified on the standard software engineering laboratory environment for PRJ301:
* **Operating System:** Microsoft Windows 10 / 11 (64-bit).
* **Java Core Platform:** Java Development Kit (JDK) 1.8 (Recommended: `jdk1.8.0_172` or `jdk1.8.0_202`).
* **Database Management System:** Microsoft SQL Server 2014 / 2016 / 2017 / 2019 / 2022 (Developer or Express Edition) with **SQL Server and Windows Authentication mode** enabled.
* **Web Application Server:** Apache Tomcat 9.0.x (Benchmarked on: `apache-tomcat-9.0.113`).
* **Integrated Development Environment (IDE):** Apache NetBeans 12+ / NetBeans 8.2 or Eclipse for Enterprise Java Developers.
* **IoT Firmware Toolchain:** Arduino IDE 1.8.x or Arduino IDE 2.x (with the official Espressif ESP32 board package installed).
* **IoT Hardware Components:**
  * **ESP32 NodeMCU (WROOM-32)** development board.
  * **HC-SR04** ultrasonic distance measurement sensor (5V DC).
  * 4x Female-to-Female breadboard jumper wires.
  * Micro-USB data cable (connected to PC or a 5V power adapter).

---

## 2. Microsoft SQL Server Database Setup

The complete relational database `SmartWasteDB` is initialized via structured SQL scripts located in the project root:

```
SmartWaste/
├── 01_schema.sql         # Creates SmartWasteDB and all 18 3NF normalized tables
├── 02_sample_data.sql    # Seeds 8 RBAC roles, 5 campus floors, 12 bins, and default accounts
└── 03_test_queries.sql   # Relational integrity and operational validation queries
```

### Setup Instructions:
1. Open **SQL Server Management Studio (SSMS)**.
2. Connect to the local SQL Server instance using an administrative account via **SQL Server Authentication** (e.g., `sa` / password `12345` or `123456`).
3. Open `01_schema.sql` and click **Execute** (or press `F5`). Verify that SSMS outputs: `Commands completed successfully.`
4. Open `02_sample_data.sql` and click **Execute** (`F5`) to seed master data and initial user accounts (all seeded accounts have default PBKDF2-hashed passwords: `123456`).
5. Open `03_test_queries.sql` and execute the queries to verify table counts, foreign key constraints, and relational integrity.

---

## 3. Java Database Connection Configuration

The centralized JDBC connection parameters are defined in:
`src/java/dao/DBContext.java`

The project ships with standard laboratory credentials (`sa` / `12345`) for immediate execution. When deploying to a different machine, review and update the constants:

```java
package dao;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBContext {
    private static final String URL =
        "jdbc:sqlserver://localhost:1433;databaseName=SmartWasteDB";
    private static final String USER = "sa";       // SQL Server login account
    private static final String PASS = "12345";    // SQL Server password (match your local sa password)

    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(URL, USER, PASS);
    }
}
```

> **Configuration Guidelines for Different Machines:**
> - If your SQL Server `sa` password differs from `12345`, modify the `PASS` constant.
> - If SQL Server uses a custom port (e.g., `14330`) or a named instance (e.g., `SQLEXPRESS`), update the `URL` connection string accordingly.
> - The official Microsoft JDBC driver `sqljdbc4.jar` is pre-bundled in `lib/` and `web/WEB-INF/lib/`.
> - Always perform **Clean and Build** in NetBeans after editing this file to recompile the class binaries.

---

## 4. Java Web Backend Build & Deployment (Apache Tomcat 9)

### Option 1: Deployment via Apache NetBeans IDE
1. Open NetBeans IDE, navigate to **File** &rarr; **Open Project...**, and select the `SmartWaste` directory.
2. Right-click on the `SmartWaste` project node and select **Clean and Build**.
3. Right-click on the project and select **Run** (or press `F6`). NetBeans will automatically package the WAR archive, deploy it to the configured Tomcat server, and launch the default browser at:
   `http://localhost:8080/SmartWaste/`

### Option 2: Command-Line Ant Build & Standalone Apache Tomcat 9
1. Open a PowerShell terminal in the project root and invoke the Apache Ant build script:
   ```powershell
   $env:JAVA_HOME = "C:\Program Files\Java\jdk1.8.0_172"
   & "C:\Program Files\NetBeans-13\netbeans\extide\ant\bin\ant.bat" -f build.xml dist
   ```
2. The packaged web application archive `SmartWaste.war` will be generated in `dist/SmartWaste.war`.
3. Copy `SmartWaste.war` into the Tomcat `webapps` directory:
   `C:\tomcat\apache-tomcat-9.0.113\webapps\SmartWaste.war`
4. Start Apache Tomcat using the startup script:
   `C:\tomcat\apache-tomcat-9.0.113\bin\startup.bat`
5. Access the application in any modern web browser: `http://localhost:8080/SmartWaste/`

---

## 5. ESP32 IoT Firmware Flashing & Hardware Setup

Unlike legacy tethered microcontroller setups requiring USB serial links to a host PC, **SmartWaste 2.0** operates autonomously using an **ESP32 NodeMCU** transmitting telemetry directly over Wi-Fi.

### 5.1. Minimal 4-Wire Sensor Pinout:
Connect the HC-SR04 ultrasonic distance sensor to the ESP32 NodeMCU:

| HC-SR04 Pin | ESP32 NodeMCU Pin | Wire Color (Suggested) | Functional Description |
|:---:|:---:|:---:|---|
| **VCC** | **VIN (or 5V)** | Red | 5V DC power supply for ultrasonic transducer |
| **GND** | **GND** | Black | Common electrical ground |
| **TRIG**| **GPIO 5 (D5)** | Yellow / White | 10µs ultrasonic excitation trigger pulse |
| **ECHO**| **GPIO 18 (D18)** | Green | Echo pulse return proportional to waste surface distance |

### 5.2. Arduino IDE Environment Setup for ESP32:
1. Open **Arduino IDE** &rarr; Select **File** &rarr; **Preferences**.
2. In the **Additional Boards Manager URLs** field, paste:
   `https://raw.githubusercontent.com/espressif/arduino-esp32/gh-pages/package_esp32_index.json`
3. Navigate to **Tools** &rarr; **Board** &rarr; **Boards Manager...**, search for `esp32` by *Espressif Systems*, and click **Install**.
4. Select the target board: **Tools** &rarr; **Board** &rarr; **esp32** &rarr; **ESP32 Dev Module** (or *DOIT ESP32 DEVKIT V1*).
5. Select the detected serial port: **Tools** &rarr; **Port** &rarr; `COMx`.

### 5.3. Firmware Configuration & Flashing:
1. Open the official firmware sketch:
   `iot/SmartWaste_ESP32/SmartWaste_ESP32.ino`
2. Create your private `secrets.h` from the provided template:
   ```bash
   cp iot/SmartWaste_ESP32/secrets.example.h iot/SmartWaste_ESP32/secrets.h
   ```
3. Update `secrets.h` with your Wi-Fi credentials and the Tomcat server host IP:
   ```cpp
   // Wi-Fi network credentials
   const char* WIFI_SSID     = "YOUR_WIFI_SSID";
   const char* WIFI_PASSWORD = "YOUR_WIFI_PASSWORD";

   // SmartWaste backend telemetry ingestion endpoint
   const char* SERVER_URL    = "http://192.168.1.147:8080/SmartWaste/api/bin/update-fill";
   ```
4. Click the **Upload** button (right-arrow icon) in Arduino IDE to compile and flash the firmware onto the ESP32.
5. Open the **Serial Monitor** at **115200 baud** to verify telemetry output:
   ```
   [WIFI] Connected successfully!
   [WIFI] ESP32 IP Address: 192.168.1.205
   [SENSOR] Measured distance: 5.2 cm | Calculated fill level: 75%
   [HTTP] Sending payload to: http://192.168.1.147:8080/SmartWaste/api/bin/update-fill
   [HTTP] Success (HTTP 200) -> Server response: OK - Sensor telemetry recorded for BIN-001 | Fill: 75%
   ```

---

## 6. Windows Firewall Rule for Inbound Port 8080

To permit the ESP32 microcontroller to send HTTP POST telemetry packets across the local Wi-Fi subnet to Tomcat on port 8080, an inbound firewall rule is required:

Open **PowerShell (Run as Administrator)** and execute:
```powershell
New-NetFirewallRule -DisplayName "Apache Tomcat 8080 for ESP32" -Direction Inbound -LocalPort 8080 -Protocol TCP -Action Allow
```

---

## 7. System Health Check & Operational Verification

1. **Public Landing Page:** `http://localhost:8080/SmartWaste/`
   - Displays project overview, system capabilities, campus floor metrics, and public statistics.
2. **Authentication Portal:** `http://localhost:8080/SmartWaste/login`
   - Log in using Super Admin credentials: `superadmin@smartwaste.com` / `123456`.
3. **Real-Time Interactive GIS Campus Map:** `http://localhost:8080/SmartWaste/map`
   - Displays 12 physical waste bin locations across 5 building levels of FPT University HCMC on an interactive Leaflet.js map.
4. **Telemetry Ingestion API Verification:**
   In a PowerShell terminal, test the HTTP REST telemetry ingestion endpoint:
   ```powershell
   Invoke-WebRequest -Uri "http://localhost:8080/SmartWaste/api/bin/update-fill?binID=BIN-001&fillPercent=85" -Method Post
   ```
   Expected response: HTTP 200 with body: `OK - Sensor telemetry recorded for BIN-001 | Fill: 85%`.

---

## 8. Troubleshooting & Common Issues Matrix

| Issue | Root Cause | Resolution |
|---|---|---|
| **SQL Login Failed (Error 18456)** | Incorrect `sa` credentials or SQL Server Authentication is disabled. | Open SSMS &rarr; Server Properties &rarr; Security &rarr; enable "SQL Server and Windows Authentication mode". Reset `sa` password and update `DBContext.java`. |
| **Port 8080 Already in Use** | Another Tomcat instance or background service is occupying port 8080. | In PowerShell: `Get-Process -Id (Get-NetTCPConnection -LocalPort 8080).OwningProcess \| Stop-Process -Force`. |
| **ESP32 HTTP Error Code -1** | ESP32 cannot reach host server due to different subnets or firewall blockage. | Ensure PC and ESP32 are on the same Wi-Fi network; verify host IPv4 address (`ipconfig`); apply the inbound firewall rule from Section 6. |
| **HTTP 404 on API Endpoint** | Servlet mapping conflict or URL path mismatch in security filters. | Verify `SensorServlet` mapping in annotation/web.xml; ensure `/api/bin/update-fill` is included in `AuthFilter.java` public path whitelist. |
