import SwiftUI

@main struct HabitApp: App {
    var body: some Scene { WindowGroup { ContentView() } }
}

struct Habit: Identifiable {
    let id: String
    let name: String
    let detail: String
    let symbol: String
    let tint: Color
}

let habits = [
    Habit(id: "run", name: "Morning run", detail: "5.2 km · 28 min", symbol: "figure.run", tint: .orange),
    Habit(id: "read", name: "Read", detail: "24 pages", symbol: "book.fill", tint: .indigo),
    Habit(id: "meditate", name: "Meditate", detail: "10 min", symbol: "leaf.fill", tint: .green),
    Habit(id: "water", name: "Drink water", detail: "8 glasses", symbol: "drop.fill", tint: .cyan),
]

struct HabitLog {
    static func dayKey(_ date: Date) -> String {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: date)
    }

    static func decode(_ raw: String) -> Set<String> {
        Set(raw.split(separator: ",").map(String.init))
    }

    static func encode(_ entries: Set<String>) -> String {
        entries.sorted().joined(separator: ",")
    }

    static func streak(_ entries: Set<String>, total: Int, today: Date, calendar: Calendar = .current) -> Int {
        var count = 0
        var day = today
        if doneCount(entries, day: dayKey(day)) < total {
            day = calendar.date(byAdding: .day, value: -1, to: day)!
        }
        while doneCount(entries, day: dayKey(day)) >= total {
            count += 1
            day = calendar.date(byAdding: .day, value: -1, to: day)!
        }
        return count
    }

    static func longestStreak(_ entries: Set<String>, total: Int, calendar: Calendar = .current) -> Int {
        guard total > 0 else { return 0 }
        var counts: [String: Int] = [:]
        for entry in entries {
            guard let sep = entry.firstIndex(of: "|") else { continue }
            counts[String(entry[..<sep]), default: 0] += 1
        }
        let fullDays = counts.compactMap { $0.value >= total ? $0.key : nil }.sorted()
        let f = DateFormatter()
        f.calendar = calendar
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        var best = 0
        var current = 0
        var prev: Date?
        for key in fullDays {
            guard let date = f.date(from: key) else { continue }
            if let p = prev,
               let next = calendar.date(byAdding: .day, value: 1, to: p),
               calendar.isDate(date, inSameDayAs: next) {
                current += 1
            } else {
                current = 1
            }
            best = max(best, current)
            prev = date
        }
        return best
    }

    static func doneCount(_ entries: Set<String>, day: String) -> Int {
        entries.filter { $0.hasPrefix(day + "|") }.count
    }
}

struct ContentView: View {
    @AppStorage("habitLog") private var raw = ""
    private let today = Date()

    private var entries: Set<String> { HabitLog.decode(raw) }
    private var todayKey: String { HabitLog.dayKey(today) }
    private var doneToday: Int { HabitLog.doneCount(entries, day: todayKey) }
    private var streak: Int { HabitLog.streak(entries, total: habits.count, today: today) }
    private var longestStreak: Int { HabitLog.longestStreak(entries, total: habits.count) }

    private func isDone(_ h: Habit) -> Bool { entries.contains(todayKey + "|" + h.id) }

