import AppKit

guard CommandLine.arguments.count == 5 else { exit(2) }
let app = NSApplication.shared
app.setActivationPolicy(.regular)
let alert = NSAlert()
alert.messageText = CommandLine.arguments[1]
alert.informativeText = CommandLine.arguments[2]
alert.addButton(withTitle: CommandLine.arguments[3])
alert.addButton(withTitle: CommandLine.arguments[4])
alert.buttons[0].keyEquivalent = "\r"
alert.buttons[1].keyEquivalent = ""
app.activate(ignoringOtherApps: true)
exit(alert.runModal() == .alertSecondButtonReturn ? 0 : 1)
