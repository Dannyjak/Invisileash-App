//
//  AppDelegate.swift
//  espert
//
//  Created by Danny jakubowski on 8/6/24.
//

import UIKit
import CoreBluetooth

class AppDelegate: UIResponder, UIApplicationDelegate, CBCentralManagerDelegate {

    var window: UIWindow?
    var centralManager: CBCentralManager?

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        centralManager = CBCentralManager(delegate: self, queue: nil, options: [CBCentralManagerOptionRestoreIdentifierKey: "myCentralManager"]) //
        return true
    }

    func centralManager(_ central: CBCentralManager, willRestoreState dict: [String : Any]) {

        if let peripherals = dict[CBCentralManagerRestoredStatePeripheralsKey] as? [CBPeripheral] {
            for peripheral in peripherals {

                central.connect(peripheral, options: nil)
            }
        }
    }


    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        if central.state == .poweredOn {

        }
    }
}


