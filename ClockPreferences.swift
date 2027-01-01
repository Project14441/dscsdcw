import SwiftUI
import Observation

@Observable
final class ClockPreferences {
    var animated = true
    var showSeconds = false
    var accent = Color.white
    var scale: Double = 1
}
