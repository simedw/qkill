import CoreGraphics
import Testing
@testable import QKill

struct WindowTargetFinderTests {
    @Test
    func choosesFrontmostWindowContainingPoint() {
        let windows = [
            window(pid: 42, name: "Front", number: 1, bounds: CGRect(x: 10, y: 10, width: 100, height: 100)),
            window(pid: 43, name: "Back", number: 2, bounds: CGRect(x: 0, y: 0, width: 200, height: 200))
        ]

        let result = WindowTargetFinder.target(
            at: CGPoint(x: 50, y: 50),
            windows: windows,
            excluding: []
        )

        #expect(result?.processIdentifier == 42)
        #expect(result?.ownerName == "Front")
    }

    @Test
    func skipsExcludedOwner() {
        let windows = [
            window(pid: 42, name: "Overlay", number: 1, bounds: CGRect(x: 0, y: 0, width: 200, height: 200)),
            window(pid: 43, name: "Target", number: 2, bounds: CGRect(x: 0, y: 0, width: 200, height: 200))
        ]

        let result = WindowTargetFinder.target(
            at: CGPoint(x: 50, y: 50),
            windows: windows,
            excluding: [42]
        )

        #expect(result?.processIdentifier == 43)
    }

    @Test
    func skipsTransparentAndMissedWindows() {
        var transparent = window(
            pid: 42,
            name: "Transparent",
            number: 1,
            bounds: CGRect(x: 0, y: 0, width: 200, height: 200)
        )
        transparent[kCGWindowAlpha as String] = 0.0

        let windows = [
            transparent,
            window(pid: 43, name: "Miss", number: 2, bounds: CGRect(x: 300, y: 300, width: 20, height: 20))
        ]

        let result = WindowTargetFinder.target(
            at: CGPoint(x: 50, y: 50),
            windows: windows,
            excluding: []
        )

        #expect(result == nil)
    }

    private func window(
        pid: Int,
        name: String,
        number: Int,
        bounds: CGRect
    ) -> [String: Any] {
        [
            kCGWindowOwnerPID as String: pid,
            kCGWindowOwnerName as String: name,
            kCGWindowNumber as String: number,
            kCGWindowBounds as String: bounds.dictionaryRepresentation,
            kCGWindowLayer as String: 0,
            kCGWindowAlpha as String: 1.0
        ]
    }
}

struct CommandLineInterfaceTests {
    @Test
    func noArgumentsStartsTargeting() throws {
        #expect(try CommandLineInterface.parse([]) == .run)
    }

    @Test(arguments: ["-h", "--help"])
    func recognizesHelp(_ argument: String) throws {
        #expect(try CommandLineInterface.parse([argument]) == .help)
    }

    @Test(arguments: ["-V", "--version"])
    func recognizesVersion(_ argument: String) throws {
        #expect(try CommandLineInterface.parse([argument]) == .version)
    }

    @Test
    func rejectsUnexpectedArgument() {
        #expect(throws: CommandLineError.unexpectedArgument("--wat")) {
            try CommandLineInterface.parse(["--wat"])
        }
    }
}
