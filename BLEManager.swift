import Foundation
import CoreBluetooth
import Combine

class BLEManager: NSObject, ObservableObject, CBCentralManagerDelegate, CBPeripheralDelegate {

    var centralManager: CBCentralManager!
    var frisbeePeripheral: CBPeripheral?

    let serviceUUID = CBUUID(string: "180D")
    let flightUUID = CBUUID(string: "2A37")
    let spinUUID = CBUUID(string: "2A38")
    let scoreUUID = CBUUID(string: "2A39")
    let maxScoreUUID = CBUUID(string: "2A40")
    let totalThrowsUUID = CBUUID(string: "2A41")
    let successfulThrowsUUID = CBUUID(string: "2A42")
    let missesUUID = CBUUID(string: "2A43")

    @Published var flightTime: Float = 0
    @Published var spin: Float = 0
    @Published var score: Float = 0
    @Published var maxScore: Float = 0
    @Published var totalThrows: Float = 0
    @Published var successfulThrows: Float = 0
    @Published var misses: Float = 0

    override init() {
        super.init()
        print("BLEManager erstellt: \(ObjectIdentifier(self))")
        centralManager = CBCentralManager(delegate: self, queue: nil)
    }

    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        switch central.state {
        case .poweredOn:
            print("Bluetooth ON – scanning...")
            centralManager.scanForPeripherals(withServices: nil, options: nil)
        default:
            print("Bluetooth nicht verfügbar: \(central.state.rawValue)")
        }
    }

    func centralManager(_ central: CBCentralManager,
                        didDiscover peripheral: CBPeripheral,
                        advertisementData: [String : Any],
                        rssi RSSI: NSNumber) {

        let name = peripheral.name ?? advertisementData[CBAdvertisementDataLocalNameKey] as? String ?? "kein Name"
        print("Gerät gefunden:", name)

        if name == "Arduino" {
            print("SmartFrisbee gefunden!")
            frisbeePeripheral = peripheral
            frisbeePeripheral?.delegate = self
            centralManager.stopScan()
            centralManager.connect(peripheral)
        }
    }

    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        print("Verbunden mit Frisbee")
        peripheral.discoverServices([serviceUUID])
    }

    // FIX: Verbindungsabbruch erkennen und neu scannen
    func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
        print("Verbindung getrennt – scanne neu...")
        frisbeePeripheral = nil
        centralManager.scanForPeripherals(withServices: [serviceUUID])
    }

    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        if let error = error {
            print("Error discovering services:", error.localizedDescription)
            return
        }
        guard let services = peripheral.services else { return }
        for service in services {
            peripheral.discoverCharacteristics(
                [flightUUID, spinUUID, scoreUUID, maxScoreUUID,
                 totalThrowsUUID, successfulThrowsUUID, missesUUID],
                for: service
            )
        }
    }

    func peripheral(_ peripheral: CBPeripheral,
                    didDiscoverCharacteristicsFor service: CBService,
                    error: Error?) {

        if let error = error {
            print("Error discovering characteristics:", error.localizedDescription)
            return
        }
        guard let characteristics = service.characteristics else { return }
        for characteristic in characteristics {
            print("Notify aktiviert für UUID:", characteristic.uuid)
            peripheral.setNotifyValue(true, for: characteristic)
        }
    }

    func peripheral(_ peripheral: CBPeripheral,
                    didUpdateValueFor characteristic: CBCharacteristic,
                    error: Error?) {

        if let error = error {
            print("Error receiving value:", error.localizedDescription)
            return
        }

        // FIX: Mindestens 4 Bytes prüfen bevor Float gelesen wird
        guard let data = characteristic.value, data.count >= 4 else {
            print("Keine oder zu wenig Daten für UUID:", characteristic.uuid)
            return
        }

        let value = data.withUnsafeBytes { $0.load(as: Float32.self) }
        print("Empfangen \(value) für UUID:", characteristic.uuid)

        DispatchQueue.main.async {
            switch characteristic.uuid {
            case self.flightUUID:          self.flightTime = value
            case self.spinUUID:            self.spin = value
            case self.scoreUUID:           self.score = value
            case self.maxScoreUUID:        self.maxScore = value
            case self.totalThrowsUUID:     self.totalThrows = value
            case self.successfulThrowsUUID: self.successfulThrows = value
            case self.missesUUID:          self.misses = value
            default: break
            }
        }
    }
}
