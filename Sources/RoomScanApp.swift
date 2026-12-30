import RoomPlan
import SwiftUI

@main
struct RoomScanApp: App {
    var body: some Scene {
        WindowGroup { HomeView() }
    }
}

struct HomeView: View {
    @State private var scanning = false

    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "cube.transparent").font(.system(size: 72))
            Text("RoomScan").font(.largeTitle.bold())
            if RoomCaptureSession.isSupported {
                Text("Walk slowly around the room and point the phone at every wall.")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                Button("Start scan") { scanning = true }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
            } else {
                Text("This device has no LiDAR sensor, so RoomPlan can't run.")
            }
        }
        .padding(32)
        .fullScreenCover(isPresented: $scanning) {
            ScannerView().ignoresSafeArea()
        }
    }
}

struct ScannerView: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> ScannerViewController { ScannerViewController() }
    func updateUIViewController(_ controller: ScannerViewController, context: Context) {}
}
