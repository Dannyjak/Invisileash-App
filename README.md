# Invisileash — iOS BLE Collar Prototype

Invisileash explores a connected dog collar that provides buzzer and vibration cues, motivated by the difficulties a traditional leash can create for some owners with mobility limitations. This repository contains the **iOS control prototype**, not the collar firmware or PCB design.

## Implemented
- SwiftUI interface showing Bluetooth received signal strength (RSSI) in dBm.
- CoreBluetooth scanning and connection to a named ESP32 peripheral (`ESP32 Device`).
- Discovery of BLE service `FFE0` and characteristic `FFE1`.
- Periodic RSSI polling approximately every two seconds after connection.
- Manual toggles that send buzzer and vibration motor commands over BLE.
- Basic Home, Settings, and Profile navigation, with Settings and Profile currently placeholders.

## Tech stack
Swift, SwiftUI, CoreBluetooth, Xcode, ESP32-compatible BLE hardware.

## Run
Open `espert/espert.xcodeproj` in Xcode and build for an iOS device with Bluetooth enabled. Hardware controls require an ESP32 peripheral advertising the expected service and name, with the matching characteristic and command protocol.

## Scope and safety
The committed code demonstrates BLE connectivity, RSSI monitoring, and manual controls. It does **not** implement a complete automatic safe-distance system, and RSSI is not a reliable physical distance measurement. Collar firmware and PCB files are not included here. This is a prototype, not a validated substitute for a physical leash.
