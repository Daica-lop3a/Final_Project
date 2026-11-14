#ifndef SECRETS_H
#define SECRETS_H

// =========================================================================
// SMARTWASTE IOT SENSOR - WI-FI & SERVER CREDENTIALS TEMPLATE
// 
// Instructions:
// 1. Copy this file to "secrets.h" in the same directory:
//    cp secrets.example.h secrets.h
// 2. Fill in your actual Wi-Fi SSID, password, and Tomcat server IP address.
// 3. Keep "secrets.h" untracked (already listed in .gitignore).
// =========================================================================

// Wi-Fi network credentials (2.4GHz Wi-Fi or mobile hotspot)
const char* WIFI_SSID     = "YOUR_WIFI_SSID";
const char* WIFI_PASSWORD = "YOUR_WIFI_PASSWORD";

// SmartWaste Tomcat server endpoint
// Format: http://<SERVER_LOCAL_IP>:8080/SmartWaste/api/bin/update-fill
// Replace YOUR_SERVER_IP with the IPv4 address of the computer hosting Tomcat (e.g., 192.168.1.50)
const char* SERVER_URL    = "http://YOUR_SERVER_IP:8080/SmartWaste/api/bin/update-fill";

#endif // SECRETS_H
