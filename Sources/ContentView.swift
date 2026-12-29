import SwiftUI

struct ContentView: View {
    @StateObject private var bluetooth = BluetoothManager()
    private let cyan = Color(red: 0.12, green: 0.86, blue: 0.92)
    private let panel = Color(red: 0.075, green: 0.11, blue: 0.16)

    var body: some View {
        ZStack {
            Color(red: 0.025, green: 0.04, blue: 0.07).ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    header
                    connectionPanel
                    if let name = bluetooth.connectedName {
                        gattPanel(name: name)
                    } else {
                        devicePanel
                    }
                    Text("Giai đoạn 1: quét BLE, kết nối và khám phá GATT. Chưa xác thực MIoT, chưa đọc telemetry và chưa gửi lệnh điều khiển.")
                        .font(.footnote).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(18)
            }
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 5) {
                Text("CUKTECH").font(.caption.weight(.bold)).tracking(3).foregroundStyle(cyan)
                Text("10 Ultra").font(.largeTitle.bold()).foregroundStyle(.white)
            }
            Spacer()
            Label(bluetooth.connectedName == nil ? "Chưa kết nối" : "Đã kết nối",
                  systemImage: bluetooth.connectedName == nil ? "bolt.slash.circle" : "bolt.circle.fill")
                .font(.caption.weight(.semibold))
                .foregroundStyle(bluetooth.connectedName == nil ? .orange : cyan)
                .padding(.horizontal, 11).padding(.vertical, 9)
                .background(panel, in: Capsule())
        }
    }

    private var connectionPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("KẾT NỐI BLUETOOTH").font(.caption.bold()).tracking(1.3).foregroundStyle(cyan)
            Text(bluetooth.stateText).font(.subheadline).foregroundStyle(.white)
            HStack(spacing: 10) {
                Button {
                    bluetooth.startScan()
                } label: {
                    Label("Quét BLE", systemImage: "dot.radiowaves.left.and.right")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent).tint(cyan).foregroundStyle(.black)
                .disabled(bluetooth.isScanning || bluetooth.connectedName != nil)

                if bluetooth.isScanning {
                    Button("Dừng") { bluetooth.stopScan() }
                        .buttonStyle(.bordered)
                }
                if bluetooth.connectedName != nil {
                    Button("Ngắt") { bluetooth.disconnect() }
                        .buttonStyle(.bordered).tint(.orange)
                }
            }
        }
        .padding(16).background(panel, in: RoundedRectangle(cornerRadius: 18))
    }

    private var devicePanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("THIẾT BỊ TÌM THẤY · \(bluetooth.devices.count)")
                .font(.caption.bold()).tracking(1.2).foregroundStyle(cyan)
            if bluetooth.devices.isEmpty {
                Text("Nhấn Quét BLE, sau đó chọn CUKTECH 10 Ultra.")
                    .font(.subheadline).foregroundStyle(.secondary)
            }
            ForEach(bluetooth.devices) { device in
                Button {
                    bluetooth.connect(device)
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(device.name).font(.headline).foregroundStyle(.white)
                            Text("RSSI \(device.rssi) dBm · \(device.id.uuidString.prefix(8))")
                                .font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right").foregroundStyle(cyan)
                    }
                    .padding(.vertical, 7)
                }
                .buttonStyle(.plain)
                Divider().overlay(.white.opacity(0.08))
            }
        }
        .padding(16).background(panel, in: RoundedRectangle(cornerRadius: 18))
    }

    private func gattPanel(name: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("GATT · \(name)").font(.caption.bold()).tracking(1.2).foregroundStyle(cyan)
            Text("Services: \(bluetooth.services.count) · Characteristics: \(bluetooth.characteristics.count)")
                .font(.subheadline).foregroundStyle(.secondary)
            ForEach(bluetooth.characteristics) { item in
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.uuid).font(.system(.caption, design: .monospaced)).foregroundStyle(.white)
                    Text(item.properties).font(.caption2).foregroundStyle(cyan)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 5)
                Divider().overlay(.white.opacity(0.08))
            }
            if bluetooth.characteristics.isEmpty {
                Text("Đang chờ dữ liệu GATT…").font(.caption).foregroundStyle(.secondary)
            }
        }
        .padding(16).background(panel, in: RoundedRectangle(cornerRadius: 18))
    }
}
