import Foundation

enum LessonKind: String, CaseIterable, Identifiable { case vocabulary, grammar, listening, writing, pronunciation, reading; var id:String { rawValue }; var icon:String { switch self { case .vocabulary:"text.book.closed"; case .grammar:"character.book.closed"; case .listening:"ear"; case .writing:"pencil.and.outline"; case .pronunciation:"waveform"; case .reading:"doc.text.magnifyingglass" } } }
struct MiniLesson: Identifiable { let id=UUID(); let title:String; let subtitle:String; let kind:LessonKind; let minutes:Int }
struct DailyChallenge: Identifiable { let id=UUID(); let title:String; let detail:String; let xp:Int }
