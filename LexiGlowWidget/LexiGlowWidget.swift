import WidgetKit
import SwiftUI

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> Entry { Entry(date: .now, word: Word.starter[0]) }
    func getSnapshot(in context: Context, completion: @escaping (Entry) -> Void) { completion(Entry(date: .now, word: word(for: .now))) }
    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> Void) {
        let now = Date(); let entries = (0..<12).map { offset -> Entry in
            let date = Calendar.current.date(byAdding: .minute, value: offset * 30, to: now)!
            return Entry(date: date, word: word(for: date))
        }
        completion(Timeline(entries: entries, policy: .atEnd))
    }
    private func word(for date: Date) -> Word { Word.starter[abs(Int(date.timeIntervalSince1970 / 1800)) % Word.starter.count] }
}

struct Entry: TimelineEntry { let date: Date; let word: Word }

struct LexiGlowWidgetView: View {
    @Environment(\.widgetFamily) var family
    let entry: Entry
    var body: some View {
        switch family {
        case .accessoryInline: Text("\(entry.word.term): \(entry.word.definition)")
        case .accessoryCircular: ZStack { AccessoryWidgetBackground(); Text(entry.word.term.prefix(2)).font(.headline.bold()) }
        case .accessoryRectangular:
            VStack(alignment: .leading) { Text(entry.word.term).font(.headline); Text(entry.word.definition).font(.caption).lineLimit(2) }
        default:
            VStack(alignment: .leading, spacing: 8) {
                HStack { Image(systemName: "sparkles"); Spacer(); Text(entry.date, style: .time).font(.caption2) }
                Text(entry.word.term).font(.title2.bold())
                Text(entry.word.phonetic).font(.caption).opacity(0.75)
                Text(entry.word.definition).font(.caption).lineLimit(family == .systemMedium ? 3 : 2)
                Spacer()
                Text("Tap to review").font(.caption2).opacity(0.65)
            }.containerBackground(.indigo.gradient, for: .widget).foregroundStyle(.white).widgetURL(URL(string: "lexiglow://review"))
        }
    }
}

@main
struct LexiGlowWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "LexiGlowWidget", provider: Provider()) { entry in LexiGlowWidgetView(entry: entry) }
            .configurationDisplayName("Vocabulary Glow")
            .description("A new word at a glance.")
            .supportedFamilies([.systemSmall, .systemMedium, .accessoryInline, .accessoryCircular, .accessoryRectangular])
    }
}
