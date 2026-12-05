import AppKit

/// Presentation only. Controls retain their targets, key equivalents and responder behavior.
enum AppStyle {
    static func background(material: NSVisualEffectView.Material = .underWindowBackground) -> NSVisualEffectView {
        let view = ThemedVisualEffectView()
        view.material = material
        view.blendingMode = .behindWindow
        view.state = .followsWindowActiveState
        return view
    }

    static func glass(around content: NSView, cornerRadius: CGFloat = 18) -> NSView {
        if #available(macOS 26.0, *) {
            let glass = NSGlassEffectView()
            glass.style = .regular
            glass.cornerRadius = cornerRadius
            glass.contentView = content
            // Xcode 27 adds this SDK property; keep builds with Xcode 26 working.
            #if compiler(>=6.4)
            if #available(macOS 27.0, *) { glass.effectIsInteractive = true }
            #endif
            return glass
        }
        let effect = background(material: .headerView)
        effect.blendingMode = .withinWindow
        effect.wantsLayer = true
        effect.layer?.cornerRadius = cornerRadius
        effect.layer?.masksToBounds = true
        content.translatesAutoresizingMaskIntoConstraints = false
        effect.addSubview(content)
        NSLayoutConstraint.activate([
            content.topAnchor.constraint(equalTo: effect.topAnchor),
            content.bottomAnchor.constraint(equalTo: effect.bottomAnchor),
            content.leadingAnchor.constraint(equalTo: effect.leadingAnchor),
            content.trailingAnchor.constraint(equalTo: effect.trailingAnchor)
        ])
        return effect
    }

    static func configureField(_ field: NSTextField) {
        field.bezelStyle = .roundedBezel
        field.controlSize = .regular
        field.font = .monospacedSystemFont(ofSize: 12, weight: .regular)
    }

    static func configureButton(_ button: NSButton) {
        button.bezelStyle = .rounded
        button.controlSize = .regular
        if #available(macOS 26.0, *) {
            button.borderShape = .capsule
        }
    }

    /// Dialog shortcuts are dispatched by the mapping monitor, so accept buttons carry no
    /// key equivalent. Tint them instead so every dialog still shows its primary action.
    static func markPrimary(_ button: NSButton) {
        button.bezelColor = ThemeManager.accentColor
        if #available(macOS 26.0, *) { button.tintProminence = .primary }
    }

    /// Paths keep their meaningful end (the folder name) visible when space runs out.
    /// The field editor still scrolls horizontally while the path is being edited.
    static func configurePathField(_ field: NSTextField) {
        configureField(field)
        field.usesSingleLineMode = true
        field.cell?.wraps = false
        field.cell?.isScrollable = false
        field.lineBreakMode = .byTruncatingHead
    }

    // MARK: Shared dialog metrics

    static let dialogInsets = NSEdgeInsets(top: 18, left: 20, bottom: 18, right: 20)
    static let windowInsets = NSEdgeInsets(top: 14, left: 14, bottom: 14, right: 14)
    static let fieldHeight: CGFloat = 28
    static let buttonSpacing: CGFloat = 10

    /// The caption above or beside a form control.
    static func fieldLabel(_ title: String) -> NSTextField {
        let label = NSTextField(labelWithString: title)
        label.font = .systemFont(ofSize: 12, weight: .medium)
        return label
    }

    /// Secondary explanatory text below a control or in a footer.
    static func hint(_ text: String) -> NSTextField {
        let label = NSTextField(wrappingLabelWithString: text)
        styleHint(label)
        return label
    }

    static func styleHint(_ label: NSTextField) {
        label.font = .systemFont(ofSize: 11)
        label.textColor = .secondaryLabelColor
    }

    static func styleError(_ label: NSTextField) {
        label.font = .systemFont(ofSize: 12)
        label.textColor = .systemRed
    }

    /// The prominent subject line at the top of a dialog.
    static func headline(_ text: String) -> NSTextField {
        let label = NSTextField(wrappingLabelWithString: text)
        label.font = .systemFont(ofSize: 15, weight: .semibold)
        return label
    }

    /// Plain text cell for tool tables. It draws vertically centered in rows of any height
    /// and is still an `NSTextField`, so callers keep reading `stringValue` directly.
    static func tableLabel(_ text: String, truncation: NSLineBreakMode = .byTruncatingMiddle) -> NSTextField {
        let field = TableLabel(labelWithString: text)
        field.font = .systemFont(ofSize: 12)
        field.lineBreakMode = truncation
        return field
    }

    /// Centers a fixed-size control (checkbox, progress bar) vertically within a table row.
    static func tableCell(centering control: NSView, leading: CGFloat = 0, fillsWidth: Bool = false) -> NSTableCellView {
        let cell = NSTableCellView()
        control.translatesAutoresizingMaskIntoConstraints = false
        cell.addSubview(control)
        var constraints = [
            control.centerYAnchor.constraint(equalTo: cell.centerYAnchor),
            control.leadingAnchor.constraint(equalTo: cell.leadingAnchor, constant: leading)
        ]
        if fillsWidth { constraints.append(control.trailingAnchor.constraint(equalTo: cell.trailingAnchor, constant: -leading)) }
        NSLayoutConstraint.activate(constraints)
        return cell
    }
}

