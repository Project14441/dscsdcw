import ActivityKit
import WidgetKit
import SwiftUI

struct LumaClockLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: LumaClockActivityAttributes.self) { context in
            HStack(spacing: 12) {
                Image(systemName: "clock.fill").font(.title2)
                VStack(alignment: .leading, spacing: 3) {
                    Text(context.attributes.label).font(.caption).foregroundStyle(.secondary)
                    Text(Date.now, style: .time)
                        .font(.system(size: 34, weight: .bold, design: .rounded)).monospacedDigit()
                        .contentTransition(.numericText())
                }
                Spacer(minLength: 0)
                Text("LIVE").font(.caption2.bold()).padding(.horizontal, 8).padding(.vertical, 5)
                    .background(.white.opacity(0.12), in: Capsule())
            }
            .padding(.vertical, 8)
            .activityBackgroundTint(.black)
            .activitySystemActionForegroundColor(.white)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Image(systemName: "clock.fill")
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text(Date.now, style: .time).font(.headline.monospacedDigit())
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text("LumaClock · Anime clock").font(.caption).foregroundStyle(.secondary)
                }
            } compactLeading: {
                Image(systemName: "clock.fill")
            } compactTrailing: {
                Text(Date.now, style: .time).font(.caption2.monospacedDigit())
            } minimal: {
                Image(systemName: "clock.fill")
            }
            .keylineTint(.white)
        }
    }
}
