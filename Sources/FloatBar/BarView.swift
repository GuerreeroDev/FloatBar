import SwiftUI

enum MenuMetrics {
    static func font(bold: Bool) -> NSFont {
        let base = NSFont.menuBarFont(ofSize: 0)
        return bold ? NSFontManager.shared.convert(base, toHaveTrait: .boldFontMask) : base
    }
    static func width(_ title: String, bold: Bool) -> CGFloat {
        ceil((title as NSString).size(withAttributes: [.font: font(bold: bold)]).width)
    }
}

final class BarModel: ObservableObject {
    @Published var menus: [MenuNode] = []
    @Published var width: CGFloat = 400
    @Published var appID: Int = 0

    /// Con poco ancho se oculta la parte de estado (hora, batería...).
    var showStatus: Bool { width >= 600 }

    func split() -> (shown: [MenuNode], hidden: [MenuNode]) {
        let available = width - 12 - 36 - (showStatus ? 270 : 0)
        var used: CGFloat = 0
        var shown: [MenuNode] = []
        for (i, n) in menus.enumerated() {
            let w = MenuMetrics.width(n.title, bold: i == 0) + 16
            if used + w > available { return (shown, Array(menus[i...])) }
            used += w
            shown.append(n)
        }
        return (shown, [])
    }
}

struct BarView: View {
    @ObservedObject var model: BarModel

    var body: some View {
        let parts = model.split()
        HStack(spacing: 0) {
            HStack(spacing: 0) {
                ForEach(Array(parts.shown.enumerated()), id: \.offset) { i, node in
                    MenuTitleButton(title: node.title, bold: i == 0,
                                    makeMenu: { AXMenu(element: node.element) })
                        .fixedSize()
                }
                if !parts.hidden.isEmpty {
                    MenuTitleButton(title: "»", makeMenu: {
                        let menu = NSMenu()
                        for n in parts.hidden {
                            let item = NSMenuItem(title: n.title, action: nil, keyEquivalent: "")
                            item.submenu = AXMenu(element: n.element)
                            menu.addItem(item)
                        }
                        return menu
                    })
                    .fixedSize()
                }
            }
            .id(model.appID)
            .transition(.opacity)

            Spacer(minLength: 8)

            if model.showStatus { StatusView() }
        }
        .padding(.horizontal, 6)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous)
            .strokeBorder(Color.primary.opacity(0.08), lineWidth: 0.5))
        .animation(.easeInOut(duration: 0.2), value: model.appID)
    }
}

/// Botón AppKit con resaltado al pasar el ratón; abre un menú o ejecuta una acción.
final class PopupButton: NSButton {
    var makeMenu: (() -> NSMenu)?
    var onClick: (() -> Void)?

    override init(frame: NSRect) {
        super.init(frame: frame)
        isBordered = false
        wantsLayer = true
        layer?.cornerRadius = 6
        target = self
        action = #selector(clicked)
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) no implementado") }

    override var intrinsicContentSize: NSSize {
        let s = super.intrinsicContentSize
        return NSSize(width: s.width + 16, height: 22)
    }

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        trackingAreas.forEach(removeTrackingArea)
        addTrackingArea(NSTrackingArea(rect: bounds,
                                       options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect],
                                       owner: self))
    }

    override func mouseEntered(with event: NSEvent) { setHover(true) }
    override func mouseExited(with event: NSEvent) { setHover(false) }

    private func setHover(_ on: Bool) {
        guard let layer else { return }
        let to = (on ? NSColor.labelColor.withAlphaComponent(0.12) : NSColor.clear).cgColor
        let anim = CABasicAnimation(keyPath: "backgroundColor")
        anim.fromValue = layer.presentation()?.backgroundColor ?? layer.backgroundColor
        anim.toValue = to
        anim.duration = 0.12
        layer.add(anim, forKey: "highlight")
        layer.backgroundColor = to
    }

    @objc private func clicked() {
        if let makeMenu {
            setHover(true)
            makeMenu().popUp(positioning: nil, at: NSPoint(x: 0, y: -2), in: self)
            let p = convert(window?.mouseLocationOutsideOfEventStream ?? .zero, from: nil)
            setHover(bounds.contains(p))
        } else {
            onClick?()
        }
    }
}

struct MenuTitleButton: NSViewRepresentable {
    var title: String = ""
    var symbol: String? = nil
    var bold = false
    var makeMenu: (() -> NSMenu)? = nil
    var onClick: (() -> Void)? = nil

    func makeNSView(context: Context) -> PopupButton { PopupButton(frame: .zero) }

    func updateNSView(_ button: PopupButton, context: Context) {
        button.attributedTitle = NSAttributedString(string: title, attributes: [
            .font: MenuMetrics.font(bold: bold),
            .foregroundColor: NSColor.labelColor
        ])
        if let symbol,
           let img = NSImage(systemSymbolName: symbol, accessibilityDescription: nil)?
                .withSymbolConfiguration(.init(pointSize: 13, weight: .regular)) {
            button.image = img
            button.imagePosition = title.isEmpty ? .imageOnly : .imageLeading
            button.contentTintColor = .labelColor
        } else {
            button.image = nil
            button.imagePosition = .noImage
        }
        button.makeMenu = makeMenu
        button.onClick = onClick
    }
}
