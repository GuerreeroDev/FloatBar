import AppKit
import ApplicationServices

enum AX {
    /// Pide (si hace falta) el permiso de Accesibilidad. Devuelve si ya está concedido.
    static func requestTrust() -> Bool {
        let key = kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String
        return AXIsProcessTrustedWithOptions([key: true] as CFDictionary)
    }
}

extension AXUIElement {
    func attr<T>(_ name: String) -> T? {
        var value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(self, name as CFString, &value) == .success,
              let v = value else { return nil }
        return v as? T
    }

    var children: [AXUIElement] { attr(kAXChildrenAttribute) ?? [] }
    var role: String { attr(kAXRoleAttribute) ?? "" }

    /// Frame en coordenadas AX (origen arriba-izquierda de la pantalla principal).
    var frame: CGRect? {
        guard let pv: AXValue = attr(kAXPositionAttribute),
              let sv: AXValue = attr(kAXSizeAttribute) else { return nil }
        var p = CGPoint.zero, s = CGSize.zero
        AXValueGetValue(pv, .cgPoint, &p)
        AXValueGetValue(sv, .cgSize, &s)
        return CGRect(origin: p, size: s)
    }
}
