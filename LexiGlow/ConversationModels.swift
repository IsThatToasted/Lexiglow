import Foundation

struct ConversationTurn: Identifiable {
    let id = UUID()
    let speaker: String
    let english: String
    let spanish: String
    let suggestedReplies: [ConversationReply]
}

struct ConversationReply: Identifiable {
    let id = UUID()
    let english: String
    let spanish: String
}

struct ConversationScenario: Identifiable {
    let id: String
    let title: String
    let spanishTitle: String
    let icon: String
    let level: CEFRLevel
    let turns: [ConversationTurn]
}

enum ConversationLibrary {
    static func scenarios(for profile: LearnerProfile) -> [ConversationScenario] {
        let preferred: [ConversationScenario]
        switch profile.ageRange {
        case .child:
            preferred = [meetingSomeone, schoolDay, snackShop, familyPlans, store]
        case .teen:
            preferred = [meetingSomeone, schoolDay, snackShop, store, directions, familyPlans]
        case .youngAdult:
            preferred = [meetingSomeone, restaurant, store, directions, workCheckIn, schoolDay]
        case .adult, .establishedAdult:
            preferred = [restaurant, meetingSomeone, store, workCheckIn, directions, doctorOffice]
        case .senior:
            preferred = [restaurant, meetingSomeone, store, directions, doctorOffice, familyPlans]
        }
        let levelFiltered = preferred.filter { $0.level.rank <= max(profile.startingLevel.rank + 2, CEFRLevel.a2.rank) }
        if profile.goals.contains(.work) && !levelFiltered.contains(where: { $0.id == workCheckIn.id }) { return Array(levelFiltered + [workCheckIn]) }
        return levelFiltered
    }

    static let schoolDay = ConversationScenario(id: "school", title: "At school", spanishTitle: "En la escuela", icon: "backpack.fill", level: .a1, turns: [
        ConversationTurn(speaker: "Classmate", english: "What class do you have next?", spanish: "¿Qué clase tienes después?", suggestedReplies: [
            ConversationReply(english: "I have math next.", spanish: "Tengo matemáticas después."),
            ConversationReply(english: "I'm not sure. Let me check my schedule.", spanish: "No estoy seguro. Déjame revisar mi horario.")
        ])
    ])

    static let snackShop = ConversationScenario(id: "snack", title: "Getting a snack", spanishTitle: "Comprar una merienda", icon: "takeoutbag.and.cup.and.straw.fill", level: .a1, turns: [
        ConversationTurn(speaker: "Clerk", english: "What can I get for you?", spanish: "¿Qué te puedo dar?", suggestedReplies: [
            ConversationReply(english: "Can I have a juice, please?", spanish: "¿Me da un jugo, por favor?"),
            ConversationReply(english: "How much is this?", spanish: "¿Cuánto cuesta esto?")
        ])
    ])

    static let familyPlans = ConversationScenario(id: "family", title: "Making family plans", spanishTitle: "Hacer planes en familia", icon: "figure.2.and.child.holdinghands", level: .a2, turns: [
        ConversationTurn(speaker: "Family", english: "What should we do this weekend?", spanish: "¿Qué hacemos este fin de semana?", suggestedReplies: [
            ConversationReply(english: "I'd like to go to the park.", spanish: "Me gustaría ir al parque."),
            ConversationReply(english: "Maybe we can watch a movie together.", spanish: "Tal vez podemos ver una película juntos.")
        ])
    ])

    static let restaurant = ConversationScenario(id: "restaurant", title: "Ordering food", spanishTitle: "Pedir comida", icon: "fork.knife", level: .a1, turns: [
        ConversationTurn(speaker: "Server", english: "Hi! Are you ready to order?", spanish: "¡Hola! ¿Estás listo para ordenar?", suggestedReplies: [
            ConversationReply(english: "Yes, I'd like the chicken, please.", spanish: "Sí, quisiera el pollo, por favor."),
            ConversationReply(english: "Could I have one more minute?", spanish: "¿Me puede dar un minuto más?")
        ]),
        ConversationTurn(speaker: "Server", english: "What would you like to drink?", spanish: "¿Qué te gustaría tomar?", suggestedReplies: [
            ConversationReply(english: "Water is fine, thank you.", spanish: "Agua está bien, gracias."),
            ConversationReply(english: "Could I get an iced tea?", spanish: "¿Me puede traer un té helado?")
        ])
    ])

