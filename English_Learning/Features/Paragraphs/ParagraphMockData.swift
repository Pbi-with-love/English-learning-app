import Foundation

/// Mock reading passages for Spec 005 aligned with the NordicLingo Read mockups.
enum ParagraphMockData {
    static let paragraphs: [ParagraphItem] = [
        sauna,
        cafe,
        forest,
        work
    ]

    static let initialScores: [String: Int] = [
        "cafe": 3,
        "forest": 2
    ]

    private static let sauna = ParagraphItem(
        id: "sauna",
        topic: .dailyLife,
        level: .a2,
        readTime: "3 min read",
        targetTitle: "Lauantai saunassa",
        translatedTitle: "Saturday at the sauna",
        paragraphs: [
            "Lauantaina illalla lämmitämme saunan kotona. Ulkona on jo viileää, mutta saunassa on lämmin ja rauhallinen tunnelma. Heitän löylyä kiukaalle ja kuuntelen veden sihinää.",
            "Saunan jälkeen juomme kylmää mehua parvekkeella ja syömme tuoreita karjalanpiirakoita."
        ],
        fullTranslation: "On Saturday evening we heat the sauna at home. Outside it is already cool, but in the sauna the atmosphere is warm and peaceful. I throw water on the stove and listen to the hiss of the steam. After the sauna we drink cold juice on the balcony and eat fresh Karelian pastries.",
        glossary: [
            "lauantaina": WordGloss(lemma: "lauantai", meaning: "on Saturday"),
            "illalla": WordGloss(lemma: "ilta", meaning: "in the evening"),
            "lämmitämme": WordGloss(lemma: "lämmittää", meaning: "we heat"),
            "saunan": WordGloss(lemma: "sauna", meaning: "the sauna"),
            "kotona": WordGloss(lemma: "kotona", meaning: "at home"),
            "ulkona": WordGloss(lemma: "ulkona", meaning: "outside"),
            "on": WordGloss(lemma: "olla", meaning: "is"),
            "jo": WordGloss(lemma: "jo", meaning: "already"),
            "viileää": WordGloss(lemma: "viileä", meaning: "cool"),
            "mutta": WordGloss(lemma: "mutta", meaning: "but"),
            "saunassa": WordGloss(lemma: "sauna", meaning: "in the sauna"),
            "lämmin": WordGloss(lemma: "lämmin", meaning: "warm"),
            "ja": WordGloss(lemma: "ja", meaning: "and"),
            "rauhallinen": WordGloss(lemma: "rauhallinen", meaning: "peaceful"),
            "tunnelma": WordGloss(lemma: "tunnelma", meaning: "atmosphere"),
            "heitän": WordGloss(lemma: "heittää", meaning: "I throw"),
            "löylyä": WordGloss(lemma: "löyly", meaning: "steam (on sauna stones)"),
            "kiukaalle": WordGloss(lemma: "kiuas", meaning: "onto the sauna stove"),
            "kuuntelen": WordGloss(lemma: "kuunnella", meaning: "I listen to"),
            "veden": WordGloss(lemma: "vesi", meaning: "of the water"),
            "sihinää": WordGloss(lemma: "sihinä", meaning: "hiss"),
            "jälkeen": WordGloss(lemma: "jälkeen", meaning: "after"),
            "juomme": WordGloss(lemma: "juoda", meaning: "we drink"),
            "kylmää": WordGloss(lemma: "kylmä", meaning: "cold"),
            "mehua": WordGloss(lemma: "mehu", meaning: "juice"),
            "parvekkeella": WordGloss(lemma: "parveke", meaning: "on the balcony"),
            "syömme": WordGloss(lemma: "syödä", meaning: "we eat"),
            "tuoreita": WordGloss(lemma: "tuore", meaning: "fresh"),
            "karjalanpiirakoita": WordGloss(lemma: "karjalanpiirakka", meaning: "Karelian pastries")
        ],
        questions: [
            ParagraphQuizQuestion(
                id: "sauna-q1",
                prompt: "What do they do right after the sauna?",
                options: [
                    "Drink cold juice and eat Karelian pastries",
                    "Go for a walk in the autumn forest",
                    "Make hot coffee inside the sauna"
                ],
                correctIndex: 0,
                evidenceQuote: "Saunan jälkeen juomme kylmää mehua parvekkeella ja syömme tuoreita karjalanpiirakoita."
            ),
            ParagraphQuizQuestion(
                id: "sauna-q2",
                prompt: "When do they heat the sauna?",
                options: [
                    "Sunday morning",
                    "Saturday evening",
                    "Friday afternoon"
                ],
                correctIndex: 1,
                evidenceQuote: "Lauantaina illalla lämmitämme saunan kotona."
            ),
            ParagraphQuizQuestion(
                id: "sauna-q3",
                prompt: "What is the weather like outside?",
                options: [
                    "Cool",
                    "Hot and sunny",
                    "Stormy and rainy"
                ],
                correctIndex: 0,
                evidenceQuote: "Ulkona on jo viileää, mutta saunassa on lämmin ja rauhallinen tunnelma."
            )
        ],
        audioDurationSeconds: 52
    )

