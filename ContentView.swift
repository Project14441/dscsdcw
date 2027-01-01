import SwiftUI
import ActivityKit

struct ContentView: View {
    @AppStorage("clock.animated") private var animated = true
    @AppStorage("clock.showSeconds") private var showSeconds = false
    @AppStorage("clock.scale") private var scale = 1.0
    @State private var activityID: String?
    @State private var message: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    header
                    previewCard
                    settingsCard
                    systemStatusCard
                    lockScreenCard
                    limitationNote
                }
                .padding(20)
            }
            .background(Color.black)
            .toolbar(.hidden, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
    }

    private var header: some View {
        HStack(spacing: 14) {
            Image(systemName: "clock.badge.checkmark")
                .font(.system(size: 30, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 58, height: 58)
                .background(.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 18))
            VStack(alignment: .leading, spacing: 3) {
                Text("LumaClock").font(.system(size: 27, weight: .bold))
                Text("Anime clock studio").font(.subheadline).foregroundStyle(.secondary)
            }
            Spacer()
            Text("26.5+").font(.caption.bold()).padding(.horizontal, 10).padding(.vertical, 6)
                .background(.white.opacity(0.1), in: Capsule())
        }
    }

    private var previewCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionTitle("Предпросмотр", subtitle: "Анимация оригинальных цифр LumaClock")
            ZStack {
                RoundedRectangle(cornerRadius: 26).fill(
                    LinearGradient(colors: [Color(red: 0.10, green: 0.12, blue: 0.18), .black], startPoint: .topLeading, endPoint: .bottomTrailing)
                )
                TimelineView(.periodic(from: .now, by: showSeconds ? 1 : 30)) { context in
                    let formatter = DateFormatter()
                    formatter.locale = Locale(identifier: "en_GB")
                    formatter.dateFormat = showSeconds ? "HH:mm:ss" : "HH:mm"
                    let timeString = formatter.string(from: context.date)
                    HStack(spacing: 1) {
                        ForEach(Array(timeString.enumerated()), id: \.offset) { _, character in
                            if character == ":" {
                                colon
                            } else {
                                digit(String(character))
                            }
                        }
                    }
                    .scaleEffect(scale)
                    .padding(.vertical, 30)
                }
            }
            .frame(height: 190)
            HStack {
                Label(animated ? "Анимация включена" : "Статичный стиль", systemImage: animated ? "play.circle.fill" : "pause.circle.fill")
                    .font(.caption).foregroundStyle(.secondary)
                Spacer()
                Text(showSeconds ? "ЧЧ:ММ:СС" : "ЧЧ:ММ").font(.caption.monospaced()).foregroundStyle(.tertiary)
            }
        }
    }

    @ViewBuilder private func digit(_ value: String) -> some View {
        if animated {
            AnimatedGIFView(name: "fc_anime_a_\(value)")
                .frame(width: 42, height: 94)
        } else {
            AnimatedGIFView(name: "fc_anime_s_\(value)")
                .frame(width: 42, height: 94)
        }
    }

    private var colon: some View {
        AnimatedGIFView(name: animated ? "fc_anime_a_colon" : "fc_anime_s_colon")
            .frame(width: 20, height: 94)
    }

    private var settingsCard: some View {
        VStack(alignment: .leading, spacing: 18) {
            sectionTitle("Оформление", subtitle: "Настройки предпросмотра")
            Toggle("Анимированные цифры", isOn: $animated).tint(.white)
            Toggle("Показывать секунды в предпросмотре", isOn: $showSeconds).tint(.white)
            VStack(alignment: .leading, spacing: 8) {
                HStack { Text("Размер"); Spacer(); Text("\(Int(scale * 100))%").foregroundStyle(.secondary).monospacedDigit() }
                Slider(value: $scale, in: 0.7...1.35, step: 0.05).tint(.white)
            }
        }
        .padding(20)
        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 22))
    }

    private var systemStatusCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("Системная замена часов", subtitle: "Проверка целевого устройства")
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "lock.slash.fill")
                    .font(.title2)
                    .foregroundStyle(.orange)
                VStack(alignment: .leading, spacing: 5) {
                    Text("Пока недоступна на этой конфигурации")
                        .font(.headline)
                    Text("iPhone 17 Pro · A19 Pro · iOS 26.5. Обычная IPA не может заменить системные часы, а публично подтверждённой совместимой системной среды для этой конфигурации нет.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            Text("LumaClock сохраняет анимации и настройки, чтобы их можно было подключить к системному адаптеру, если появится подтверждённая поддержка.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(20)
        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 22))
    }

    private var lockScreenCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionTitle("Экран блокировки", subtitle: "Доступная интеграция через Live Activity")
            Text("Live Activity отображается в выделенной области iOS и не заменяет большие системные часы.")
                .font(.subheadline).foregroundStyle(.secondary)
            Button {
                Task { await toggleActivity() }
            } label: {
                Label(activityID == nil ? "Запустить Live Activity" : "Остановить Live Activity", systemImage: activityID == nil ? "play.fill" : "stop.fill")
                    .font(.headline).frame(maxWidth: .infinity).padding(.vertical, 15)
                    .background(.white, in: RoundedRectangle(cornerRadius: 15)).foregroundStyle(.black)
            }
            if let message { Text(message).font(.caption).foregroundStyle(.secondary) }
        }
        .padding(20)
        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 22))
    }

    private var limitationNote: some View {
        Label {
            Text("Важно: обычное приложение iOS не может подменить системный вид часов SpringBoard. Для этого нужна поддерживаемая системная среда и отдельная интеграция.")
        } icon: { Image(systemName: "info.circle.fill") }
        .font(.caption).foregroundStyle(.secondary)
        .padding(.horizontal, 4)
    }

    private func sectionTitle(_ title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.title3.bold())
            Text(subtitle).font(.caption).foregroundStyle(.secondary)
        }
    }

    @MainActor private func toggleActivity() async {
        if let activity = Activity<LumaClockActivityAttributes>.activities.first {
            await activity.end(nil, dismissalPolicy: .immediate)
            activityID = nil
            message = "Live Activity остановлена."
            return
        }
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            message = "Live Activities отключены в настройках iOS."
            return
        }
        do {
            let attributes = LumaClockActivityAttributes(label: "LumaClock")
            let state = LumaClockActivityAttributes.ContentState(usesAnimatedStyle: animated)
            let activity = try Activity.request(attributes: attributes, content: ActivityContent(state: state, staleDate: nil), pushType: nil)
            activityID = activity.id
            message = "Live Activity запущена."
        } catch {
            message = "Не удалось запустить: \(error.localizedDescription)"
        }
    }
}
