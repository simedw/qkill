import AppKit

enum TargetingAction: Equatable {
    case kill
    case printProcessIdentifier
}

@MainActor
protocol TargetingOverlayDelegate: AnyObject {
    func targetingOverlayDidSelect(point: CGPoint, action: TargetingAction)
    func targetingOverlayDidCancel()
}

final class TargetingView: NSView {
    weak var delegate: (any TargetingOverlayDelegate)?

    override var acceptsFirstResponder: Bool { true }

    override func resetCursorRects() {
        addCursorRect(bounds, cursor: .crosshair)
    }

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func mouseDown(with event: NSEvent) {
        delegate?.targetingOverlayDidSelect(
            point: NSEvent.mouseLocation.quartzPoint,
            action: .kill
        )
    }

    override func rightMouseDown(with event: NSEvent) {
        delegate?.targetingOverlayDidSelect(
            point: NSEvent.mouseLocation.quartzPoint,
            action: .printProcessIdentifier
        )
    }

    override func keyDown(with event: NSEvent) {
        if event.keyCode == 53 {
            delegate?.targetingOverlayDidCancel()
        } else {
            super.keyDown(with: event)
        }
    }
}

@MainActor
final class TargetingOverlayController {
    private var windows: [NSWindow] = []
    weak var delegate: (any TargetingOverlayDelegate)?

    func show() {
        windows = NSScreen.screens.map(makeWindow)
        for window in windows {
            window.orderFrontRegardless()
        }
        windows.first?.makeKey()
        windows.first?.makeFirstResponder(windows.first?.contentView)
    }

    func hide() {
        windows.forEach { $0.orderOut(nil) }
        windows.removeAll()
    }

    private func makeWindow(for screen: NSScreen) -> NSWindow {
        let window = NSWindow(
            contentRect: screen.frame,
            styleMask: .borderless,
            backing: .buffered,
            defer: false,
            screen: screen
        )
        let view = TargetingView(frame: NSRect(origin: .zero, size: screen.frame.size))
        view.delegate = delegate
        view.wantsLayer = true
        view.layer?.backgroundColor = NSColor.black.withAlphaComponent(0.001).cgColor

        window.contentView = view
        window.backgroundColor = .clear
        window.isOpaque = false
        window.hasShadow = false
        window.level = .screenSaver
        window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
        window.ignoresMouseEvents = false
        return window
    }
}

private extension CGPoint {
    var quartzPoint: CGPoint {
        let mainDisplayBounds = CGDisplayBounds(CGMainDisplayID())
        return CGPoint(x: x, y: mainDisplayBounds.maxY - y)
    }
}
