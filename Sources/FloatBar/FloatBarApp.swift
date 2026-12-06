import SwiftUI

@main
struct FloatBarApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @AppStorage("enabled") private var enabled = true

    var body: some Scene {
        MenuBarExtra("FloatBar", systemImage: "rectangle.topthird.inset.filled") {
            Toggle("Barra de menú flotante", isOn: $enabled)
            Divider()
            Button("Pedir permiso de Accesibilidad") { _ = AX.requestTrust() }
            Button("Salir") { NSApp.terminate(nil) }
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        _ = AX.requestTrust()
        FollowController.shared.start()
    }
}