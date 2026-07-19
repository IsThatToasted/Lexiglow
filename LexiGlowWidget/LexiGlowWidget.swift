import WidgetKit
import SwiftUI

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> Entry { Entry(date: .now, word: Word.starter[0]) }
    func getSnapshot(in context: Context, completion: @escaping (Entry) -> Void) { completion(Entry(date: .now, word: word(for: .now))) }
    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> Void) {
        let now = Date()
        let entries = (0..<24).compactMap { offset -> Entry? in
            guard let date = Calendar.current.date(byAdding: .minute, value: offset * 30, to: now) else { return nil }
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
    private var url: URL? { URL(string: "lexiglow://word?term=\(entry.word.term.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? entry.word.term)") }
    var body: some View {
        Group {
            switch family {
            case .accessoryInline: Text("\(entry.word.term): \(entry.word.definition)")
            case .accessoryCircular: ZStack { AccessoryWidgetBackground(); Text(entry.word.term.prefix(2)).font(.headline.bold()) }
            case .accessoryRectangular:
                VStack(alignment: .leading) { Text(entry.word.term).font(.headline); Text(entry.word.definition).font(.caption).lineLimit(2) }
            default:
                VStack(alignment: .leading, spacing: 8) {
                    HStack { Image(systemName: "sparkles"); Spacer(); Text("LEXIGLOW").font(.caption2.bold()) }
                    Text(entry.word.term).font(.title2.bold())
                    Text(entry.word.phonetic).font(.caption).opacity(0.8)
                    Text(entry.word.definition).font(.caption).lineLimit(family == .systemMedium ? 3 : 2)
                    Spacer(); Text("Tap to explore").font(.caption2).opacity(0.7)
                }.containerBackground(.indigo.gradient, for: .widget).foregroundStyle(.white)
            }
        }.widgetURL(url)
    }
}

@main struct LexiGlowWidget: Widget {
    let kind = "com.brianchambers.lexiglow.word-widget.v2"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in LexiGlowWidgetView(entry: entry) }
            .configurationDisplayName("LexiGlow Word")
            .description("Learn a fresh English word from your Home or Lock Screen.")
            .supportedFamilies([.systemSmall, .systemMedium, .accessoryInline, .accessoryCircular, .accessoryRectangular])
    }
}
