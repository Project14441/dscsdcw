import Foundation

/// Describes whether a separately supplied, compatible system integration
/// can replace the native Lock Screen clock. The ordinary app target does not
/// have permission to do this through public iOS APIs.
enum ClockReplacementAvailability: Equatable {
    case unavailable(reason: String)
    case available
}

/// Boundary between the normal LumaClock app and a future, independently
/// supported system integration. This protocol intentionally contains no
/// private API calls, exploit code, SpringBoard patching, or privilege bypass.
protocol ClockReplacementProvider {
    var availability: ClockReplacementAvailability { get }
    func apply() async throws
    func restore() async throws
}

/// Default provider for stock iOS. It reports the real limitation instead of
/// pretending that a widget or Live Activity has replaced the system clock.
struct StockIOSClockReplacementProvider: ClockReplacementProvider {
    let availability: ClockReplacementAvailability = .unavailable(
        reason: "Stock iOS does not expose a public API for replacing the native Lock Screen clock."
    )

    func apply() async throws {
        throw ClockReplacementError.notAvailable
    }

    func restore() async throws {
        // Nothing was changed by this provider, so restoration is a no-op.
    }
}

enum ClockReplacementError: LocalizedError {
    case notAvailable

    var errorDescription: String? {
        "Системная замена часов недоступна в обычном iOS-приложении."
    }
}
