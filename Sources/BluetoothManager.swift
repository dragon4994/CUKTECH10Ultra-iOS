import Foundation
import CoreBluetooth

struct BLEDevice: Identifiable {
    let id: UUID
    let name: String
    let rssi: Int
    let peripheral: CBPeripheral
}

struct BLECharacteristicInfo: Identifiable {
    let id: String
    let uuid: String
    let properties: String
}

final class BluetoothManager: NSObject, ObservableObject {
    @Published private(set) var stateText = "Bluetooth chưa khởi tạo"
    @Published private(set) var devices: [BLEDevice] = []
    @Published private(set) var connectedName: String?
    @Published private(set) var services: [String] = []
    @Published private(set) var characteristics: [BLECharacteristicInfo] = []
    @Published private(set) var isScanning = false

    private var central: CBCentralManager!
    private var connectedPeripheral: CBPeripheral?
    private let targetService = CBUUID(string: "FE95")

    override init() {
        super.init()
        central = CBCentralManager(delegate: self, queue: .main)
    }

    func startScan() {
        guard central.state == .poweredOn else {
            stateText = "Hãy bật Bluetooth và cấp quyền Bluetooth"
            return
        }
        devices.removeAll()
        services.removeAll()
        characteristics.removeAll()
        isScanning = true
        stateText = "Đang quét thiết bị BLE…"
        // Scan without a service filter: this charger may not advertise FE95
        // in the top-level service UUID list.
        central.scanForPeripherals(withServices: nil, options: [
            CBCentralManagerScanOptionAllowDuplicatesKey: false
        ])
    }

    func stopScan() {
        central.stopScan()
        isScanning = false
        if connectedPeripheral == nil { stateText = "Đã dừng quét" }
    }

    func connect(_ device: BLEDevice) {
        stopScan()
        services.removeAll()
        characteristics.removeAll()
        connectedName = nil
        connectedPeripheral = device.peripheral
        device.peripheral.delegate = self
        stateText = "Đang kết nối (device.name)…"
        central.connect(device.peripheral, options: nil)
    }

    func disconnect() {
        guard let peripheral = connectedPeripheral else { return }
        central.cancelPeripheralConnection(peripheral)
    }

    private func propertyNames(_ properties: CBCharacteristicProperties) -> String {
        var values: [String] = []
        if properties.contains(.read) { values.append("Read") }
        if properties.contains(.write) { values.append("Write") }
        if properties.contains(.writeWithoutResponse) { values.append("WriteNoResp") }
        if properties.contains(.notify) { values.append("Notify") }
        if properties.contains(.indicate) { values.append("Indicate") }
        return values.isEmpty ? "—" : values.joined(separator: " · ")
    }
}

extension BluetoothManager: CBCentralManagerDelegate {
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        switch central.state {
        case .poweredOn: stateText = "Bluetooth sẵn sàng"
        case .poweredOff: stateText = "Bluetooth đang tắt"
        case .unauthorized: stateText = "Chưa cấp quyền Bluetooth"
        case .unsupported: stateText = "Thiết bị không hỗ trợ Bluetooth LE"
        case .resetting: stateText = "Bluetooth đang khởi động lại"
        case .unknown: stateText = "Đang kiểm tra Bluetooth"
        @unknown default: stateText = "Trạng thái Bluetooth không xác định"
        }
    }

    func centralManager(_ central: CBCentralManager,
                        didDiscover peripheral: CBPeripheral,
                        advertisementData: [String: Any],
                        rssi RSSI: NSNumber) {
        let name = (advertisementData[CBAdvertisementDataLocalNameKey] as? String)
            ?? peripheral.name
            ?? "Thiết bị BLE không tên"
        guard !devices.contains(where: { $0.id == peripheral.identifier }) else { return }
        devices.append(BLEDevice(id: peripheral.identifier, name: name,
                                 rssi: RSSI.intValue, peripheral: peripheral))
        devices.sort { $0.rssi > $1.rssi }
    }

    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        connectedName = peripheral.name ?? "CUKTECH"
        stateText = "Đã kết nối · Đang khám phá GATT"
        peripheral.discoverServices(nil)
    }

    func centralManager(_ central: CBCentralManager,
                        didFailToConnect peripheral: CBPeripheral, error: Error?) {
        connectedPeripheral = nil
        connectedName = nil
        stateText = "Kết nối thất bại: \(error?.localizedDescription ?? "không rõ nguyên nhân")"
    }

    func centralManager(_ central: CBCentralManager,
                        didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
        connectedPeripheral = nil
        connectedName = nil
        stateText = error.map { "Đã ngắt kết nối: \($0.localizedDescription)" } ?? "Đã ngắt kết nối"
    }
}

extension BluetoothManager: CBPeripheralDelegate {
    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        if let error {
            stateText = "Không đọc được GATT: \(error.localizedDescription)"
            return
        }
        let found = peripheral.services ?? []
        services = found.map { $0.uuid.uuidString }.sorted()
        for service in found {
            peripheral.discoverCharacteristics(nil, for: service)
        }
        stateText = "Đã tìm thấy \(found.count) service · Đang đọc characteristics"
    }

    func peripheral(_ peripheral: CBPeripheral,
                    didDiscoverCharacteristicsFor service: CBService, error: Error?) {
        if let error {
            stateText = "Lỗi đọc characteristic: \(error.localizedDescription)"
            return
        }
        let rows = (service.characteristics ?? []).map {
            BLECharacteristicInfo(
                id: "\(service.uuid.uuidString)-\($0.uuid.uuidString)",
                uuid: "\(service.uuid.uuidString) / \($0.uuid.uuidString)",
                properties: propertyNames($0.properties)
            )
        }
        characteristics.removeAll { $0.id.hasPrefix("\(service.uuid.uuidString)-") }
        characteristics.append(contentsOf: rows)
        characteristics.sort { $0.uuid < $1.uuid }
        if characteristics.count > 0 {
            stateText = "Đã khám phá \(services.count) service · \(characteristics.count) characteristic"
        }
    }
}
