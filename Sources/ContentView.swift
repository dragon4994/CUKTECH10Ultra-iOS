import SwiftUI

struct ContentView: View {
    private let cyan = Color(red: 0.12, green: 0.86, blue: 0.92)
    private let panel = Color(red: 0.075, green: 0.11, blue: 0.16)

    var body: some View {
        ZStack {
            Color(red: 0.025, green: 0.04, blue: 0.07).ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    HStack {
                        VStack(alignment: .leading, spacing: 5) {
                            Text("CUKTECH").font(.caption.weight(.bold)).tracking(3).foregroundStyle(cyan)
                            Text("10 Ultra").font(.largeTitle.bold()).foregroundStyle(.white)
                        }
                        Spacer()
                        Label("Chưa kết nối", systemImage: "bolt.slash.circle")
                            .font(.caption.weight(.semibold)).foregroundStyle(.orange)
                            .padding(.horizontal, 12).padding(.vertical, 9)
                            .background(.orange.opacity(0.12), in: Capsule())
                    }
                    HStack(spacing: 12) {
                        metric("Công suất", value: "-- W", symbol: "bolt.fill")
                        metric("Nhiệt độ", value: "-- °C", symbol: "thermometer")
                    }
                    VStack(alignment: .leading, spacing: 12) {
                        Text("PIN & NĂNG LƯỢNG").font(.caption.bold()).tracking(1.5).foregroundStyle(cyan)
                        HStack(alignment: .firstTextBaseline, spacing: 5) {
                            Text("--").font(.system(size: 54, weight: .bold, design: .rounded))
                            Text("%").font(.title2.bold()).foregroundStyle(.secondary)
                            Spacer()
                            Text("Dung lượng pin").font(.caption).foregroundStyle(.secondary)
                        }
                        ProgressView(value: 0).tint(cyan)
                        Text("Chưa có dữ liệu từ thiết bị").font(.caption).foregroundStyle(.secondary)
                    }
                    .padding(18).background(panel, in: RoundedRectangle(cornerRadius: 20))
                    VStack(alignment: .leading, spacing: 12) {
                        Text("CỔNG SẠC").font(.caption.bold()).tracking(1.5).foregroundStyle(cyan)
                        port("USB-C 1", detail: "Điện áp -- V  •  Dòng điện -- A")
                        port("USB-C 2", detail: "Điện áp -- V  •  Dòng điện -- A")
                        port("USB-A", detail: "Điện áp -- V  •  Dòng điện -- A")
                    }
                    .padding(18).background(panel, in: RoundedRectangle(cornerRadius: 20))
                    Text("BẢN DỰNG GIAO DIỆN • Chưa kết nối Bluetooth. Các chỉ số chưa phải dữ liệu thực.")
                        .font(.footnote).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                }
                .padding(20)
            }
        }
    }

    private func metric(_ title: String, value: String, symbol: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: symbol).foregroundStyle(cyan)
            Text(title).font(.caption).foregroundStyle(.secondary)
            Text(value).font(.title2.bold()).foregroundStyle(.white)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16).background(panel, in: RoundedRectangle(cornerRadius: 18))
    }

    private func port(_ name: String, detail: String) -> some View {
        HStack {
            Image(systemName: "cable.connector").foregroundStyle(cyan)
            VStack(alignment: .leading, spacing: 4) {
                Text(name).font(.headline).foregroundStyle(.white)
                Text(detail).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Circle().fill(.gray).frame(width: 8, height: 8)
        }
        .padding(.vertical, 5)
    }
}
