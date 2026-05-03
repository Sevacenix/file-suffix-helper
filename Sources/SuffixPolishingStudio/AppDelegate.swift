import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var windowController: MainWindowController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        configureMenu()
        showMainWindow()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if !flag {
            showMainWindow()
        }

        return true
    }

    private func configureMenu() {
        let mainMenu = NSMenu()
        let appMenuItem = NSMenuItem()
        let appMenu = NSMenu()

        let showWindowItem = NSMenuItem(
            title: AppText.showWindow,
            action: #selector(showWindowFromMenu),
            keyEquivalent: "0"
        )
        showWindowItem.target = self

        appMenu.addItem(showWindowItem)
        appMenu.addItem(NSMenuItem.separator())
        appMenu.addItem(
            NSMenuItem(
                title: AppText.quitApp,
                action: #selector(NSApplication.terminate(_:)),
                keyEquivalent: "q"
            )
        )

        appMenuItem.submenu = appMenu
        mainMenu.addItem(appMenuItem)
        NSApplication.shared.mainMenu = mainMenu
    }

    @objc private func showWindowFromMenu() {
        showMainWindow()
    }

    private func showMainWindow() {
        let controller: MainWindowController

        if let existingController = windowController {
            controller = existingController
        } else {
            controller = MainWindowController()
            windowController = controller
        }

        controller.showWindow()
        NSApplication.shared.activate(ignoringOtherApps: true)
    }
}
