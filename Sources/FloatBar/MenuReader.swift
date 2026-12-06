import AppKit
import ApplicationServices

struct MenuNode {
    let element: AXUIElement
    let title: String
    let enabled: Bool
    let checked: Bool
    let keyEquivalent: String
    let modifiers: NSEvent.ModifierFlags
    let hasSubmenu: Bool
    var isSeparator: Bool { title.isEmpty }
}

enum MenuReader {
    /// Menús de primer nivel de la app (sin el menú Apple).
    static func topLevel(pid: pid_t) -> [MenuNode] {
        let app = AXUIElementCreateApplication(pid)
        guard let bar: AXUIElement = app.attr(kAXMenuBarAttribute) else { return [] }
        return bar.children.dropFirst().map(node(from:)).filter { !$0.title.isEmpty }
    }

    /// Elementos dentro de un item (barra o submenú). Se lee bajo demanda.
    static func items(of parent: AXUIElement) -> [MenuNode] {
        guard let menu = parent.children.first(where: { $0.role == kAXMenuRole }) else { return [] }
        return menu.children.map(node(from:))
    }

    static func node(from e: AXUIElement) -> MenuNode {
        let title: String = e.attr(kAXTitleAttribute) ?? ""
        let enabled: Bool = e.attr(kAXEnabledAttribute) ?? true
        let mark: String = e.attr(kAXMenuItemMarkCharAttribute) ?? ""
        let cmdChar: String = e.attr(kAXMenuItemCmdCharAttribute) ?? ""
        let mods: Int = e.attr(kAXMenuItemCmdModifiersAttribute) ?? 0

        var flags: NSEvent.ModifierFlags = []
        if mods & 1 != 0 { flags.insert(.shift) }
        if mods & 2 != 0 { flags.insert(.option) }
        if mods & 4 != 0 { flags.insert(.control) }
        if mods & 8 == 0 { flags.insert(.command) }   // bit 3 = "sin Command"

        return MenuNode(
            element: e, title: title, enabled: enabled, checked: !mark.isEmpty,
            keyEquivalent: cmdChar.lowercased(), modifiers: flags,
            hasSubmenu: e.children.contains { $0.role == kAXMenuRole }
        )
    }
}

/// NSMenu que se rellena al abrirse leyendo el árbol de Accesibilidad de la app real.
final class AXMenu: NSMenu, NSMenuDelegate {
    let element: AXUIElement

    init(element: AXUIElement) {
        self.element = element
        super.init(title: "")
        autoenablesItems = false
        delegate = self
    }
    required init(coder: NSCoder) { fatalError("init(coder:) no implementado") }

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        for node in MenuReader.items(of: element) {
            menu.addItem(node.isSeparator ? .separator() : AXMenuItem(node: node))
        }
    }
}

/// Item que, al elegirlo, "pulsa" el item equivalente en la app real.
final class AXMenuItem: NSMenuItem {
    let element: AXUIElement

    init(node: MenuNode) {
        element = node.element
        super.init(title: node.title, action: #selector(AXMenuItem.press), keyEquivalent: node.keyEquivalent)
        target = self
        isEnabled = node.enabled
        state = node.checked ? .on : .off
        keyEquivalentModifierMask = node.modifiers
        if node.hasSubmenu {
            submenu = AXMenu(element: node.element)
            action = nil
        }
    }
    required init(coder: NSCoder) { fatalError("init(coder:) no implementado") }

    @objc func press() {
        AXUIElementPerformAction(element, kAXPressAction as CFString)
    }
}