    private func toggle(_ h: Habit) {
        var e = entries
        let key = todayKey + "|" + h.id
        if e.contains(key) { e.remove(key) } else { e.insert(key) }
        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) { raw = HabitLog.encode(e) }
    }

    private var weekDays: [Date] {
        let cal = Calendar.current
        let start = cal.dateInterval(of: .weekOfYear, for: today)?.start ?? today
        return (0..<7).compactMap { cal.date(byAdding: .day, value: $0, to: start) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(today.formatted(.dateTime.weekday(.wide).month(.abbreviated).day()).uppercased())
                        .font(.footnote.weight(.semibold)).foregroundStyle(.secondary)
                    Text("Today").font(.system(size: 34, weight: .bold))
                }
                hero
                week
                VStack(spacing: 10) { ForEach(habits) { row($0) } }
                HStack(spacing: 10) {
                    stat("Streak", "\(streak)", streak == 1 ? "day" : "days", "flame.fill", .orange)
                    stat("Longest", "\(longestStreak)", longestStreak == 1 ? "day" : "days", "trophy.fill", .purple)
                    stat("This week", "\(weekPercent)", "%", "chart.bar.fill", .pink)
                }
                if doneToday > 0 {
                    Button("Reset today") {
                        withAnimation { raw = HabitLog.encode(entries.filter { !$0.hasPrefix(todayKey + "|") }) }
                    }
                    .font(.footnote.weight(.semibold))
                    .accessibilityIdentifier("reset-today")
                }
                Text("Tap a habit to check it off. Your progress stays on this iPhone.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 24)
        }
        .background(Color(.systemGroupedBackground))
    }

    private var weekPercent: Int {
        let total = weekDays.filter { $0 <= today }.count * habits.count
        guard total > 0 else { return 0 }
        let done = weekDays.reduce(0) { $0 + HabitLog.doneCount(entries, day: HabitLog.dayKey($1)) }
        return Int((Double(done) / Double(total) * 100).rounded())
    }

    var hero: some View {
        let fraction = Double(doneToday) / Double(habits.count)
        return HStack(spacing: 20) {
            ZStack {
                Circle().stroke(.white.opacity(0.25), lineWidth: 12)
                Circle().trim(from: 0, to: fraction)
                    .stroke(.white, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                VStack(spacing: 0) {
                    Text("\(doneToday)/\(habits.count)").font(.system(size: 24, weight: .bold, design: .rounded))
                    Text("done").font(.caption2.weight(.semibold)).opacity(0.8)
                }
            }
            .frame(width: 92, height: 92)
            .accessibilityElement(children: .combine)
            VStack(alignment: .leading, spacing: 6) {
                Label(streak > 0 ? "\(streak)-day streak" : "Start your streak today", systemImage: "flame.fill").font(.subheadline.weight(.semibold))
                Text(heroLine).font(.title3.weight(.bold)).fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .foregroundStyle(.white)
        .padding(20)
        .background(
            LinearGradient(colors: [Color(red: 0.36, green: 0.42, blue: 1.0), Color(red: 0.66, green: 0.36, blue: 0.98), Color(red: 1.0, green: 0.45, blue: 0.62)],
                           startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: 26, style: .continuous))
        .shadow(color: Color(red: 0.55, green: 0.4, blue: 1.0).opacity(0.35), radius: 18, y: 10)
    }

    private var heroLine: String {
        let left = habits.count - doneToday
        switch left {
        case 0: return "Day closed. Nice work"
        case 1: return "One more to close the day"
        default: return "\(left) habits left today"
        }
    }

    var week: some View {
        let cal = Calendar.current
        return HStack {
            ForEach(weekDays, id: \.self) { day in
                let isToday = cal.isDate(day, inSameDayAs: today)
                let fill = Double(HabitLog.doneCount(entries, day: HabitLog.dayKey(day))) / Double(habits.count)
                VStack(spacing: 8) {
                    Text(day.formatted(.dateTime.weekday(.narrow))).font(.caption.weight(.semibold))
                        .foregroundStyle(isToday ? .primary : .secondary)
                    ZStack {
                        Circle().stroke(Color(.systemGray5), lineWidth: 4)
                        Circle().trim(from: 0, to: fill)
                            .stroke(isToday ? Color.purple : Color.indigo.opacity(0.8), style: StrokeStyle(lineWidth: 4, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                    }
                    .frame(width: 28, height: 28)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.vertical, 14)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    func row(_ h: Habit) -> some View {
        let done = isDone(h)
        return Button { toggle(h) } label: {
            HStack(spacing: 14) {
                Image(systemName: h.symbol)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 40, height: 40)
                    .background(h.tint.gradient, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                VStack(alignment: .leading, spacing: 2) {
                    Text(h.name).font(.body.weight(.semibold)).foregroundStyle(.primary)
                    Text(h.detail).font(.subheadline).foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: done ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 26))
                    .foregroundStyle(done ? AnyShapeStyle(h.tint) : AnyShapeStyle(Color(.systemGray3)))
            }
            .padding(14)
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("habit-" + h.id)
        .accessibilityValue(done ? "done" : "not done")
        .sensoryFeedback(.success, trigger: done)
    }

    func stat(_ title: String, _ value: String, _ unit: String, _ symbol: String, _ tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(title, systemImage: symbol).font(.subheadline.weight(.semibold)).foregroundStyle(tint)
            HStack(alignment: .firstTextBaseline, spacing: 3) {
                Text(value).font(.system(size: 30, weight: .bold, design: .rounded))
                Text(unit).font(.subheadline.weight(.semibold)).foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}
