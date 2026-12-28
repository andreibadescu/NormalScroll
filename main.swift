import AppKit
import ServiceManagement

nonisolated(unsafe) var tap: CFMachPort?

// Wheel mice send discrete (non-continuous) scroll events; trackpads and Magic Mouse send continuous ones.
func reverse(_ event: CGEvent) {
    let ints: [CGEventField] = [.scrollWheelEventDeltaAxis1, .scrollWheelEventDeltaAxis2,
                                .scrollWheelEventPointDeltaAxis1, .scrollWheelEventPointDeltaAxis2]
    let fixed: [CGEventField] = [.scrollWheelEventFixedPtDeltaAxis1, .scrollWheelEventFixedPtDeltaAxis2]
    let intValues = ints.map { event.getIntegerValueField($0) }
    let fixedValues = fixed.map { event.getDoubleValueField($0) }
    for (field, value) in zip(ints, intValues) { event.setIntegerValueField(field, value: -value) }
    for (field, value) in zip(fixed, fixedValues) { event.setDoubleValueField(field, value: -value) }
}

func installTap() -> Bool {
    guard AXIsProcessTrusted(), let port = CGEvent.tapCreate(
        tap: .cgSessionEventTap, place: .headInsertEventTap, options: .defaultTap,
        eventsOfInterest: 1 << CGEventType.scrollWheel.rawValue,
        callback: { _, type, event, _ in
            switch type {
            case .tapDisabledByTimeout, .tapDisabledByUserInput:
                if let tap { CGEvent.tapEnable(tap: tap, enable: true) }
            case .scrollWheel where event.getIntegerValueField(.scrollWheelEventIsContinuous) == 0:
                reverse(event)
            default: break
            }
            return Unmanaged.passUnretained(event)
        }, userInfo: nil)
    else { return false }
    tap = port
    CFRunLoopAddSource(CFRunLoopGetMain(), CFMachPortCreateRunLoopSource(nil, port, 0), .commonModes)
    return true
}

final class App: NSObject, NSApplicationDelegate, NSMenuDelegate {
    let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    let status = NSMenuItem(title: "", action: nil, keyEquivalent: "")
    let login = NSMenuItem(title: "Launch at Login", action: #selector(toggleLogin), keyEquivalent: "")

    func applicationDidFinishLaunching(_: Notification) {
        item.button?.image = NSImage(systemSymbolName: "computermouse", accessibilityDescription: "NormalScroll")
        let menu = NSMenu()
        menu.delegate = self
        status.target = self
        login.target = self
        menu.addItem(status)
        menu.addItem(login)
        menu.addItem(.separator())
        menu.addItem(withTitle: "Quit NormalScroll", action: #selector(NSApplication.terminate), keyEquivalent: "q")
        item.menu = menu

        let prompt = ["AXTrustedCheckOptionPrompt": true] as CFDictionary
        if !AXIsProcessTrustedWithOptions(prompt) || !installTap() {
            Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { timer in
                if MainActor.assumeIsolated({ installTap() }) { timer.invalidate() }
            }
        }
    }

    func menuWillOpen(_: NSMenu) {
        status.title = tap == nil ? "Allow Access in System Settings…" : "Reversing Mouse Scroll"
        status.action = tap == nil ? #selector(openSettings) : nil
        login.state = SMAppService.mainApp.status == .enabled ? .on : .off
    }

    @objc func openSettings() {
        NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!)
    }

    @objc func toggleLogin() {
        let service = SMAppService.mainApp
        try? service.status == .enabled ? service.unregister() : service.register()
    }
}

let app = NSApplication.shared
let delegate = App()
app.delegate = delegate
app.run()