    static let meetingSomeone = ConversationScenario(id: "meeting", title: "Meeting someone", spanishTitle: "Conocer a alguien", icon: "person.2.fill", level: .preA1, turns: [
        ConversationTurn(speaker: "Alex", english: "Hi, I'm Alex. What's your name?", spanish: "Hola, soy Alex. ¿Cómo te llamas?", suggestedReplies: [
            ConversationReply(english: "I'm Sofia. Nice to meet you.", spanish: "Soy Sofia. Mucho gusto."),
            ConversationReply(english: "My name is Mateo.", spanish: "Me llamo Mateo.")
        ]),
        ConversationTurn(speaker: "Alex", english: "Where are you from?", spanish: "¿De dónde eres?", suggestedReplies: [
            ConversationReply(english: "I'm from Mexico.", spanish: "Soy de México."),
            ConversationReply(english: "I'm from Puerto Rico, but I live here now.", spanish: "Soy de Puerto Rico, pero ahora vivo aquí.")
        ])
    ])

    static let store = ConversationScenario(id: "store", title: "At a store", spanishTitle: "En una tienda", icon: "bag.fill", level: .a1, turns: [
        ConversationTurn(speaker: "Clerk", english: "Can I help you find something?", spanish: "¿Puedo ayudarte a encontrar algo?", suggestedReplies: [
            ConversationReply(english: "Yes, I'm looking for a jacket.", spanish: "Sí, estoy buscando una chaqueta."),
            ConversationReply(english: "I'm just looking, thank you.", spanish: "Solo estoy mirando, gracias.")
        ])
    ])

    static let workCheckIn = ConversationScenario(id: "work", title: "Quick work check-in", spanishTitle: "Conversación en el trabajo", icon: "briefcase.fill", level: .a2, turns: [
        ConversationTurn(speaker: "Coworker", english: "How is the project going?", spanish: "¿Cómo va el proyecto?", suggestedReplies: [
            ConversationReply(english: "It's going well. I should finish this afternoon.", spanish: "Va bien. Debería terminar esta tarde."),
            ConversationReply(english: "I need a little help with one part.", spanish: "Necesito un poco de ayuda con una parte.")
        ])
    ])

    static let directions = ConversationScenario(id: "directions", title: "Asking for directions", spanishTitle: "Pedir direcciones", icon: "map.fill", level: .a2, turns: [
        ConversationTurn(speaker: "You", english: "Excuse me, how do I get to the train station?", spanish: "Disculpe, ¿cómo llego a la estación de tren?", suggestedReplies: [
            ConversationReply(english: "Is it within walking distance?", spanish: "¿Se puede llegar caminando?"),
            ConversationReply(english: "Should I turn left at the light?", spanish: "¿Debo girar a la izquierda en el semáforo?")
        ])
    ])

    static let doctorOffice = ConversationScenario(id: "doctor", title: "Explaining how you feel", spanishTitle: "Explicar cómo te sientes", icon: "cross.case.fill", level: .b1, turns: [
        ConversationTurn(speaker: "Receptionist", english: "What brings you in today?", spanish: "¿Qué te trae por aquí hoy?", suggestedReplies: [
            ConversationReply(english: "I'd like to make an appointment because I haven't been feeling well.", spanish: "Quisiera hacer una cita porque no me he sentido bien."),
            ConversationReply(english: "I have a few symptoms I'd like to discuss with the doctor.", spanish: "Tengo algunos síntomas que quisiera hablar con el médico.")
        ])
    ])
}