    private static let cafe = ParagraphItem(
        id: "cafe",
        topic: .culture,
        level: .a2,
        readTime: "3 min read",
        targetTitle: "Korvapuusti ja kahvi",
        translatedTitle: "Cinnamon bun and coffee",
        paragraphs: [
            "Pieni kahvila kulman takana tuoksuu kanelilta ja tuoreelta kahvilta. Tilaan suodatinkahvin kauramaidolla sekä lämpimän korvapuustin.",
            "Istun ikkunan ääreen ja luen kirjaa, kun sade ropisee rauhallisesti katuun."
        ],
        fullTranslation: "The small café around the corner smells of cinnamon and fresh coffee. I order a filter coffee with oat milk and a warm cinnamon bun. I sit by the window and read a book while rain patters gently on the street.",
        glossary: [
            "pieni": WordGloss(lemma: "pieni", meaning: "small"),
            "kahvila": WordGloss(lemma: "kahvila", meaning: "café"),
            "kulman": WordGloss(lemma: "kulma", meaning: "of the corner"),
            "takana": WordGloss(lemma: "takana", meaning: "behind / around"),
            "tuoksuu": WordGloss(lemma: "tuoksua", meaning: "smells of"),
            "kanelilta": WordGloss(lemma: "kaneli", meaning: "cinnamon"),
            "ja": WordGloss(lemma: "ja", meaning: "and"),
            "tuoreelta": WordGloss(lemma: "tuore", meaning: "fresh"),
            "kahvilta": WordGloss(lemma: "kahvi", meaning: "coffee"),
            "tilaan": WordGloss(lemma: "tilata", meaning: "I order"),
            "suodatinkahvin": WordGloss(lemma: "suodatinkahvi", meaning: "filter coffee"),
            "kauramaidolla": WordGloss(lemma: "kauramaito", meaning: "with oat milk"),
            "sekä": WordGloss(lemma: "sekä", meaning: "as well as"),
            "lämpimän": WordGloss(lemma: "lämmin", meaning: "warm"),
            "korvapuustin": WordGloss(lemma: "korvapuusti", meaning: "cinnamon bun"),
            "istun": WordGloss(lemma: "istua", meaning: "I sit"),
            "ikkunan": WordGloss(lemma: "ikkuna", meaning: "of the window"),
            "ääreen": WordGloss(lemma: "ääreen", meaning: "next to / by"),
            "luen": WordGloss(lemma: "lukea", meaning: "I read"),
            "kirjaa": WordGloss(lemma: "kirja", meaning: "a book"),
            "kun": WordGloss(lemma: "kun", meaning: "while"),
            "sade": WordGloss(lemma: "sade", meaning: "rain"),
            "ropisee": WordGloss(lemma: "ropista", meaning: "patters"),
            "rauhallisesti": WordGloss(lemma: "rauhallisesti", meaning: "peacefully"),
            "katuun": WordGloss(lemma: "katu", meaning: "onto the street")
        ],
        questions: [
            ParagraphQuizQuestion(
                id: "cafe-q1",
                prompt: "What does the narrator order with filter coffee?",
                options: [
                    "A warm cinnamon bun",
                    "A slice of blueberry pie",
                    "Cold apple juice"
                ],
                correctIndex: 0,
                evidenceQuote: "Tilaan suodatinkahvin kauramaidolla sekä lämpimän korvapuustin."
            ),
            ParagraphQuizQuestion(
                id: "cafe-q2",
                prompt: "Where does the narrator sit?",
                options: [
                    "On an outdoor bench",
                    "By the window",
                    "At the counter"
                ],
                correctIndex: 1,
                evidenceQuote: "Istun ikkunan ääreen ja luen kirjaa, kun sade ropisee rauhallisesti katuun."
            ),
            ParagraphQuizQuestion(
                id: "cafe-q3",
                prompt: "What is the weather like outside?",
                options: [
                    "Snowing heavily",
                    "Raining gently",
                    "Windy and bright"
                ],
                correctIndex: 1,
                evidenceQuote: "Istun ikkunan ääreen ja luen kirjaa, kun sade ropisee rauhallisesti katuun."
            )
        ],
        audioDurationSeconds: 48
    )

