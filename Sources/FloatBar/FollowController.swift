import AppKit
import ApplicationServices

/// Vigila la ventana enfocada y mantiene la barra pegada encima de ella, con animaciones.
final class FollowController {
    static let shared = FollowController()

    private let model = BarModel()
    private lazy var panel = BarPanel(model: model)
    private var timer: Timer?

    private var currentPID: pid_t = 0
    private var lastMenuLoad = Date.distantPast
    private var lastRead = Date.distantPast

    private var target: NSRect?      // dónde debe estar la barra
    private var current = NSRect.zero // dónde está dibujada ahora
    private var shown = false

    private let barHeight: CGFloat = 28
    private let gap: CGFloat = 4

    func start() {
        guard timer == nil else { return }
        // 60 Hz para animar; la Accesibilidad se lee a 30 Hz.
        timer = Timer.scheduledTimer(withTimeInterval: 1.0 / 60.0, repeats: true) { [weak self] _ in
            self?.tick()
        }
    }

    private func tick() {
        if Date().timeIntervalSince(lastRead) >= 1.0 / 30.0 {
            lastRead = Date()
            target = computeTarget()
        }
        animate()
    }

    // MARK: - Animación

    private func animate() {
        guard let t = target else { fadeOut(); return }

        if !shown {
            shown = true
            if !panel.isVisible {
                current = t.offsetBy(dx: 0, dy: -8)   // entra deslizándose hacia arriba
                panel.setFrame(current, display: false)
                panel.alphaValue = 0
                panel.orderFrontRegardless()
            } else {
                current = panel.frame
            }
            NSAnimationContext.runAnimationGroup { ctx in
                ctx.duration = 0.18
                panel.animator().alphaValue = 1
            }
        }

        current = NSRect(x: ease(current.minX, t.minX), y: ease(current.minY, t.minY),
                         width: ease(current.width, t.width), height: ease(current.height, t.height))
        if current != panel.frame { panel.setFrame(current, display: true) }
    }

    private func ease(_ a: CGFloat, _ b: CGFloat) -> CGFloat {
        abs(b - a) < 0.5 ? b : a + (b - a) * 0.4
    }

    private func fadeOut() {
        guard shown else { return }
        shown = false
        NSAnimationContext.runAnimationGroup({ ctx in
            ctx.duration = 0.15
            panel.animator().alphaValue = 0
        }, completionHandler: { [weak self] in
            if self?.shown == false { self?.panel.orderOut(nil) }
        })
    }

    // MARK: - Dónde colocar la barra

    private func computeTarget() -> NSRect? {
        let enabled = UserDefaults.standard.object(forKey: "enabled") as? Bool ?? true
        guard enabled, AXIsProcessTrusted(),
              let app = NSWorkspace.shared.frontmostApplication,
              app.processIdentifier != getpid(),
              app.activationPolicy == .regular else { return nil }

        let appEl = AXUIElementCreateApplication(app.processIdentifier)
        let focused: AXUIElement? = appEl.attr(kAXFocusedWindowAttribute)
        let main: AXUIElement? = appEl.attr(kAXMainWindowAttribute)
        guard let win = focused ?? main, let f = win.frame else { return nil }

        let minimized: Bool = win.attr(kAXMinimizedAttribute) ?? false
        let fullscreen: Bool = win.attr("AXFullScreen") ?? false
        let subrole: String = win.attr(kAXSubroleAttribute) ?? ""
        guard !minimized, !fullscreen, subrole == kAXStandardWindowSubrole else { return nil }

        if app.processIdentifier != currentPID {
            currentPID = app.processIdentifier
            model.appID = Int(app.processIdentifier)
            lastMenuLoad = .distantPast
        }
        if Date().timeIntervalSince(lastMenuLoad) > 3 {
            lastMenuLoad = Date()
            model.menus = MenuReader.topLevel(pid: app.processIdentifier)
        }
        guard !model.menus.isEmpty else { return nil }

        // AX: origen arriba-izquierda. Cocoa: origen abajo-izquierda.
        let primaryH = NSScreen.screens.first?.frame.height ?? 0
        let winRect = CGRect(x: f.minX, y: primaryH - f.maxY, width: f.width, height: f.height)
        let center = CGPoint(x: winRect.midX, y: winRect.midY)
        guard let screen = NSScreen.screens.first(where: { $0.frame.contains(center) }) ?? NSScreen.main
        else { return nil }

        // Techo = por debajo de la barra del sistema Y de la zona del notch.
        let vis = screen.visibleFrame
        let ceiling = min(vis.maxY, screen.frame.maxY - screen.safeAreaInsets.top)
        guard ceiling - winRect.maxY >= barHeight + gap else { return nil }

        let width = min(max(winRect.width, 320), vis.width)
        let x = min(max(winRect.minX, vis.minX), vis.maxX - width)
        if model.width != width { model.width = width }
        return NSRect(x: x, y: winRect.maxY + gap, width: width, height: barHeight)
    }
}