final class TableLabel: NSTextField {
    override class var cellClass: AnyClass? {
        get { VerticallyCenteredTextFieldCell.self }
        set {}
    }
}

/// Single-line label cell that centers its text instead of pinning it to the top edge.
final class VerticallyCenteredTextFieldCell: NSTextFieldCell {
    override func drawingRect(forBounds rect: NSRect) -> NSRect {
        var result = super.drawingRect(forBounds: rect)
        guard let font else { return result }
        let lineHeight = ceil(font.ascender - font.descender + font.leading)
        if lineHeight < result.height {
            result.origin.y += floor((result.height - lineHeight) / 2)
            result.size.height = lineHeight
        }
        return result
    }
}

/// Tints native materials without interfering with their content or hit testing.
private final class ThemeTintView: NSView {
    override func hitTest(_ point: NSPoint) -> NSView? { nil }
}

private final class ThemedVisualEffectView: NSVisualEffectView {
    private let tint = ThemeTintView()
    private var themeObserver: NSObjectProtocol?

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        tint.wantsLayer = true
        tint.translatesAutoresizingMaskIntoConstraints = false
        addSubview(tint)
        NSLayoutConstraint.activate([
            tint.leadingAnchor.constraint(equalTo: leadingAnchor),
            tint.trailingAnchor.constraint(equalTo: trailingAnchor),
            tint.topAnchor.constraint(equalTo: topAnchor),
            tint.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
        themeObserver = NotificationCenter.default.addObserver(forName: ThemeManager.didChange, object: nil, queue: .main) { [weak self] _ in
            self?.updateTint()
        }
        updateTint()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) is unsupported") }
    deinit { if let themeObserver { NotificationCenter.default.removeObserver(themeObserver) } }

    override func viewDidChangeEffectiveAppearance() {
        super.viewDidChangeEffectiveAppearance()
        updateTint()
    }

    private func updateTint() {
        effectiveAppearance.performAsCurrentDrawingAppearance {
            tint.layer?.backgroundColor = (ThemeManager.theme == .paneRook ? NSColor.clear : ThemeManager.accentColor.withAlphaComponent(0.055)).cgColor
        }
    }
}

/// An opaque reading surface; system colors follow appearance and increased contrast.
final class PaneSurface: NSView {
    var isActive = false { didSet { updateColors() } }
    private var themeObserver: NSObjectProtocol?

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
        layer?.cornerRadius = 6
        layer?.cornerCurve = .continuous
        layer?.masksToBounds = true
        themeObserver = NotificationCenter.default.addObserver(forName: ThemeManager.didChange, object: nil, queue: .main) { [weak self] _ in
            self?.updateColors()
        }
        updateColors()
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) is unsupported") }
    deinit { if let themeObserver { NotificationCenter.default.removeObserver(themeObserver) } }
    override func viewDidChangeEffectiveAppearance() {
        super.viewDidChangeEffectiveAppearance()
        updateColors()
    }
    private func updateColors() {
        effectiveAppearance.performAsCurrentDrawingAppearance {
            layer?.backgroundColor = ThemeManager.surfaceColor.cgColor
            layer?.borderWidth = isActive ? 1 : 0.5
            layer?.borderColor = (isActive ? ThemeManager.accentColor.withAlphaComponent(0.65) : .separatorColor).cgColor
        }
    }
}