    private static let forest = ParagraphItem(
        id: "forest",
        topic: .nature,
        level: .a2,
        readTime: "3 min read",
        targetTitle: "Metsäretki syksyllä",
        translatedTitle: "Autumn walk in the forest",
        paragraphs: [
            "Syyskuussa metsä on täynnä keltaisia ja punaisia lehtiä. Kävelemme kapeaa polkua pitkin ja etsimme kantarelleja korin pohjalle.",
            "Tauolla juomme termospullosta lämmintä teetä ja kuuntelemme lintujen ääniä."
        ],
        fullTranslation: "In September the forest is full of yellow and red leaves. We walk along a narrow path and look for chanterelles for the basket. During a break we drink warm tea from a thermos and listen to the sounds of birds.",
        glossary: [
            "syyskuussa": WordGloss(lemma: "syyskuu", meaning: "in September"),
            "metsä": WordGloss(lemma: "metsä", meaning: "forest"),
            "on": WordGloss(lemma: "olla", meaning: "is"),
            "täynnä": WordGloss(lemma: "täynnä", meaning: "full of"),
            "keltaisia": WordGloss(lemma: "keltainen", meaning: "yellow"),
            "ja": WordGloss(lemma: "ja", meaning: "and"),
            "punaisia": WordGloss(lemma: "punainen", meaning: "red"),
            "lehtiä": WordGloss(lemma: "lehti", meaning: "leaves"),
            "kävelemme": WordGloss(lemma: "kävellä", meaning: "we walk"),
            "kapeaa": WordGloss(lemma: "kapea", meaning: "narrow"),
            "polkua": WordGloss(lemma: "polku", meaning: "path"),
            "pitkin": WordGloss(lemma: "pitkin", meaning: "along"),
            "etsimme": WordGloss(lemma: "etsiä", meaning: "we look for"),
            "kantarelleja": WordGloss(lemma: "kantarelli", meaning: "chanterelles"),
            "korin": WordGloss(lemma: "kori", meaning: "of the basket"),
            "pohjalle": WordGloss(lemma: "pohja", meaning: "to the bottom"),
            "tauolla": WordGloss(lemma: "tauko", meaning: "on a break"),
            "juomme": WordGloss(lemma: "juoda", meaning: "we drink"),
            "termospullosta": WordGloss(lemma: "termospullo", meaning: "from a thermos"),
            "lämmintä": WordGloss(lemma: "lämmin", meaning: "warm"),
            "teetä": WordGloss(lemma: "tee", meaning: "tea"),
            "kuuntelemme": WordGloss(lemma: "kuunnella", meaning: "we listen to"),
            "lintujen": WordGloss(lemma: "lintu", meaning: "of birds"),
            "ääniä": WordGloss(lemma: "ääni", meaning: "sounds")
        ],
        questions: [
            ParagraphQuizQuestion(
                id: "forest-q1",
                prompt: "What are they looking for along the path?",
                options: [
                    "Chanterelles",
                    "Pine cones",
                    "Blueberries"
                ],
                correctIndex: 0,
                evidenceQuote: "Kävelemme kapeaa polkua pitkin ja etsimme kantarelleja korin pohjalle."
            ),
            ParagraphQuizQuestion(
                id: "forest-q2",
                prompt: "What do they drink during their break?",
                options: [
                    "Cold water",
                    "Warm tea from a thermos",
                    "Black coffee"
                ],
                correctIndex: 1,
                evidenceQuote: "Tauolla juomme termospullosta lämmintä teetä ja kuuntelemme lintujen ääniä."
            ),
            ParagraphQuizQuestion(
                id: "forest-q3",
                prompt: "What colors are the leaves in the forest?",
                options: [
                    "Yellow and red",
                    "Bright green",
                    "Dark blue"
                ],
                correctIndex: 0,
                evidenceQuote: "Syyskuussa metsä on täynnä keltaisia ja punaisia lehtiä."
            )
        ],
        audioDurationSeconds: 45
    )

