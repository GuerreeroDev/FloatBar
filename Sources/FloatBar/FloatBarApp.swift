import SwiftUI

@main
struct FloatBarApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @AppStorage("enabled") private var enabled = true

    var body: some Scene {
        // Único icono de control de la app (la barra real es el panel flotante).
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
        NSApp.setActivationPolicy(.accessory)   // sin icono en el Dock
        _ = AX.requestTrust()
        FollowController.shared.start()
    }
}
