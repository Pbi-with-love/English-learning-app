import Foundation

/// Bundled mock content for the Roleplay path and lesson player.
enum RoleplayMock {
    static let vocabulary: [VocabItem] = [
        VocabItem(
            id: "kahvi",
            term: "kahvi",
            translation: "coffee",
            lemma: "kahvi",
            example: "Yksi kahvi, kiitos."
        ),
        VocabItem(
            id: "kauramaito",
            term: "kauramaito",
            translation: "oat milk",
            lemma: "kauramaito",
            example: "Onko teillä kauramaitoa?"
        ),
        VocabItem(
            id: "kiitos",
            term: "kiitos",
            translation: "thank you, please",
            lemma: "kiitos",
            example: "Kortilla, kiitos."
        ),
        VocabItem(
            id: "haluta",
            term: "haluta",
            translation: "to want",
            lemma: "haluta",
            example: "Haluaisin myös korvapuustin."
        ),
        VocabItem(
            id: "teillä",
            term: "teillä",
            translation: "at you (plural / polite)",
            lemma: "te",
            example: "Onko teillä kauramaitoa?"
        ),
    ]

    static let buyingCoffeeLesson = RoleplayLesson(
        id: "fi-a1-store-coffee",
        pair: LanguagePair(source: .en, target: .fi),
        level: .a1,
        unit: "Unit 1 · Kaupassa – At the store",
        title: "Buying coffee",
        subtitle: "Café roleplay",
        goal: "Order a coffee and ask for oat milk",
        iconName: "cup.and.saucer.fill",
        turns: [
            RoleplayTurn(
                id: "turn-1-npc",
                speaker: .npc,
                text: "Hei! Mitä saisi olla?",
                translation: "Hi! What would you like?",
                audio: "fi_store_01.mp3"
            ),
            RoleplayTurn(
                id: "turn-1-user",
                speaker: .user,
                type: .chooseReply,
                options: ["Yksi kahvi, kiitos.", "Minä olen kahvi.", "Kahvi on hyvä."],
                answer: 0,
                explanations: [
                    nil,
                    "'Minä olen kahvi' means 'I am coffee'.",
                    "'Kahvi on hyvä' means 'Coffee is good'.",
                ],
                items: ["kahvi", "kiitos"],
                canonicalReply: "Yksi kahvi, kiitos."
            ),
            RoleplayTurn(
                id: "turn-2-npc",
                speaker: .npc,
                text: "Haluatko maitoa kahviin?",
                translation: "Would you like milk in your coffee?",
                audio: "fi_store_02.mp3"
            ),
            RoleplayTurn(
                id: "turn-2-user",
                speaker: .user,
                type: .fillBlank,
                prompt: "Onko teillä ___?",
                options: ["kauramaitoa", "kauramaito", "kahvia", "vettä"],
                answer: 0,
                explanations: [
                    nil,
                    "'kauramaito' is nominative; after 'Onko teillä' use the partitive 'kauramaitoa'.",
                    "'kahvia' means 'coffee', not 'oat milk'.",
                    "'vettä' means 'water'.",
                ],
                items: ["kauramaito"],
                canonicalReply: "Onko teillä kauramaitoa?"
            ),
            RoleplayTurn(
                id: "turn-3-npc",
                speaker: .npc,
                text: "Totta kai, meillä on kauramaitoa!",
                translation: "Of course, we have oat milk!",
                audio: "fi_store_03.mp3"
            ),
            RoleplayTurn(
                id: "turn-3-user",
                speaker: .user,
                type: .wordBank,
                prompt: "Build: 'I would like a cinnamon bun too.'",
                options: ["Haluaisin", "myös", "korvapuustin.", "kahvin", "minulla"],
                answerWords: ["Haluaisin", "myös", "korvapuustin."],
                explanations: [
                    "Check the word order: 'Haluaisin myös korvapuustin.' means 'I would like a cinnamon bun too.'"
                ],
                items: ["haluta"],
                canonicalReply: "Haluaisin myös korvapuustin."
            ),
            RoleplayTurn(
                id: "turn-4-npc",
                speaker: .npc,
                text: "Lämmitetäänkö korvapuusti?",
                translation: "Shall I warm up the cinnamon bun?",
                audio: "fi_store_04.mp3"
            ),
            RoleplayTurn(
                id: "turn-4-user",
                speaker: .user,
                audio: "fi_store_04.mp3",
                type: .listenChoose,
                prompt: "Listen to the barista and choose what they asked",
                options: [
                    "Shall I warm up the bun?",
                    "Would you like a receipt?",
                    "Do you want to sit inside?",
                ],
                answer: 0,
                explanations: [
                    nil,
                    "Receipt is 'kuitti', not mentioned here.",
                    "Sitting inside is 'sisällä'.",
                ],
                items: ["teillä"],
                canonicalReply: "Kyllä, kiitos!"
            ),
            RoleplayTurn(
                id: "turn-5-npc",
                speaker: .npc,
                text: "Ole hyvä! Tässä on kahvisi ja korvapuusti.",
                translation: "Here you go! Here is your coffee and cinnamon bun.",
                audio: "fi_store_05.mp3"
            ),
            RoleplayTurn(
                id: "turn-5-user",
                speaker: .user,
                type: .matchPairs,
                prompt: "Match each Finnish word with its English meaning",
                pairs: [
                    MatchPair(id: "pair-kahvi", target: "kahvi", meaning: "coffee"),
                    MatchPair(id: "pair-kauramaito", target: "kauramaito", meaning: "oat milk"),
                    MatchPair(id: "pair-kiitos", target: "kiitos", meaning: "thank you"),
                    MatchPair(id: "pair-yksi", target: "yksi", meaning: "one"),
                ],
                items: ["kahvi", "kauramaito", "kiitos"],
                canonicalReply: "Kiitos paljon!"
            ),
            RoleplayTurn(
                id: "turn-6-npc",
                speaker: .npc,
                text: "Se tekee kuusi euroa. Kortilla vai käteisellä?",
                translation: "That's six euros. By card or cash?",
                audio: "fi_store_06.mp3"
            ),
            RoleplayTurn(
                id: "turn-6-user",
                speaker: .user,
                type: .chooseReply,
                options: ["Kortilla, kiitos.", "Minä olen kortti.", "Kuusi kahvia."],
                answer: 0,
                explanations: [
                    nil,
                    "'Minä olen kortti' means 'I am a card'.",
                    "'Kuusi kahvia' means 'Six coffees'.",
                ],
                items: ["kiitos"],
                canonicalReply: "Kortilla, kiitos."
            ),
        ],
        vocabulary: vocabulary
    )