    private static let work = ParagraphItem(
        id: "work",
        topic: .work,
        level: .a2,
        readTime: "4 min read",
        targetTitle: "Etätyöpäivä kotona",
        translatedTitle: "A remote workday at home",
        paragraphs: [
            "Aloitan työpäivän kello kahdeksan keittiön pöydän ääressä. Ensin vastaan tärkeisiin sähköposteihin ja osallistun lyhyeen tiimipalaveriin.",
            "Lounaan jälkeen käyn nopealla kävelyllä puistossa, jotta jaksan keskittyä iltapäivällä."
        ],
        fullTranslation: "I start the workday at eight o'clock at the kitchen table. First I reply to important emails and join a short team meeting. After lunch I go for a quick walk in the park so that I can focus in the afternoon.",
        glossary: [
            "aloitan": WordGloss(lemma: "aloittaa", meaning: "I start"),
            "työpäivän": WordGloss(lemma: "työpäivä", meaning: "workday"),
            "kello": WordGloss(lemma: "kello", meaning: "at (o'clock)"),
            "kahdeksan": WordGloss(lemma: "kahdeksan", meaning: "eight"),
            "keittiön": WordGloss(lemma: "keittiö", meaning: "of the kitchen"),
            "pöydän": WordGloss(lemma: "pöytä", meaning: "of the table"),
            "ääressä": WordGloss(lemma: "ääressä", meaning: "at / by"),
            "ensin": WordGloss(lemma: "ensin", meaning: "first"),
            "vastaan": WordGloss(lemma: "vastata", meaning: "I reply"),
            "tärkeisiin": WordGloss(lemma: "tärkeä", meaning: "important"),
            "sähköposteihin": WordGloss(lemma: "sähköposti", meaning: "to emails"),
            "ja": WordGloss(lemma: "ja", meaning: "and"),
            "osallistun": WordGloss(lemma: "osallistua", meaning: "I join / participate"),
            "lyhyeen": WordGloss(lemma: "lyhyt", meaning: "short"),
            "tiimipalaveriin": WordGloss(lemma: "tiimipalaveri", meaning: "team meeting"),
            "lounaan": WordGloss(lemma: "lounas", meaning: "lunch"),
            "jälkeen": WordGloss(lemma: "jälkeen", meaning: "after"),
            "käyn": WordGloss(lemma: "käydä", meaning: "I go for"),
            "nopealla": WordGloss(lemma: "nopea", meaning: "quick"),
            "kävelyllä": WordGloss(lemma: "kävely", meaning: "walk"),
            "puistossa": WordGloss(lemma: "puisto", meaning: "in the park"),
            "jotta": WordGloss(lemma: "jotta", meaning: "so that"),
            "jaksan": WordGloss(lemma: "jaksaa", meaning: "I have energy to"),
            "keskittyä": WordGloss(lemma: "keskittyä", meaning: "to focus"),
            "iltapäivällä": WordGloss(lemma: "iltapäivä", meaning: "in the afternoon")
        ],
        questions: [
            ParagraphQuizQuestion(
                id: "work-q1",
                prompt: "What time does the narrator start working?",
                options: [
                    "At eight o'clock",
                    "At nine thirty",
                    "At seven o'clock"
                ],
                correctIndex: 0,
                evidenceQuote: "Aloitan työpäivän kello kahdeksan keittiön pöydän ääressä."
            ),
            ParagraphQuizQuestion(
                id: "work-q2",
                prompt: "Why does the narrator walk in the park after lunch?",
                options: [
                    "To meet a colleague",
                    "To focus better in the afternoon",
                    "To buy groceries"
                ],
                correctIndex: 1,
                evidenceQuote: "Lounaan jälkeen käyn nopealla kävelyllä puistossa, jotta jaksan keskittyä iltapäivällä."
            ),
            ParagraphQuizQuestion(
                id: "work-q3",
                prompt: "Where does the narrator sit to work?",
                options: [
                    "At a café",
                    "At the kitchen table",
                    "In a library"
                ],
                correctIndex: 1,
                evidenceQuote: "Aloitan työpäivän kello kahdeksan keittiön pöydän ääressä."
            )
        ],
        audioDurationSeconds: 56
    )
}
