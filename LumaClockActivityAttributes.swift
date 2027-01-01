import ActivityKit

struct LumaClockActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var usesAnimatedStyle: Bool
    }
    var label: String
}
