import AppKit
import Carbon

class HotkeyMonitor {
    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private var registeredHotkeys: [String: Prompt] = [:]

    func startMonitoring() {
        let eventMask = (1 << CGEventType.keyDown.rawValue)

        guard let eventTap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: CGEventMask(eventMask),
            callback: { (proxy, type, event, refcon) -> Unmanaged<CGEvent>? in
                let monitor = Unmanaged<HotkeyMonitor>.fromOpaque(refcon!).takeUnretainedValue()
                return monitor.handleKeyEvent(proxy: proxy, type: type, event: event)
            },
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        ) else {
            print("Failed to create event tap")
            return
        }

        self.eventTap = eventTap

        runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, eventTap, 0)
        CFRunLoopAddSource(CFRunLoopGetCurrent(), runLoopSource, .commonModes)
        CGEvent.tapEnable(tap: eventTap, enable: true)

        print("Hotkey monitoring started")
    }

    func stopMonitoring() {
        if let eventTap = eventTap {
            CGEvent.tapEnable(tap: eventTap, enable: false)
            CFRunLoopRemoveSource(CFRunLoopGetCurrent(), runLoopSource, .commonModes)
        }
    }

    func registerHotkey(for prompt: Prompt) {
        if let hotkey = prompt.hotkey {
            registeredHotkeys[hotkey] = prompt
        }
    }

    func unregisterHotkey(for prompt: Prompt) {
        if let hotkey = prompt.hotkey {
            registeredHotkeys.removeValue(forKey: hotkey)
        }
    }

    private func handleKeyEvent(proxy: CGEventTapProxy, type: CGEventType, event: CGEvent) -> Unmanaged<CGEvent>? {
        if type == .keyDown {
            let keyCode = event.getIntegerValueField(.keyboardEventKeycode)
            let flags = event.flags

            let hotkeyString = buildHotkeyString(keyCode: keyCode, flags: flags)

            if let prompt = registeredHotkeys[hotkeyString] {
                // Execute prompt
                DispatchQueue.main.async {
                    // Get app state and execute
                    // This is a simplified version - in real implementation,
                    // you would get the app state from a shared instance
                    print("Hotkey triggered for prompt: \(prompt.name)")
                }
                return nil // Consume the event
            }
        }

        return Unmanaged.passRetained(event)
    }

    private func buildHotkeyString(keyCode: Int64, flags: CGEventFlags) -> String {
        var components: [String] = []

        if flags.contains(.maskCommand) {
            components.append("⌘")
        }
        if flags.contains(.maskShift) {
            components.append("⇧")
        }
        if flags.contains(.maskAlternate) {
            components.append("⌥")
        }
        if flags.contains(.maskControl) {
            components.append("⌃")
        }

        // Convert keyCode to character
        let key = keyCodeToString(keyCode)
        components.append(key)

        return components.joined()
    }

    private func keyCodeToString(_ keyCode: Int64) -> String {
        switch keyCode {
        case 0: return "A"
        case 1: return "S"
        case 2: return "D"
        case 3: return "F"
        case 4: return "H"
        case 5: return "G"
        case 6: return "Z"
        case 7: return "X"
        case 8: return "C"
        case 9: return "V"
        case 11: return "B"
        case 12: return "Q"
        case 13: return "W"
        case 14: return "E"
        case 15: return "R"
        case 16: return "Y"
        case 17: return "T"
        case 31: return "O"
        case 32: return "U"
        case 34: return "I"
        case 35: return "P"
        case 37: return "L"
        case 38: return "J"
        case 40: return "K"
        case 45: return "N"
        case 46: return "M"
        default: return "\(keyCode)"
        }
    }
}
