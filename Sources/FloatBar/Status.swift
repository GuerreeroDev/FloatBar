import AppKit
import SwiftUI
import IOKit.ps
import CoreWLAN

/// Datos del lado derecho de la barra: Wi-Fi, batería y hora.
final class StatusModel: ObservableObject {
    static let shared = StatusModel()

    @Published var clock = ""
    @Published var batteryPercent: Int?
    @Published var batterySymbol = "battery.100"
    @Published var wifiSymbol = "wifi"

    private var timer: Timer?
    private var ticks = 0
    private let formatter: DateFormatter = {
        let f = DateFormatter()
        f.setLocalizedDateFormatFromTemplate("EEE d MMM HH:mm")
        return f
    }()

    init() {
        refresh(slow: true)
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self else { return }
            self.ticks += 1
            self.refresh(slow: self.ticks % 15 == 0)
        }
    }

    private func refresh(slow: Bool) {
        let text = formatter.string(from: Date())
        if text != clock { clock = text }
        guard slow else { return }

        if let (pct, charging) = Self.readBattery() {
            batteryPercent = pct
            let level = pct > 87 ? "100" : pct > 62 ? "75" : pct > 37 ? "50" : pct > 12 ? "25" : "0"
            batterySymbol = charging ? "battery.100.bolt" : "battery.\(level)"
        } else {
            batteryPercent = nil
        }

        let iface = CWWiFiClient.shared().interface()
        let on = (iface?.powerOn() ?? false) && (iface?.rssiValue() ?? 0) != 0
        wifiSymbol = on ? "wifi" : "wifi.slash"
    }

    private static func readBattery() -> (Int, Bool)? {
        guard let snap = IOPSCopyPowerSourcesInfo()?.takeRetainedValue(),
              let list = IOPSCopyPowerSourcesList(snap)?.takeRetainedValue() as? [CFTypeRef],
              let first = list.first,
              let desc = IOPSGetPowerSourceDescription(snap, first)?.takeUnretainedValue() as? [String: Any],
              let cap = desc[kIOPSCurrentCapacityKey] as? Int,
              let max = desc[kIOPSMaxCapacityKey] as? Int, max > 0 else { return nil }
        let charging = (desc[kIOPSIsChargingKey] as? Bool) ?? false
        return (cap * 100 / max, charging)
    }
}

/// Pulsa el icono real de la barra del sistema; si no lo encuentra, abre el ajuste.
enum SystemActions {
    static func press(_ keys: [String], fallback: String) {
        if let item = findExtra(keys) {
            AXUIElementPerformAction(item, kAXPressAction as CFString)
        } else if let url = URL(string: fallback) {
            NSWorkspace.shared.open(url)
        }
    }

    private static func findExtra(_ keys: [String]) -> AXUIElement? {
        for bundle in ["com.apple.controlcenter", "com.apple.systemuiserver"] {
            guard let app = NSRunningApplication.runningApplications(withBundleIdentifier: bundle).first
            else { continue }
            let el = AXUIElementCreateApplication(app.processIdentifier)
            let bar: AXUIElement? = el.attr("AXExtrasMenuBar")
            for item in bar?.children ?? [] {
                let id: String = item.attr(kAXIdentifierAttribute) ?? ""
                let title: String = item.attr(kAXTitleAttribute) ?? ""
                let desc: String = item.attr(kAXDescriptionAttribute) ?? ""
                for text in [id, title, desc] {
                    if keys.contains(where: { text.localizedCaseInsensitiveContains($0) }) { return item }
                }
            }
        }
        return nil
    }
}

struct StatusView: View {
    @ObservedObject private var s = StatusModel.shared

    var body: some View {
        HStack(spacing: 0) {
            MenuTitleButton(symbol: s.wifiSymbol, onClick: {
                SystemActions.press(["wifi", "wi-fi"],
                                    fallback: "x-apple.systempreferences:com.apple.wifi-settings-extension")
            }).fixedSize()

            if let p = s.batteryPercent {
                MenuTitleButton(title: "\(p)%", symbol: s.batterySymbol, onClick: {
                    SystemActions.press(["battery", "bater"],
                                        fallback: "x-apple.systempreferences:com.apple.Battery-Settings.extension")
                }).fixedSize()
            }

            MenuTitleButton(symbol: "switch.2", onClick: {
                SystemActions.press(["controlcenter", "control center", "centro de control"],
                                    fallback: "x-apple.systempreferences:com.apple.ControlCenter-Settings.extension")
            }).fixedSize()

            MenuTitleButton(title: s.clock, onClick: {
                SystemActions.press(["clock", "reloj"],
                                    fallback: "x-apple.systempreferences:com.apple.Date-Time-Settings.extension")
            }).fixedSize()
        }
    }
}