    static let units: [PathUnit] = [
        PathUnit(
            id: "unit-1",
            title: "Unit 1 · Kaupassa – At the store",
            level: .a1,
            unlockHint: nil,
            lessons: [
                PathLessonNode(
                    id: "u1-l1",
                    title: "Greetings & numbers",
                    shortLabel: "Greetings",
                    subtitle: "Store roleplay",
                    goal: "Say hello and count items from one to ten.",
                    turnCount: 5,
                    iconName: "hand.wave.fill",
                    state: .completed
                ),
                PathLessonNode(
                    id: "u1-l2",
                    title: "Finding groceries",
                    shortLabel: "Groceries",
                    subtitle: "Store roleplay",
                    goal: "Ask where milk, bread, and fruit are in the aisle.",
                    turnCount: 5,
                    iconName: "basket.fill",
                    state: .completed
                ),
                PathLessonNode(
                    id: "u1-l3",
                    title: "At the checkout",
                    shortLabel: "Checkout",
                    subtitle: "Store roleplay",
                    goal: "Ask for a bag and pay by card politely.",
                    turnCount: 6,
                    iconName: "creditcard.fill",
                    state: .completed
                ),
                PathLessonNode(
                    id: "u1-l4",
                    title: "Buying coffee",
                    shortLabel: "Buying coffee",
                    subtitle: "Café roleplay",
                    goal: "Order a coffee and ask for oat milk",
                    turnCount: 6,
                    iconName: "cup.and.saucer.fill",
                    state: .current
                ),
                PathLessonNode(
                    id: "u1-l5",
                    title: "Paying the bill",
                    shortLabel: "Paying",
                    subtitle: "Café roleplay",
                    goal: "Ask for the receipt and thank the cashier.",
                    turnCount: 5,
                    iconName: "receipt",
                    state: .locked
                ),
            ]
        ),
        PathUnit(
            id: "unit-2",
            title: "Unit 2 · Matkalla – Travel",
            level: .a1,
            unlockHint: "Complete Unit 1 to unlock 5 new dialogues",
            lessons: [
                PathLessonNode(
                    id: "u2-l1",
                    title: "Buying a tram ticket",
                    shortLabel: "Tram ticket",
                    subtitle: "Travel roleplay",
                    goal: "Choose a zone and buy a single ticket.",
                    turnCount: 5,
                    iconName: "tram.fill",
                    state: .locked
                ),
                PathLessonNode(
                    id: "u2-l2",
                    title: "Asking directions",
                    shortLabel: "Directions",
                    subtitle: "Travel roleplay",
                    goal: "Ask where the nearest train station is.",
                    turnCount: 6,
                    iconName: "map.fill",
                    state: .locked
                ),
                PathLessonNode(
                    id: "u2-l3",
                    title: "At the hotel",
                    shortLabel: "Hotel",
                    subtitle: "Travel roleplay",
                    goal: "Check in and ask about breakfast hours.",
                    turnCount: 6,
                    iconName: "bed.double.fill",
                    state: .locked
                ),
                PathLessonNode(
                    id: "u2-l4",
                    title: "Ordering dinner",
                    shortLabel: "Dinner",
                    subtitle: "Travel roleplay",
                    goal: "Read the menu and order a main course.",
                    turnCount: 7,
                    iconName: "fork.knife",
                    state: .locked
                ),
                PathLessonNode(
                    id: "u2-l5",
                    title: "Weekend plans",
                    shortLabel: "Weekend",
                    subtitle: "Travel roleplay",
                    goal: "Chat about weather and weekend plans.",
                    turnCount: 6,
                    iconName: "flag.fill",
                    state: .locked
                ),
            ]
        ),
    ]

    /// Returns a playable lesson for the given node ID, defaulting to the full Buying coffee script.
    static func lesson(for nodeId: String) -> RoleplayLesson {
        if let unit = units.first(where: { $0.lessons.contains(where: { $0.id == nodeId }) }),
           let node = unit.lessons.first(where: { $0.id == nodeId }) {
            return RoleplayLesson(
                id: node.id,
                pair: buyingCoffeeLesson.pair,
                level: unit.level,
                unit: unit.title,
                title: node.title,
                subtitle: node.subtitle,
                goal: node.goal,
                iconName: node.iconName,
                turns: buyingCoffeeLesson.turns,
                vocabulary: buyingCoffeeLesson.vocabulary
            )
        }
        return buyingCoffeeLesson
    }
}
