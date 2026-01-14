


import SwiftUI
import CoreBluetooth

struct ContentView: View {
    @State private var isMenuOpen = false
    @State private var selectedDestination: MenuDestination? = nil


    var body: some View {
        ZStack(alignment: .leading) {

            HomeView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)


            if isMenuOpen {
                SideMenuView(
                    isMenuOpen: $isMenuOpen,
                    selectedDestination: $selectedDestination
                )
                .frame(width: 100)
                .transition(.move(edge: .leading))
            }

        }
        .animation(.easeInOut, value: isMenuOpen)
    }
}


struct SettingsView: View {
    var body: some View {
        Text("Settings Page")
            .font(.largeTitle)
            .navigationTitle("Settings")
    }
}

struct ProfileView: View {
    var body: some View {
        Text("Profile Page")
            .font(.largeTitle)
            .navigationTitle("Profile")
    }
}




struct LoadingView: View {
    var body: some View {
        VStack {
            Image("pw logo")
                .resizable()
                .scaledToFit()
                .frame(width: 200, height: 200)

        }
    }
}

struct HomeView: View {
    @StateObject private var bleManager = BLEManager()
    @State private var isMenuOpen = false
    @State private var selectedDestination: MenuDestination? = nil
    @State private var isBuzzerOn = false
    @State private var isMotorOn = false

    var body: some View {
        NavigationStack {
            ZStack {
                VStack {
                    if selectedDestination == nil || selectedDestination == .home {

                        VStack {
                            Text("Espert Control")
                                .font(.largeTitle)
                                .padding(.top, 50)

                            ZStack {
                                Circle()
                                    .stroke(Color.green, lineWidth: 10)
                                    .frame(width: 200, height: 200)

                                Text("\(bleManager.rssi) dBm")
                                    .font(.title)
                                    .fontWeight(.bold)
                            }
                            .padding(.top, 50)

                            Spacer()

                            VStack {
                                Toggle(isOn: $isBuzzerOn) {
                                    Text("Toggle Buzzer")
                                }
                                .padding()
                                .onChange(of: isBuzzerOn) {
                                    bleManager.toggleBuzzer(on: isBuzzerOn)
                                }

                                Toggle(isOn: $isMotorOn) {
                                    Text("Toggle Motor")
                                }
                                .padding()
                                .onChange(of: isMotorOn) {
                                    bleManager.toggleMotor(on: isMotorOn)
                                }
                            }

                            Spacer()
                        }
                        .padding()
                    } else if selectedDestination == .settings {
                        SettingsView()
                    } else if selectedDestination == .profile {
                        ProfileView()
                    }
                }

                
                if isMenuOpen {
                    SideMenuView(isMenuOpen: $isMenuOpen, selectedDestination: $selectedDestination)
                        .transition(.move(edge: .leading))
                }
            }
            .navigationBarTitle("", displayMode: .inline)
            .navigationBarItems(leading: Button(action: {
                withAnimation {
                    isMenuOpen.toggle()
                }
            }) {
                Image(systemName: "line.horizontal.3")
                    .imageScale(.large)
            })
        }
    }
}

enum MenuDestination {
    case home, settings, profile
}

struct SideMenuView: View {
    @Binding var isMenuOpen: Bool
    @Binding var selectedDestination: MenuDestination?

    var body: some View {
        VStack(alignment: .leading) {
            Button(action: {
                selectedDestination = .home
                withAnimation {
                    isMenuOpen.toggle()
                }
            }) {
                Text("Home")
                    .font(.title)
                    .padding(.top, 120)
                    .padding(.leading, 20)
                    .foregroundStyle(.white)
            }

            Button(action: {
                selectedDestination = .settings
                withAnimation {
                    isMenuOpen.toggle()
                }
            }) {
                Text("Settings")
                    .font(.title)
                    .padding(.top, 20)
                    .padding(.leading, 20)
                    .foregroundStyle(.white)
            }

            Button(action: {
                selectedDestination = .profile
                withAnimation {
                    isMenuOpen.toggle()
                }
            }) {
                Text("Profile")
                    .font(.title)
                    .padding(.top, 20)
                    .padding(.leading, 20)
                    .foregroundStyle(.white)
            }

            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.gray)
        .edgesIgnoringSafeArea(.all)
    }
}




class BLEManager: NSObject, ObservableObject, CBCentralManagerDelegate, CBPeripheralDelegate {
    private var centralManager: CBCentralManager!
    private var targetPeripheral: CBPeripheral?
    private let serviceUUID = CBUUID(string: "0000FFE0-0000-1000-8000-00805F9B34FB")
    private let characteristicUUID = CBUUID(string: "0000FFE1-0000-1000-8000-00805F9B34FB")

    @Published var rssi: Int = 0

    override init() {
        super.init()
        centralManager = CBCentralManager(delegate: self, queue: nil)
    }

    func startScanning() {
        centralManager.scanForPeripherals(withServices: [serviceUUID], options: nil)
    }

    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        if central.state == .poweredOn {
            startScanning()
        }
    }

    func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String : Any], rssi RSSI: NSNumber) {
        if peripheral.name == "ESP32 Device" {
            targetPeripheral = peripheral
            centralManager.stopScan()
            centralManager.connect(peripheral, options: nil)
        }
    }

    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        targetPeripheral?.delegate = self
        targetPeripheral?.discoverServices([serviceUUID])
    }

    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        if let services = peripheral.services {
            for service in services {
                if service.uuid == serviceUUID {
                    peripheral.discoverCharacteristics([characteristicUUID], for: service)
                }
            }
        }
    }

    func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?) {
        if let characteristics = service.characteristics {
            for characteristic in characteristics {
                if characteristic.uuid == characteristicUUID {
                    // Start reading RSSI
                    Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { _ in
                        peripheral.readRSSI()
                    }
                }
            }
        }
    }

    func peripheral(_ peripheral: CBPeripheral, didReadRSSI RSSI: NSNumber, error: Error?) {
        if error == nil {
            DispatchQueue.main.async {
                self.rssi = RSSI.intValue
            }
        }
    }

    func toggleBuzzer(on: Bool) {
        sendCommand(command: on ? "1" : "0")
    }

    func toggleMotor(on: Bool) {
        sendCommand(command: on ? "2" : "0")
    }

    private func sendCommand(command: String) {
        guard let peripheral = targetPeripheral else { return }
        guard let service = peripheral.services?.first(where: { $0.uuid == serviceUUID }) else { return }
        guard let characteristic = service.characteristics?.first(where: { $0.uuid == characteristicUUID }) else { return }

        let data = Data(command.utf8)
        peripheral.writeValue(data, for: characteristic, type: .withResponse)
    }
}






#Preview {
    ContentView()
}
