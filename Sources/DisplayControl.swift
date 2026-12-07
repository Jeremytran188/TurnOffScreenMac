import CoreGraphics
import Darwin
import Foundation

struct DisplaySnapshot {
    let builtIn: CGDirectDisplayID?
    let externalDisplays: [CGDirectDisplayID]

    var hasExtendedDisplay: Bool {
        externalDisplays.contains { CGDisplayIsInMirrorSet($0) == 0 }
    }

    var canTurnOffBuiltIn: Bool {
        guard let builtIn, CGDisplayIsActive(builtIn) != 0,
              CGDisplayIsInMirrorSet(builtIn) == 0 else { return false }

        return externalDisplays.contains {
            CGDisplayIsActive($0) != 0 && CGDisplayIsInMirrorSet($0) == 0
        }
    }
}

enum DisplayError: LocalizedError {
    case unavailable
    case noExtendedDisplay
    case builtInNotFound
    case configurationFailed(String, CGError)

    var errorDescription: String? {
        switch self {
        case .unavailable:
            return "Display switching is unavailable on this macOS version."
        case .noExtendedDisplay:
            return "An active extended display is required."
        case .builtInNotFound:
            return "macOS couldn't find the built-in display."
        case let .configurationFailed(operation, error):
            return "\(operation) failed (\(error.rawValue))."
        }
    }
}

final class DisplayControl {
    private typealias ListDisplays = @convention(c) (
        UInt32, UnsafeMutablePointer<CGDirectDisplayID>?, UnsafeMutablePointer<UInt32>?
    ) -> CGError
    private typealias ConfigureEnabled = @convention(c) (
        CGDisplayConfigRef?, CGDirectDisplayID, Bool
    ) -> CGError

    private let skyLight = dlopen(
        "/System/Library/PrivateFrameworks/SkyLight.framework/SkyLight",
        RTLD_LAZY | RTLD_LOCAL
    )

    private lazy var listDisplays = resolve(
        ["SLSGetDisplayList", "CGSGetDisplayList"], as: ListDisplays.self
    )
    private lazy var configureEnabled = resolve(
        ["SLSConfigureDisplayEnabled", "CGSConfigureDisplayEnabled"], as: ConfigureEnabled.self
    )

    deinit {
        if let skyLight { dlclose(skyLight) }
    }

    var isAvailable: Bool {
        listDisplays != nil && configureEnabled != nil
    }

    func snapshot() throws -> DisplaySnapshot {
        let online = try displayList(using: CGGetOnlineDisplayList)
        return DisplaySnapshot(
            builtIn: online.first { CGDisplayIsBuiltin($0) != 0 },
            externalDisplays: online.filter { CGDisplayIsBuiltin($0) == 0 }
        )
    }

    func setBuiltInEnabled(_ enabled: Bool) throws {
        guard let listDisplays, let configureEnabled else { throw DisplayError.unavailable }

        // The public list loses the built-in ID when the panel is switched off.
        // Confirm that SkyLight can find it before allowing the off transaction.
        let knownBuiltIns = try displayList(using: listDisplays).filter {
            CGDisplayIsBuiltin($0) != 0
        }
        let current = try snapshot()
        let display: CGDirectDisplayID
        if enabled {
            guard let builtIn = current.builtIn ?? knownBuiltIns.first else {
                throw DisplayError.builtInNotFound
            }
            display = builtIn
        } else {
            guard current.canTurnOffBuiltIn else { throw DisplayError.noExtendedDisplay }
            guard let builtIn = current.builtIn, knownBuiltIns.contains(builtIn) else {
                throw DisplayError.builtInNotFound
            }
            display = builtIn
        }

        var configuration: CGDisplayConfigRef?
        try check(CGBeginDisplayConfiguration(&configuration), "Starting display configuration")
        guard let configuration else {
            throw DisplayError.configurationFailed("Starting display configuration", .failure)
        }
        let result = configureEnabled(configuration, display, enabled)
        guard result == .success else {
            CGCancelDisplayConfiguration(configuration)
            throw DisplayError.configurationFailed("Switching the built-in display", result)
        }
        try check(
            CGCompleteDisplayConfiguration(configuration, .forAppOnly),
            "Applying display configuration"
        )
    }

    private func resolve<T>(_ names: [String], as type: T.Type) -> T? {
        guard let skyLight else { return nil }
        for name in names {
            if let symbol = dlsym(skyLight, name) {
                return unsafeBitCast(symbol, to: type)
            }
        }
        return nil
    }

    private func displayList(using list: ListDisplays) throws -> [CGDirectDisplayID] {
        // SkyLight includes offline displays, so allow room for more than the active layout.
        var displays = [CGDirectDisplayID](repeating: 0, count: 64)
        var count: UInt32 = 0
        try check(list(UInt32(displays.count), &displays, &count), "Reading displays")
        return Array(displays.prefix(Int(count))).filter { $0 != 0 }
    }

    private func check(_ result: CGError, _ operation: String) throws {
        guard result == .success else { throw DisplayError.configurationFailed(operation, result) }
    }
}
