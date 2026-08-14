import AppKit
import Darwin

@MainActor
final class QKillApplication: NSObject, NSApplicationDelegate, TargetingOverlayDelegate {
    private let overlayController = TargetingOverlayController()
    private let protectedOwnerNames: Set<String> = ["WindowServer", "loginwindow"]

    override init() {
        super.init()
        overlayController.delegate = self
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        NSApp.activate(ignoringOtherApps: true)
        overlayController.show()
        writeStandardError("Select a window: left-click to kill, right-click to print its PID, or Escape to cancel.\n")
    }

    func targetingOverlayDidSelect(point: CGPoint, action: TargetingAction) {
        overlayController.hide()

        let excludedProcessIdentifiers: Set<pid_t> = [getpid()]
        guard let target = WindowTargetFinder.target(
            at: point,
            windows: WindowTargetFinder.onScreenWindows(),
            excluding: excludedProcessIdentifiers
        ) else {
            finish(message: "qkill: no window found at the selected point\n", status: 1)
            return
        }

        if action == .printProcessIdentifier {
            finish(
                message: "\(target.processIdentifier)\n",
                status: 0,
                fileHandle: .standardOutput
            )
            return
        }

        guard !protectedOwnerNames.contains(target.ownerName) else {
            finish(message: "qkill: refusing to kill protected process \(target.ownerName)\n", status: 1)
            return
        }

        writeStandardError("Selected \(target.ownerName) (PID \(target.processIdentifier)); sending SIGKILL.\n")

        if kill(target.processIdentifier, SIGKILL) == 0 {
            finish(message: "Killed \(target.ownerName) (PID \(target.processIdentifier)).\n", status: 0)
        } else {
            let message = String(cString: strerror(errno))
            finish(
                message: "qkill: could not kill \(target.ownerName) (PID \(target.processIdentifier)): \(message)\n",
                status: 1
            )
        }
    }

    func targetingOverlayDidCancel() {
        overlayController.hide()
        finish(message: "Cancelled.\n", status: 0)
    }

    private func finish(
        message: String,
        status: Int32,
        fileHandle: FileHandle = .standardError
    ) {
        fileHandle.write(Data(message.utf8))
        exit(status)
    }

    private func writeStandardError(_ message: String) {
        FileHandle.standardError.write(Data(message.utf8))
    }
}
