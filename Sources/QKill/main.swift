import AppKit
import Darwin
import Foundation

func write(_ message: String, to fileHandle: FileHandle) {
    fileHandle.write(Data(message.utf8))
}

do {
    switch try CommandLineInterface.parse(Array(CommandLine.arguments.dropFirst())) {
    case .run:
        let application = NSApplication.shared
        let delegate = QKillApplication()
        application.delegate = delegate
        application.run()
    case .help:
        write(CommandLineInterface.help + "\n", to: .standardOutput)
    case .version:
        write("qkill \(CommandLineInterface.version)\n", to: .standardOutput)
    }
} catch let CommandLineError.unexpectedArgument(argument) {
    write("qkill: unexpected argument '\(argument)'\nTry 'qkill --help' for more information.\n", to: .standardError)
    exit(64)
}
