import Foundation

enum CommandLineAction: Equatable {
    case run
    case help
    case version
}

enum CommandLineError: Error, Equatable {
    case unexpectedArgument(String)
}

enum CommandLineInterface {
    static let version = "0.1.0"

    static let help = """
    qkill \(version) — point at a macOS window and kill its process

    USAGE:
      qkill

    CONTROLS:
      Left-click          Kill the process owning the selected window
      Right-click         Print the owning PID without killing it
      Escape              Cancel without killing anything

    OPTIONS:
      -h, --help          Show this help
      -V, --version       Show the version

    qkill sends SIGKILL, so the target cannot save work or clean up.
    """

    static func parse(_ arguments: [String]) throws -> CommandLineAction {
        guard let argument = arguments.first else { return .run }

        guard arguments.count == 1 else {
            throw CommandLineError.unexpectedArgument(arguments[1])
        }

        switch argument {
        case "-h", "--help":
            return .help
        case "-V", "--version":
            return .version
        default:
            throw CommandLineError.unexpectedArgument(argument)
        }
    }
}
