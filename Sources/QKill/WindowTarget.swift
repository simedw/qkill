import CoreGraphics
import Foundation

struct WindowTarget: Equatable, Sendable {
    let processIdentifier: pid_t
    let ownerName: String
    let windowNumber: CGWindowID
    let bounds: CGRect
    let layer: Int
}

enum WindowTargetFinder {
    static func target(
        at point: CGPoint,
        windows: [[String: Any]],
        excluding excludedProcessIdentifiers: Set<pid_t>
    ) -> WindowTarget? {
        windows.lazy.compactMap(makeTarget).first { target in
            !excludedProcessIdentifiers.contains(target.processIdentifier)
                && target.bounds.contains(point)
        }
    }

    static func onScreenWindows() -> [[String: Any]] {
        let options: CGWindowListOption = [
            .optionOnScreenOnly,
            .excludeDesktopElements
        ]
        return CGWindowListCopyWindowInfo(options, kCGNullWindowID) as? [[String: Any]] ?? []
    }

    private static func makeTarget(from dictionary: [String: Any]) -> WindowTarget? {
        guard
            let processIdentifier = number(dictionary[kCGWindowOwnerPID as String]).map({ pid_t($0) }),
            processIdentifier > 1,
            let windowNumber = number(dictionary[kCGWindowNumber as String]).map({ CGWindowID($0) }),
            let boundsDictionary = dictionary[kCGWindowBounds as String] as? NSDictionary,
            let bounds = CGRect(dictionaryRepresentation: boundsDictionary),
            !bounds.isEmpty
        else {
            return nil
        }

        let alpha = dictionary[kCGWindowAlpha as String] as? Double ?? 1
        guard alpha > 0.01 else { return nil }

        return WindowTarget(
            processIdentifier: processIdentifier,
            ownerName: dictionary[kCGWindowOwnerName as String] as? String ?? "Unknown",
            windowNumber: windowNumber,
            bounds: bounds,
            layer: number(dictionary[kCGWindowLayer as String]) ?? 0
        )
    }

    private static func number(_ value: Any?) -> Int? {
        switch value {
        case let value as Int:
            value
        case let value as NSNumber:
            value.intValue
        default:
            nil
        }
    }
}
