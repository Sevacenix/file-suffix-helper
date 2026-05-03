import AppKit

private enum ApplicationLifetime {
    static let delegate = AppDelegate()
}

let app = NSApplication.shared

app.delegate = ApplicationLifetime.delegate
app.setActivationPolicy(.regular)
app.run()
