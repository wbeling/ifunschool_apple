import Foundation

// MARK: - Languages: Parts of Speech & Prepositions (56)
// Reuses SubjectChoice, pickSubject(for:), and verbLTR(_:) from QuestionGenerator+EnglishIrregularVerbs.swift

enum PartOfSpeech: String, CaseIterable {
    case noun
    case verb
    case adjective
    case adverb
    case preposition
    case pronoun
    case conjunction
    case interjection

    var names: [String: String] {
        switch self {
        case .noun: return ["en": "Noun", "pl": "Rzeczownik", "de": "Nomen", "es": "Sustantivo", "fr": "Nom", "he": "שם עצם"]
        case .verb: return ["en": "Verb", "pl": "Czasownik", "de": "Verb", "es": "Verbo", "fr": "Verbe", "he": "פועל"]
        case .adjective: return ["en": "Adjective", "pl": "Przymiotnik", "de": "Adjektiv", "es": "Adjetivo", "fr": "Adjectif", "he": "שם תואר"]
        case .adverb: return ["en": "Adverb", "pl": "Przysłówek", "de": "Adverb", "es": "Adverbio", "fr": "Adverbe", "he": "תואר הפועל"]
        case .preposition: return ["en": "Preposition", "pl": "Przyimek", "de": "Präposition", "es": "Preposición", "fr": "Préposition", "he": "מילת יחס"]
        case .pronoun: return ["en": "Pronoun", "pl": "Zaimek", "de": "Pronomen", "es": "Pronombre", "fr": "Pronom", "he": "כינוי גוף"]
        case .conjunction: return ["en": "Conjunction", "pl": "Spójnik", "de": "Konjunktion", "es": "Conjunción", "fr": "Conjonction", "he": "מילת חיבור"]
        case .interjection: return ["en": "Interjection", "pl": "Wykrzyknik", "de": "Interjektion", "es": "Interjección", "fr": "Interjection", "he": "מילת קריאה"]
        }
    }

    var pluralNames: [String: String] {
        switch self {
        case .noun: return ["en": "Nouns", "pl": "Rzeczowniki", "de": "Nomen", "es": "Sustantivos", "fr": "Noms", "he": "שמות עצם"]
        case .verb: return ["en": "Verbs", "pl": "Czasowniki", "de": "Verben", "es": "Verbos", "fr": "Verbes", "he": "פעלים"]
        case .adjective: return ["en": "Adjectives", "pl": "Przymiotniki", "de": "Adjektive", "es": "Adjetivos", "fr": "Adjectifs", "he": "שמות תואר"]
        case .adverb: return ["en": "Adverbs", "pl": "Przysłówki", "de": "Adverbien", "es": "Adverbios", "fr": "Adverbes", "he": "תוארי הפועל"]
        case .preposition: return ["en": "Prepositions", "pl": "Przyimki", "de": "Präpositionen", "es": "Preposiciones", "fr": "Prépositions", "he": "מילות יחס"]
        case .pronoun: return ["en": "Pronouns", "pl": "Zaimki", "de": "Pronomen", "es": "Pronombres", "fr": "Pronoms", "he": "כינויי גוף"]
        case .conjunction: return ["en": "Conjunctions", "pl": "Spójniki", "de": "Konjunktionen", "es": "Conjunciones", "fr": "Conjonctions", "he": "מילות חיבור"]
        case .interjection: return ["en": "Interjections", "pl": "Wykrzykniki", "de": "Interjektionen", "es": "Interjecciones", "fr": "Interjections", "he": "מילות קריאה"]
        }
    }

    var confusingParts: [PartOfSpeech] {
        switch self {
        case .noun: return [.verb, .adjective, .pronoun, .adverb]
        case .verb: return [.noun, .adjective, .adverb, .preposition]
        case .adjective: return [.adverb, .noun, .verb, .pronoun]
        case .adverb: return [.adjective, .preposition, .conjunction, .verb]
        case .preposition: return [.conjunction, .adverb, .pronoun, .verb]
        case .pronoun: return [.noun, .adjective, .conjunction, .preposition]
        case .conjunction: return [.preposition, .adverb, .pronoun, .interjection]
        case .interjection: return [.adverb, .conjunction, .adjective, .noun]
        }
    }
}

enum GrammarItemKind: String, CaseIterable {
    case preposition
    case partOfSpeech
    case wordForm
    case posMultiSelect

    var names: [String: String] {
        switch self {
        case .preposition: return ["en": "Preposition", "pl": "Przyimek", "de": "Präposition", "es": "Preposición", "fr": "Préposition", "he": "מילת יחס"]
        case .partOfSpeech: return ["en": "Part of Speech", "pl": "Część mowy", "de": "Wortart", "es": "Categoría gramatical", "fr": "Nature du mot", "he": "חלק דיבר"]
        case .wordForm: return ["en": "Word Form", "pl": "Forma wyrazu", "de": "Wortform", "es": "Forma de palabra", "fr": "Forme du mot", "he": "צורת מילה"]
        case .posMultiSelect: return ["en": "Classify Words", "pl": "Klasyfikacja słów", "de": "Wortarten wählen", "es": "Clasificar palabras", "fr": "Classer les mots", "he": "מיון מילים"]
        }
    }
}

enum GrammarMode {
    case prepositionBlank(templates: [String], subjectGroup: VerbSubjectGroup, correct: String, distractors: [String])
    case identifyPOS(templates: [String], subjectGroup: VerbSubjectGroup, targetPOS: PartOfSpeech)
    case wordFormBlank(templates: [String], subjectGroup: VerbSubjectGroup, correct: String, distractors: [String])
    case posMultiSelect(targetPOS: PartOfSpeech, correctWords: [String], distractorWords: [String])
}

struct GrammarItem {
    let key: String
    let expression: String
    let summaryAnswer: [String: String]
    let explanation: [String: String]
    let kind: GrammarItemKind
    let mode: GrammarMode
    let level: GameLevel
}

extension QuestionGenerator {

    var allGrammarItems: [GrammarItem] {
        Self.grammarStorage
    }

    func grammarItemByKey(_ key: String) -> GrammarItem? {
        Self.grammarStorage.first { $0.key == key }
    }

    func grammarPool(for level: GameLevel) -> [GrammarItem] {
        Self.grammarStorage.filter { $0.level == level }
    }

    func localizedPartOfSpeech(for pos: PartOfSpeech) -> String {
        let lang = currentPreferredLanguageCode()
        return pos.names[lang] ?? pos.names["en"] ?? pos.rawValue.capitalized
    }

    func localizedPartOfSpeechPlural(for pos: PartOfSpeech) -> String {
        let lang = currentPreferredLanguageCode()
        return pos.pluralNames[lang] ?? pos.pluralNames["en"] ?? pos.rawValue.capitalized
    }

    func localizedGrammarKind(for kind: GrammarItemKind) -> String {
        let lang = currentPreferredLanguageCode()
        return kind.names[lang] ?? kind.names["en"] ?? kind.rawValue.capitalized
    }

    func localizedGrammarSummary(for item: GrammarItem) -> String {
        let lang = currentPreferredLanguageCode()
        return item.summaryAnswer[lang] ?? item.summaryAnswer["en"] ?? ""
    }

    func localizedGrammarExplanation(for item: GrammarItem) -> String {
        let lang = currentPreferredLanguageCode()
        return item.explanation[lang] ?? item.explanation["en"] ?? ""
    }

    func localizedGrammarDetails(for item: GrammarItem) -> [String] {
        let ansFmt = NSLocalizedString("grammar_detail_answer", comment: "Answer: %@")
        let ruleFmt = NSLocalizedString("grammar_detail_rule", comment: "Rule: %@")
        return [
            String(format: ansFmt, localizedGrammarSummary(for: item)),
            String(format: ruleFmt, localizedGrammarExplanation(for: item))
        ]
    }

    func renderEnglishTemplate(_ template: String, subject: SubjectChoice) -> String {
        var result = template
            .replacingOccurrences(of: "{SUBJ}", with: subject.capitalized)
            .replacingOccurrences(of: "{subj}", with: subject.lowercased)
            .replacingOccurrences(of: "{BE}", with: subject.presentBe)
            .replacingOccurrences(of: "{PAST_BE}", with: subject.pastBe)
            .replacingOccurrences(of: "{HAVE}", with: subject.presentHave)

        while let start = result.range(of: "{V:"),
              let end = result.range(of: "}", range: start.upperBound..<result.endIndex) {
            let inner = String(result[start.upperBound..<end.lowerBound])
            let parts = inner.split(separator: "|", omittingEmptySubsequences: false)
            let replacement = (parts.count == 2) ? subject.agree(String(parts[0]), String(parts[1])) : inner
            result.replaceSubrange(start.lowerBound..<end.upperBound, with: replacement)
        }
        return result
    }

    private static func gLoc(_ en: String, _ pl: String, _ de: String, _ es: String, _ fr: String, _ he: String) -> [String: String] {
        ["en": en, "pl": pl, "de": de, "es": es, "fr": fr, "he": he]
    }

    private static func gAll(_ value: String) -> [String: String] {
        ["en": value, "pl": value, "de": value, "es": value, "fr": value, "he": value]
    }

    private static func gPrep(
        _ id: String, _ level: GameLevel, expr: String,
        _ templates: [String], subj: VerbSubjectGroup = .human,
        correct: String, distractors: [String],
        rule: [String: String]
    ) -> GrammarItem {
        GrammarItem(
            key: "gram_\(id)",
            expression: expr,
            summaryAnswer: gAll(correct),
            explanation: rule,
            kind: .preposition,
            mode: .prepositionBlank(templates: templates, subjectGroup: subj, correct: correct, distractors: distractors),
            level: level
        )
    }

    private static func gPOS(
        _ id: String, _ level: GameLevel, expr: String,
        _ templates: [String], subj: VerbSubjectGroup = .human,
        pos: PartOfSpeech,
        rule: [String: String]
    ) -> GrammarItem {
        GrammarItem(
            key: "gram_\(id)",
            expression: expr,
            summaryAnswer: pos.names,
            explanation: rule,
            kind: .partOfSpeech,
            mode: .identifyPOS(templates: templates, subjectGroup: subj, targetPOS: pos),
            level: level
        )
    }

    private static func gForm(
        _ id: String, _ level: GameLevel, expr: String,
        _ templates: [String], subj: VerbSubjectGroup = .human,
        correct: String, distractors: [String],
        rule: [String: String]
    ) -> GrammarItem {
        GrammarItem(
            key: "gram_\(id)",
            expression: expr,
            summaryAnswer: gAll(correct),
            explanation: rule,
            kind: .wordForm,
            mode: .wordFormBlank(templates: templates, subjectGroup: subj, correct: correct, distractors: distractors),
            level: level
        )
    }

    private static func gMulti(
        _ id: String, _ level: GameLevel, expr: String,
        pos: PartOfSpeech,
        correct: [String], distractors: [String],
        rule: [String: String]
    ) -> GrammarItem {
        GrammarItem(
            key: "gram_\(id)",
            expression: expr,
            summaryAnswer: gAll(correct.joined(separator: ", ")),
            explanation: rule,
            kind: .posMultiSelect,
            mode: .posMultiSelect(targetPOS: pos, correctWords: correct, distractorWords: distractors),
            level: level
        )
    }

    static let grammarStorage: [GrammarItem] = [
        // MARK: - Beginner (16: 8 prep, 4 POS, 2 form, 2 multi)
        gPrep("b01", .beginner, expr: "at 7:30",
            ["{SUBJ} {V:arrive|arrives} ___ 7:30 every morning.", "{SUBJ} {V:wake|wakes} up ___ 6:45 on weekdays."],
            correct: "at", distractors: ["in", "on", "to"],
            rule: gLoc("Use 'at' for exact clock times.", "„At” używamy przy dokładnych godzinach.", "„At“ steht bei genauen Uhrzeiten.", "Usa 'at' para horas exactas.", "Utilisez « at » pour une heure précise.", "משתמשים ב-„at“ לשעות מדויקות.")),
        gPrep("b02", .beginner, expr: "on Monday",
            ["{SUBJ} {V:play|plays} soccer ___ Monday.", "{SUBJ} {V:have|has} music class ___ Friday."],
            correct: "on", distractors: ["at", "in", "by"],
            rule: gLoc("Use 'on' for specific days of the week.", "„On” używamy przy dniach tygodnia.", "„On“ steht bei Wochentagen.", "Usa 'on' para los días de la semana.", "Utilisez « on » pour les jours de la semaine.", "משתמשים ב-„on“ לימי השבוע.")),
        gPrep("b03", .beginner, expr: "in July",
            ["{SUBJ} {V:travel|travels} to Spain ___ July.", "{SUBJ} {V:love|loves} swimming ___ summer."],
            correct: "in", distractors: ["at", "on", "to"],
            rule: gLoc("Use 'in' for months and seasons.", "„In” używamy przy miesiącach i porach roku.", "„In“ steht bei Monaten und Jahreszeiten.", "Usa 'in' para meses y estaciones.", "Utilisez « in » pour les mois et saisons.", "משתמשים ב-„in“ לחודשים ועונות.")),
        gPrep("b04", .beginner, expr: "in the kitchen",
            ["{SUBJ} {BE} cooking soup ___ the kitchen.", "{SUBJ} {V:study|studies} quietly ___ the bedroom."],
            correct: "in", distractors: ["on", "under", "between"],
            rule: gLoc("Use 'in' for enclosed rooms and spaces.", "„In” oznacza wnętrze pomieszczenia.", "„In“ steht für geschlossene Räume.", "Usa 'in' para espacios cerrados.", "Utilisez « in » pour un lieu fermé.", "משתמשים ב-„in“ לחללים סגורים.")),
        gPrep("b05", .beginner, expr: "on the desk",
            ["{SUBJ} {V:leave|leaves} the notebook ___ the desk.", "The red mug {BE} sitting ___ the table."],
            correct: "on", distractors: ["into", "between", "at"],
            rule: gLoc("Use 'on' for flat surfaces.", "„On” używamy na płaskich powierzchniach.", "„On“ steht für Oberflächen.", "Usa 'on' para superficies planas.", "Utilisez « on » pour une surface.", "משתמשים ב-„on“ למשטחים.")),
        gPrep("b06", .beginner, expr: "at school",
            ["{SUBJ} {BE} ___ school until three o'clock.", "Wait for me ___ the bus stop."],
            correct: "at", distractors: ["on", "into", "under"],
            rule: gLoc("Use 'at' for specific points like school or a bus stop.", "„At” oznacza konkretny punkt (szkoła, przystanek).", "„At“ steht bei festen Punkten wie Schule/Haltestelle.", "Usa 'at' para puntos concretos.", "Utilisez « at » pour un point précis.", "משתמשים ב-„at“ לנקודה מוגדרת.")),
        gPrep("b07", .beginner, expr: "under the bed",
            ["The cat {BE} hiding ___ the bed.", "{SUBJ} {V:find|finds} the lost shoe ___ the chair."],
            correct: "under", distractors: ["at", "into", "about"],
            rule: gLoc("'Under' means directly below something.", "„Under” oznacza bezpośrednio pod czymś.", "„Under“ bedeutet direkt unter etwas.", "'Under' significa debajo de.", "« Under » signifie sous.", "„Under“ פירושו מתחת ל.")),
        gPrep("b08", .beginner, expr: "next to",
            ["The café is right ___ the library.", "{SUBJ} {V:sit|sits} ___ the window on the bus."],
            correct: "next to", distractors: ["in", "between", "during"],
            rule: gLoc("'Next to' means directly beside.", "„Next to” oznacza tuż obok.", "„Next to“ bedeutet direkt neben.", "'Next to' significa junto a.", "« Next to » signifie à côté de.", "„Next to“ פירושו צמוד ל.")),

        gPOS("b09", .beginner, expr: "[dog] / [book] (Noun)",
            ["The playful [dog] {V:chase|chases} a tennis ball.", "{SUBJ} {V:borrow|borrows} an old [book] today."],
            pos: .noun,
            rule: gLoc("A noun names a person, place, thing, or animal.", "Rzeczownik nazywa osobę, miejsce, rzecz lub zwierzę.", "Ein Nomen benennt Personen, Orte oder Dinge.", "El sustantivo nombra personas, lugares o cosas.", "Le nom désigne une personne, un lieu ou un objet.", "שם עצם מציין אדם, מקום, חפץ או חיה.")),
        gPOS("b10", .beginner, expr: "[read] / [carry] (Verb)",
            ["{SUBJ} {V:love|loves} to [read] short stories.", "{SUBJ} {V:help|helps} Leo [carry] the boxes."],
            pos: .verb,
            rule: gLoc("A verb expresses an action or state of being.", "Czasownik wyraża czynność lub stan.", "Ein Verb beschreibt eine Tätigkeit oder einen Zustand.", "El verbo expresa una acción o estado.", "Le verbe exprime une action ou un état.", "פועל מתאר פעולה או מצב.")),
        gPOS("b11", .beginner, expr: "[bright] / [tall] (Adjective)",
            ["{SUBJ} {V:wear|wears} a [bright] yellow coat.", "The [tall] tree shades the whole yard."],
            pos: .adjective,
            rule: gLoc("An adjective describes a noun or pronoun.", "Przymiotnik opisuje rzeczownik lub zaimek.", "Ein Adjektiv beschreibt ein Nomen.", "El adjetivo describe un sustantivo.", "L'adjectif qualifie un nom.", "שם תואר מתאר שם עצם.")),
        gPOS("b12", .beginner, expr: "[She] / [They] (Pronoun)",
            ["[She] walked home in the light rain.", "[They] built a sandcastle on the beach."],
            pos: .pronoun,
            rule: gLoc("A pronoun takes the place of a noun.", "Zaimek zastępuje rzeczownik.", "Ein Pronomen ersetzt ein Nomen.", "El pronombre sustituye a un sustantivo.", "Le pronom remplace un nom.", "כינוי גוף מחליף שם עצם.")),

        gForm("b13", .beginner, expr: "happy / happily",
            ["The puppy wags its tail ___ at dinner.", "{SUBJ} {V:smile|smiles} ___ after winning."],
            correct: "happily", distractors: ["happy", "happiness", "happier"],
            rule: gLoc("Use an adverb (-ly) to describe how a verb is done.", "Przysłówek (-ly) opisuje sposób wykonania czynności.", "Ein Adverb beschreibt ein Verb.", "Usa el adverbio (-ly) para describir el verbo.", "L'adverbe décrit l'action du verbe.", "תואר הפועל (-ly) מתאר איך נעשית הפעולה.")),
        gForm("b14", .beginner, expr: "teacher / teach",
            ["Our new ___ explains every fraction clearly.", "Her aunt is a great ___ at our school."],
            correct: "teacher", distractors: ["teach", "teaching", "teaches"],
            rule: gLoc("After 'our new' or 'a great', a noun is required.", "Po przymiotniku potrzebny jest rzeczownik.", "Nach einem Adjektiv folgt ein Nomen.", "Tras un adjetivo se necesita un sustantivo.", "Après un adjectif, on utilise un nom.", "אחרי שם תואר דרוש שם עצם.")),

        gMulti("b15", .beginner, expr: "Nouns (beginner)", pos: .noun,
            correct: ["apple", "river", "chair", "pencil"], distractors: ["run", "blue"],
            rule: gLoc("Nouns name tangible objects or places.", "Rzeczowniki nazywają rzeczy i miejsca.", "Nomen benennen Dinge und Orte.", "Los sustantivos nombran objetos y lugares.", "Les noms désignent des objets et lieux.", "שמות עצם מציינים חפצים ומקומות.")),
        gMulti("b16", .beginner, expr: "Verbs (beginner)", pos: .verb,
            correct: ["jump", "write", "swim", "sing"], distractors: ["table", "green"],
            rule: gLoc("Verbs represent actions people can perform.", "Czasowniki oznaczają czynności.", "Verben drücken Handlungen aus.", "Los verbos expresan acciones.", "Les verbes expriment des actions.", "פעלים מתארים פעולות.")),

        // MARK: - Easy (16: 8 prep, 4 POS, 2 form, 2 multi)
        gPrep("e01", .easy, expr: "go to",
            ["{SUBJ} {V:walk|walks} ___ the park after lunch.", "{SUBJ} {V:fly|flies} ___ London next week."],
            correct: "to", distractors: ["at", "on", "with"],
            rule: gLoc("Use 'to' to indicate movement toward a destination.", "„To” wskazuje kierunek ruchu do celu.", "„To“ zeigt die Richtung zu einem Ziel.", "Usa 'to' para indicar destino.", "Utilisez « to » pour la destination.", "משתמשים ב-„to“ לציון יעד.")),
        gPrep("e02", .easy, expr: "by train",
            ["{SUBJ} {V:commute|commutes} ___ train every Tuesday.", "They crossed the country ___ bus."],
            correct: "by", distractors: ["on", "at", "with"],
            rule: gLoc("Use 'by' + transport noun (without article).", "„By” + środek transportu (bez rodzajnika).", "„By“ steht vor Verkehrsmitteln ohne Artikel.", "Usa 'by' + transporte sin artículo.", "Utilisez « by » + moyen de transport.", "משתמשים ב-„by“ לפני אמצעי תחבורה.")),
        gPrep("e03", .easy, expr: "on foot",
            ["{SUBJ} {V:prefer|prefers} going to school ___ foot.", "We explored the old town ___ foot."],
            correct: "on", distractors: ["by", "in", "at"],
            rule: gLoc("Fixed expression: 'on foot' (never 'by foot').", "Stały zwrot: „on foot” (pieszo).", "Feste Wendung: „on foot“ (zu Fuß).", "Expresión fija: 'on foot' (a pie).", "Expression figée : « on foot » (à pied).", "ביטוי קבוע: „on foot“ (ברגל).")),
        gPrep("e04", .easy, expr: "from Spain",
            ["This postcard {BE} ___ my cousin in Spain.", "{SUBJ} {V:borrow|borrows} a helmet ___ Leo."],
            correct: "from", distractors: ["at", "on", "into"],
            rule: gLoc("Use 'from' to show origin or sender.", "„From” wskazuje pochodzenie lub nadawcę.", "„From“ zeigt Herkunft oder Absender.", "Usa 'from' para indicar origen.", "Utilisez « from » pour l'origine.", "משתמשים ב-„from“ לציון מקור.")),
        gPrep("e05", .easy, expr: "with a pencil",
            ["{SUBJ} {V:draw|draws} the map ___ a sharp pencil.", "Please cut the ribbon ___ scissors."],
            correct: "with", distractors: ["by", "at", "of"],
            rule: gLoc("Use 'with' to specify the tool or instrument used.", "„With” oznacza użyte narzędzie.", "„With“ nennt das benutzte Werkzeug.", "Usa 'with' para el instrumento usado.", "Utilisez « with » pour l'outil.", "משתמשים ב-„with“ לכלי עבודה.")),
        gPrep("e06", .easy, expr: "between two trees",
            ["{SUBJ} {V:hang|hangs} the hammock ___ two tall pines.", "The ball rolled ___ the two chairs."],
            correct: "between", distractors: ["among", "under", "on"],
            rule: gLoc("Use 'between' for two distinct items or people.", "„Between” używamy między dwiema rzeczami.", "„Between“ steht zwischen zwei Dingen.", "Usa 'between' entre dos elementos.", "Utilisez « between » entre deux éléments.", "משתמשים ב-„between“ בין שני דברים.")),
        gPrep("e07", .easy, expr: "through the tunnel",
            ["The express train roared ___ the dark tunnel.", "{SUBJ} {V:walk|walks} ___ the pine forest."],
            correct: "through", distractors: ["on", "at", "between"],
            rule: gLoc("'Through' shows moving inside and out the other side.", "„Through” oznacza ruch na wskroś.", "„Through“ bedeutet hindurch.", "'Through' indica atravesar de lado a lado.", "« Through » indique traverser.", "„Through“ פירושו דרך (מצד לצד).")),
        gPrep("e08", .easy, expr: "behind the garage",
            ["The bicycle is parked ___ the wooden garage.", "{SUBJ} {V:stand|stands} right ___ Maya in line."],
            correct: "behind", distractors: ["on", "between", "during"],
            rule: gLoc("'Behind' means at the back of something.", "„Behind” oznacza za czymś.", "„Behind“ bedeutet hinter etwas.", "'Behind' significa detrás de.", "« Behind » signifie derrière.", "„Behind“ פירושו מאחורי.")),

        gPOS("e09", .easy, expr: "[quickly] (Adverb)",
            ["{SUBJ} [quickly] solved the final riddle.", "The rabbit hopped [quickly] across the path."],
            pos: .adverb,
            rule: gLoc("An adverb modifies a verb, adjective, or another adverb.", "Przysłówek opisuje czasownik lub przymiotnik.", "Ein Adverb bestimmt ein Verb näher.", "El adverbio modifica a un verbo.", "L'adverbe modifie un verbe.", "תואר הפועל מתאר פועל או שם תואר.")),
        gPOS("e10", .easy, expr: "[under] (Preposition)",
            ["The tiny frog sat [under] a broad leaf.", "Her keys slipped [under] the sofa cushion."],
            pos: .preposition,
            rule: gLoc("A preposition links a noun/pronoun to position or time.", "Przyimek określa relację miejsca lub czasu.", "Eine Präposition zeigt Ort oder Zeit.", "La preposición enlaza lugar o tiempo.", "La préposition indique lieu ou temps.", "מילת יחס מקשרת מיקום או זמן.")),
        gPOS("e11", .easy, expr: "[because] (Conjunction)",
            ["{SUBJ} {V:carry|carries} an umbrella [because] it might rain.", "We stayed indoors [because] the wind was fierce."],
            pos: .conjunction,
            rule: gLoc("A conjunction connects words, phrases, or clauses.", "Spójnik łączy wyrazy lub zdania składowe.", "Eine Konjunktion verbindet Satzteile.", "La conjunción une cláusulas u oraciones.", "La conjonction relie des propositions.", "מילת חיבור מחברת משפטים או חלקים.")),
        gPOS("e12", .easy, expr: "[Wow] (Interjection)",
            ["[Wow]! That sunset looks incredible tonight.", "[Oops]! I dropped the spoon on the floor."],
            pos: .interjection,
            rule: gLoc("An interjection expresses sudden emotion or reaction.", "Wykrzyknik wyraża nagłą emocję lub reakcję.", "Eine Interjektion drückt Gefühle aus.", "La interjección expresa emoción repentina.", "L'interjection exprime une émotion vive.", "מילת קריאה מבטאת רגש פתאומי.")),

        gForm("e13", .easy, expr: "quiet / quietly",
            ["{SUBJ} {V:speak|speaks} ___ inside the reading room.", "They tiptoed ___ past the sleeping baby."],
            correct: "quietly", distractors: ["quiet", "quietness", "quieter"],
            rule: gLoc("Adverbs like 'quietly' describe how an action happens.", "Przysłówek opisuje sposób wykonywania czynności.", "Adverbien beschreiben die Art einer Handlung.", "Los adverbios describen cómo ocurre una acción.", "Les adverbes décrivent comment se fait l'action.", "תואר הפועל מתאר כיצד הפעולה מתבצעת.")),
        gForm("e14", .easy, expr: "careful / carefully",
            ["Please be ___ when carrying that glass bowl.", "{SUBJ} {BE} always ___ near icy stairs."],
            correct: "careful", distractors: ["carefully", "care", "caringly"],
            rule: gLoc("Linking verbs like 'be' take an adjective, not an adverb.", "Po czasowniku „be” używamy przymiotnika.", "Nach „be“ steht ein Adjektiv.", "Tras el verbo 'be' va un adjetivo.", "Après « be », on emploie un adjectif.", "אחרי הפועל „be“ משתמשים בשם תואר.")),

        gMulti("e15", .easy, expr: "Adjectives (easy)", pos: .adjective,
            correct: ["tall", "shiny", "cold", "gentle"], distractors: ["quickly", "table"],
            rule: gLoc("Adjectives describe qualities of nouns.", "Przymiotniki określają cechy rzeczowników.", "Adjektive beschreiben Eigenschaften.", "Los adjetivos describen cualidades.", "Les adjectifs décrivent des qualités.", "שמות תואר מתארים תכונות.")),
        gMulti("e16", .easy, expr: "Prepositions (easy)", pos: .preposition,
            correct: ["under", "beside", "across", "through"], distractors: ["happy", "write"],
            rule: gLoc("Prepositions relate nouns in space or time.", "Przyimki określają położenie i kierunek.", "Präpositionen zeigen räumliche Beziehungen.", "Las preposiciones indican posición o ruta.", "Les prépositions marquent la position.", "מילות יחס מציינות מיקום וכיוון.")),

        // MARK: - Medium (16: 8 prep, 4 POS, 2 form, 2 multi)
        gPrep("m01", .medium, expr: "for two hours",
            ["{SUBJ} {V:practice|practices} piano ___ two hours.", "We waited at the station ___ forty minutes."],
            correct: "for", distractors: ["since", "at", "during"],
            rule: gLoc("Use 'for' with a length/duration of time.", "„For” używamy z długością trwania czasu.", "„For“ steht bei Zeitspannen (Dauer).", "Usa 'for' para una duración.", "Utilisez « for » pour une durée.", "משתמשים ב-„for“ למשך זמן.")),
        gPrep("m02", .medium, expr: "since 2020",
            ["{SUBJ} {HAVE} lived here ___ 2020.", "The museum has been open ___ nine o'clock."],
            correct: "since", distractors: ["for", "during", "until"],
            rule: gLoc("Use 'since' with a specific starting point in time.", "„Since” wskazuje punkt początkowy w czasie.", "„Since“ nennt einen Anfangszeitpunkt.", "Usa 'since' para un punto de inicio.", "Utilisez « since » pour un point de départ.", "משתמשים ב-„since“ לנקודת התחלה בזמן.")),
        gPrep("m03", .medium, expr: "during the flight",
            ["{SUBJ} {V:read|reads} two chapters ___ the flight.", "Nobody spoke ___ the quiet exam."],
            correct: "during", distractors: ["while", "for", "since"],
            rule: gLoc("Use 'during' + noun (not 'while', which precedes a clause).", "„During” łączymy z rzeczownikiem.", "„During“ steht vor einem Nomen.", "Usa 'during' + sustantivo.", "Utilisez « during » + nom.", "משתמשים ב-„during“ לפני שם עצם.")),
        gPrep("m04", .medium, expr: "good at",
            ["{SUBJ} {BE} remarkably good ___ solving puzzles.", "Her brother is very good ___ chess."],
            correct: "at", distractors: ["in", "on", "of"],
            rule: gLoc("Collocation: 'good at' / 'bad at' + skill.", "Stałe połączenie: „good at” + umiejętność.", "Feste Verbindung: „good at“.", "Colocación: 'good at' + habilidad.", "Collocation : « good at ».", "צירוף קבוע: „good at“.")),
        gPrep("m05", .medium, expr: "interested in",
            ["{SUBJ} {BE} deeply interested ___ astronomy.", "Are they interested ___ joining the choir?"],
            correct: "in", distractors: ["at", "on", "for"],
            rule: gLoc("Collocation: 'interested in' + topic or -ing verb.", "Stałe połączenie: „interested in”.", "Feste Verbindung: „interested in“.", "Colocación: 'interested in'.", "Collocation : « interested in ».", "צירוף קבוע: „interested in“.")),
        gPrep("m06", .medium, expr: "afraid of",
            ["{SUBJ} {BE} not afraid ___ speaking on stage.", "Many puppies are afraid ___ loud thunder."],
            correct: "of", distractors: ["from", "at", "with"],
            rule: gLoc("Collocation: 'afraid of' / 'scared of'.", "Stałe połączenie: „afraid of” (bać się czegoś).", "Feste Verbindung: „afraid of“.", "Colocación: 'afraid of'.", "Collocation : « afraid of ».", "צירוף קבוע: „afraid of“.")),
        gPrep("m07", .medium, expr: "wait for",
            ["{SUBJ} {V:wait|waits} ___ the ferry by the pier.", "Don't forget to wait ___ your brother."],
            correct: "for", distractors: ["to", "at", "on"],
            rule: gLoc("Collocation: 'wait for' someone or something.", "Stałe połączenie: „wait for” (czekać na).", "Feste Verbindung: „wait for“.", "Colocación: 'wait for' (esperar a).", "Collocation : « wait for ».", "צירוף קבוע: „wait for“.")),
        gPrep("m08", .medium, expr: "listen to",
            ["{SUBJ} {V:listen|listens} ___ classical music while reading.", "Please listen ___ the safety instructions."],
            correct: "to", distractors: ["at", "for", "on"],
            rule: gLoc("'Listen' always takes 'to' before an object.", "Po czasowniku „listen” stawiamy „to”.", "„Listen“ verlangt die Präposition „to“.", "'Listen' siempre lleva 'to'.", "« Listen » est suivi de « to ».", "אחרי „listen“ באה תמיד „to“.")),

        gPOS("m09", .medium, expr: "[book] (Verb)",
            ["{SUBJ} will [book] the train tickets tonight.", "Remember to [book] a table before Friday."],
            pos: .verb,
            rule: gLoc("Here 'book' means 'reserve', so it functions as a verb.", "Tu „book” oznacza „rezerwować” (czasownik).", "Hier bedeutet „book“ buchen/reservieren (Verb).", "Aquí 'book' significa reservar (verbo).", "Ici « book » signifie réserver (verbe).", "כאן „book“ פירושו להזמין, ולכן זהו פועל.")),
        gPOS("m10", .medium, expr: "[fast] (Adverb)",
            ["{SUBJ} ran remarkably [fast] in the final lap.", "Time passes so [fast] during summer break."],
            pos: .adverb,
            rule: gLoc("Here 'fast' modifies the verb 'ran' — it is an adverb.", "Tu „fast” opisuje czasownik (przysłówek).", "Hier beschreibt „fast“ das Verb (Adverb).", "Aquí 'fast' modifica el verbo (adverbio).", "Ici « fast » modifie le verbe (adverbe).", "כאן „fast“ מתאר פועל ולכן הוא תואר הפועל.")),
        gPOS("m11", .medium, expr: "[water] (Verb)",
            ["{SUBJ} {V:[water]|[waters]} the balcony plants every dusk.", "Don't forget to [water] the garden."],
            pos: .verb,
            rule: gLoc("Here 'water' means 'pour water on' (action = verb).", "Tu „water” oznacza „podlewać” (czasownik).", "Hier bedeutet „water“ gießen (Verb).", "Aquí 'water' significa regar (verbo).", "Ici « water » signifie arroser (verbe).", "כאן „water“ פירושו להשקות (פועל).")),
        gPOS("m12", .medium, expr: "[light] (Adjective)",
            ["{SUBJ} {V:pack|packs} a [light] jacket for the hike.", "This aluminum frame feels surprisingly [light]."],
            pos: .adjective,
            rule: gLoc("Here 'light' describes the noun's weight (adjective).", "Tu „light” oznacza „lekki” (przymiotnik).", "Hier bedeutet „light“ leicht (Adjektiv).", "Aquí 'light' significa ligero (adjetivo).", "Ici « light » signifie léger (adjectif).", "כאן „light“ מתאר משקל (שם תואר).")),

        gForm("m13", .medium, expr: "decide / decision",
            ["Their sudden ___ surprised the whole committee.", "{SUBJ} {V:make|makes} a smart ___ before dusk."],
            correct: "decision", distractors: ["decide", "decisive", "decisively"],
            rule: gLoc("A determiner + adjective requires a noun ('decision').", "Po „a smart” potrzebny jest rzeczownik.", "Nach „a smart“ steht ein Nomen.", "Tras un adjetivo se necesita un sustantivo.", "Après « a smart », il faut un nom.", "אחרי שם תואר נדרש שם עצם.")),
        gForm("m14", .medium, expr: "easy / easily",
            ["{SUBJ} {V:solve|solves} the puzzle ___ in two minutes.", "The tall runner cleared the hurdle ___."],
            correct: "easily", distractors: ["easy", "ease", "easier"],
            rule: gLoc("Use the adverb 'easily' to modify 'solve' / 'clear'.", "Przysłówek „easily” określa czasownik.", "Das Adverb „easily“ bestimmt das Verb.", "El adverbio 'easily' modifica el verbo.", "L'adverbe « easily » modifie le verbe.", "תואר הפועל „easily“ מתאר את הפועל.")),

        gMulti("m15", .medium, expr: "Adverbs (medium)", pos: .adverb,
            correct: ["seldom", "always", "softly", "soon"], distractors: ["bright", "desk"],
            rule: gLoc("Frequency, time, and manner words are adverbs.", "Słowa określające częstość i czas to przysłówki.", "Häufigkeits- und Zeitwörter sind Adverbien.", "Palabras de frecuencia y tiempo son adverbios.", "Les mots de fréquence et manière sont des adverbes.", "מילות תדירות וזמן הן תוארי פועל.")),
        gMulti("m16", .medium, expr: "Conjunctions (medium)", pos: .conjunction,
            correct: ["although", "because", "unless", "while"], distractors: ["below", "heavy"],
            rule: gLoc("Subordinating conjunctions join dependent clauses.", "Spójniki łączą zdania podrzędne.", "Konjunktionen verbinden Nebensätze.", "Las conjunciones unen cláusulas.", "Les conjonctions relient des propositions.", "מילות חיבור מקשרות פסוקיות.")),

        // MARK: - Hard (16: 8 prep, 4 POS, 2 form, 2 multi)
        gPrep("h01", .hard, expr: "depend on",
            ["Our weekend hike will depend ___ the forecast.", "Good results depend ___ steady practice."],
            correct: "on", distractors: ["of", "from", "at"],
            rule: gLoc("Collocation: 'depend on' / 'rely on'.", "Stałe połączenie: „depend on” (zależeć od).", "Feste Verbindung: „depend on“.", "Colocación: 'depend on' (depender de).", "Collocation : « depend on ».", "צירוף קבוע: „depend on“.")),
        gPrep("h02", .hard, expr: "insist on",
            ["{SUBJ} {V:insist|insists} ___ paying for dinner tonight.", "The coach insisted ___ an early warm-up."],
            correct: "on", distractors: ["in", "at", "to"],
            rule: gLoc("Collocation: 'insist on' + noun or -ing verb.", "Stałe połączenie: „insist on” (nalegać na).", "Feste Verbindung: „insist on“.", "Colocación: 'insist on'.", "Collocation : « insist on ».", "צירוף קבוע: „insist on“.")),
        gPrep("h03", .hard, expr: "apologize for",
            ["{SUBJ} {V:apologize|apologizes} ___ the unexpected delay.", "He apologized ___ forgetting the meeting."],
            correct: "for", distractors: ["about", "of", "to"],
            rule: gLoc("'Apologize to' a person, 'apologize for' a mistake.", "„Apologize for” = przepraszać za coś.", "„Apologize for“ = sich entschuldigen für.", "'Apologize for' = disculparse por.", "« Apologize for » = s'excuser pour.", "„Apologize for“ = להתנצל על.")),
        gPrep("h04", .hard, expr: "suffer from",
            ["{SUBJ} {V:suffer|suffers} ___ seasonal pollen allergies.", "Many travelers suffer ___ mild jet lag."],
            correct: "from", distractors: ["of", "by", "with"],
            rule: gLoc("Collocation: 'suffer from' an illness or issue.", "Stałe połączenie: „suffer from” (cierpieć na).", "Feste Verbindung: „suffer from“.", "Colocación: 'suffer from' (sufrir de).", "Collocation : « suffer from ».", "צירוף קבוע: „suffer from“.")),
        gPrep("h05", .hard, expr: "among the trees",
            ["A small cabin stood hidden ___ the tall pines.", "The teacher divided the cards ___ thirty students."],
            correct: "among", distractors: ["between", "into", "onto"],
            rule: gLoc("Use 'among' for three or more items/people as a group.", "„Among” używamy wśród trzech lub więcej elementów.", "„Among“ steht bei drei oder mehr Dingen.", "Usa 'among' entre tres o más.", "Utilisez « among » parmi plusieurs.", "משתמשים ב-„among“ בין שלושה או יותר.")),
        gPrep("h06", .hard, expr: "across the river",
            ["{SUBJ} {V:row|rows} steadily ___ the wide river.", "A stone bridge stretches ___ the narrow gorge."],
            correct: "across", distractors: ["among", "during", "of"],
            rule: gLoc("'Across' means from one side to the opposite side.", "„Across” oznacza na drugą stronę.", "„Across“ bedeutet über ... hinweg.", "'Across' indica de un lado al otro.", "« Across » signifie à travers / d'un bord à l'autre.", "„Across“ פירושו מעבר ל.")),
        gPrep("h07", .hard, expr: "despite the storm",
            ["The ferry sailed on time ___ the heavy storm.", "{SUBJ} finished the marathon ___ a sore knee."],
            correct: "despite", distractors: ["although", "unless", "because"],
            rule: gLoc("'Despite' is a preposition taking a noun (never 'despite of').", "„Despite” to przyimek przed rzeczownikiem (bez „of”).", "„Despite“ steht vor Nomen (ohne „of“).", "'Despite' va seguido de sustantivo (sin 'of').", "« Despite » précède un nom (sans « of »).", "„Despite“ באה לפני שם עצם (ללא „of“).")),
        gPrep("h08", .hard, expr: "responsible for",
            ["{SUBJ} {BE} responsible ___ locking the lab doors.", "Who is responsible ___ organizing the concert?"],
            correct: "for", distractors: ["of", "to", "with"],
            rule: gLoc("Collocation: 'responsible for' a duty or task.", "Stałe połączenie: „responsible for”.", "Feste Verbindung: „responsible for“.", "Colocación: 'responsible for'.", "Collocation : « responsible for ».", "צירוף קבוע: „responsible for“.")),

        gPOS("h09", .hard, expr: "[after] (Preposition)",
            ["{SUBJ} {V:meet|meets} friends [after] the concert.", "Let's grab coffee [after] work today."],
            pos: .preposition,
            rule: gLoc("Followed by a noun phrase ('the concert'), 'after' is a preposition.", "Przed samym rzeczownikiem „after” to przyimek.", "Vor einem Nomen ist „after“ eine Präposition.", "Seguido de sustantivo, 'after' es preposición.", "Suivi d'un nom, « after » est préposition.", "לפני שם עצם „after“ היא מילת יחס.")),
        gPOS("h10", .hard, expr: "[after] (Conjunction)",
            ["{SUBJ} walked home [after] the concert ended.", "Call us [after] the train arrives."],
            pos: .conjunction,
            rule: gLoc("Followed by a full clause (subject + verb), 'after' is a conjunction.", "Przed całym zdaniem „after” to spójnik.", "Vor einem Nebensatz ist „after“ eine Konjunktion.", "Antes de una cláusula, 'after' es conjunción.", "Devant une proposition, « after » est conjonction.", "לפני פסוקית (נושא+פועל) „after“ היא מילת חיבור.")),
        gPOS("h11", .hard, expr: "[dry] (Verb)",
            ["Please [dry] the wet plates with this towel.", "Warm breezes quickly [dry] the damp grass."],
            pos: .verb,
            rule: gLoc("Here 'dry' denotes the action of removing moisture (verb).", "Tu „dry” oznacza „osuszać” (czasownik).", "Hier bedeutet „dry“ trocknen (Verb).", "Aquí 'dry' significa secar (verbo).", "Ici « dry » signifie sécher (verbe).", "כאן „dry“ פירושו לייבש (פועל).")),
        gPOS("h12", .hard, expr: "[well] (Adverb)",
            ["{SUBJ} played remarkably [well] in the finals.", "The antique clock still runs [well]."],
            pos: .adverb,
            rule: gLoc("Here 'well' modifies 'played' / 'runs' (adverb, not 'good').", "Tu „well” opisuje czasownik (przysłówek).", "Hier bestimmt „well“ das Verb (Adverb).", "Aquí 'well' modifica el verbo (adverbio).", "Ici « well » modifie le verbe (adverbe).", "כאן „well“ מתאר פועל (תואר הפועל).")),

        gForm("h13", .hard, expr: "confident / confidently",
            ["The team felt ___ before the championship match.", "{SUBJ} {BE} ___ that the plan will work."],
            correct: "confident", distractors: ["confidently", "confidence", "confide"],
            rule: gLoc("Sensory/linking verb 'felt' or 'be' requires an adjective.", "Po „felt” lub „be” stawiamy przymiotnik.", "Nach „felt“ oder „be“ folgt ein Adjektiv.", "Tras 'felt' o 'be' va un adjetivo.", "Après « felt » ou « be », un adjectif s'impose.", "אחרי „felt“ או „be“ נדרש שם תואר.")),
        gForm("h14", .hard, expr: "effective / effectively",
            ["{SUBJ} {V:manage|manages} tight deadlines very ___.", "She explained the proof clearly and ___."],
            correct: "effectively", distractors: ["effective", "effectiveness", "effect"],
            rule: gLoc("Modify action verbs ('manage', 'explain') with an adverb.", "Czasownik określamy przysłówkiem.", "Handlungsverben verlangen ein Adverb.", "Los verbos de acción llevan adverbio.", "On modifie un verbe d'action par un adverbe.", "פועל פעולה מתואר על ידי תואר הפועל.")),

        gMulti("h15", .hard, expr: "Pronouns (hard)", pos: .pronoun,
            correct: ["ourselves", "whoever", "someone", "neither"], distractors: ["careful", "quickly"],
            rule: gLoc("Reflexive, indefinite, and relative words are pronouns.", "Zaimki zwrotne, nieokreślone i względne.", "Reflexiv- und Indefinitpronomen.", "Pronombres reflexivos e indefinidos.", "Pronoms réfléchis et indéfinis.", "כינויי גוף, חפץ וסתמיות.")),
        gMulti("h16", .hard, expr: "Adverbs (hard)", pos: .adverb,
            correct: ["nevertheless", "barely", "abroad", "twice"], distractors: ["ancient", "bridge"],
            rule: gLoc("Conjunctive adverbs, degree, place, and frequency words.", "Przysłówki stopnia, miejsca i częstości.", "Konjunktional-, Grad- und Ortsadverbien.", "Adverbios de grado, lugar y transición.", "Adverbes de degré, lieu et transition.", "תוארי פועל של מידה, מקום ומעבר.")),

        // MARK: - Ultimate (16: 8 prep, 4 POS, 2 form, 2 multi)
        gPrep("u01", .ultimate, expr: "abstain from",
            ["Three members chose to abstain ___ the final vote.", "{SUBJ} {V:abstain|abstains} ___ caffeine after noon."],
            correct: "from", distractors: ["of", "against", "with"],
            rule: gLoc("Collocation: 'abstain from' (refrain from).", "Stałe połączenie: „abstain from” (powstrzymać się od).", "Feste Verbindung: „abstain from“.", "Colocación: 'abstain from'.", "Collocation : « abstain from ».", "צירוף קבוע: „abstain from“.")),
        gPrep("u02", .ultimate, expr: "comply with",
            ["Every lab must comply ___ strict safety standards.", "{SUBJ} {V:comply|complies} ___ the new policy."],
            correct: "with", distractors: ["to", "for", "by"],
            rule: gLoc("Collocation: 'comply with' rules or regulations.", "Stałe połączenie: „comply with” (przestrzegać).", "Feste Verbindung: „comply with“.", "Colocación: 'comply with'.", "Collocation : « comply with ».", "צירוף קבוע: „comply with“.")),
        gPrep("u03", .ultimate, expr: "attribute to",
            ["Experts attribute the rebound ___ lower interest rates.", "{SUBJ} {V:attribute|attributes} success ___ daily habits."],
            correct: "to", distractors: ["for", "with", "at"],
            rule: gLoc("Collocation: 'attribute X to Y'.", "Stałe połączenie: „attribute something to”.", "Feste Verbindung: „attribute to“.", "Colocación: 'attribute to'.", "Collocation : « attribute to ».", "צירוף קבוע: „attribute to“.")),
        gPrep("u04", .ultimate, expr: "prone to",
            ["Hurried drafts are often prone ___ careless typos.", "This coastal valley is prone ___ thick fog."],
            correct: "to", distractors: ["for", "of", "at"],
            rule: gLoc("Collocation: 'prone to' (likely to experience).", "Stałe połączenie: „prone to” (podatny na).", "Feste Verbindung: „prone to“.", "Colocación: 'prone to'.", "Collocation : « prone to ».", "צירוף קבוע: „prone to“.")),
        gPrep("u05", .ultimate, expr: "averse to",
            ["{SUBJ} {BE} generally averse ___ taking reckless risks.", "Traditional firms are often averse ___ sudden change."],
            correct: "to", distractors: ["from", "with", "against"],
            rule: gLoc("Collocation: 'averse to' (strongly opposed to).", "Stałe połączenie: „averse to” (niechętny czemuś).", "Feste Verbindung: „averse to“.", "Colocación: 'averse to'.", "Collocation : « averse to ».", "צירוף קבוע: „averse to“.")),
        gPrep("u06", .ultimate, expr: "proficient in",
            ["{SUBJ} {BE} highly proficient ___ both Swift and Python.", "Few interns are proficient ___ archival research."],
            correct: "in", distractors: ["at", "with", "on"],
            rule: gLoc("Collocation: 'proficient in' a skill, craft, or language.", "Stałe połączenie: „proficient in” (biegły w).", "Feste Verbindung: „proficient in“.", "Colocación: 'proficient in'.", "Collocation : « proficient in ».", "צירוף קבוע: „proficient in“.")),
        gPrep("u07", .ultimate, expr: "exempt from",
            ["Nonprofits are often exempt ___ certain local taxes.", "Seniors with honors are exempt ___ the final quiz."],
            correct: "from", distractors: ["of", "to", "with"],
            rule: gLoc("Collocation: 'exempt from' a rule or fee.", "Stałe połączenie: „exempt from” (zwolniony z).", "Feste Verbindung: „exempt from“.", "Colocación: 'exempt from'.", "Collocation : « exempt from ».", "צירוף קבוע: „exempt from“.")),
        gPrep("u08", .ultimate, expr: "consist of",
            ["The exam will consist ___ forty multiple-choice items.", "Water molecules consist ___ hydrogen and oxygen."],
            correct: "of", distractors: ["from", "with", "by"],
            rule: gLoc("'Consist of' = be made of; 'consist in' = lie in.", "„Consist of” = składać się z.", "„Consist of“ = bestehen aus.", "'Consist of' = consistir en / estar formado por.", "« Consist of » = se composer de.", "„Consist of“ = מורכב מ.")),

        gPOS("u09", .ultimate, expr: "[Running] (Noun/Gerund)",
            ["[Running] builds strong endurance over time.", "[Swimming] remains her favorite morning exercise."],
            pos: .noun,
            rule: gLoc("A gerund (-ing form acting as subject) functions as a noun.", "Rzeczownik odczasownikowy (-ing jako podmiot).", "Ein Gerundium als Subjekt wirkt wie ein Nomen.", "El gerundio como sujeto actúa como sustantivo.", "Le gérondif sujet fonctionne comme un nom.", "שם פעולה (-ing) בתפקיד נושא מתפקד כשם עצם.")),
        gPOS("u10", .ultimate, expr: "[running] (Adjective)",
            ["The [running] stream cooled the mossy valley.", "We heard the [laughing] crowd outside."],
            pos: .adjective,
            rule: gLoc("A participle modifying a noun acts as an adjective.", "Imiesłów opisujący rzeczownik działa jak przymiotnik.", "Ein Partizip vor einem Nomen ist adjektivisch.", "El participio que modifica un sustantivo es adjetivo.", "Le participe qualifiant un nom est adjectif.", "בינוני המתאר שם עצם מתפקד כשם תואר.")),
        gPOS("u11", .ultimate, expr: "[until] (Conjunction)",
            ["{SUBJ} waited quietly [until] the storm passed.", "Keep stirring [until] the mixture thickens."],
            pos: .conjunction,
            rule: gLoc("Before a clause (subject + verb), 'until' is a conjunction.", "Przed zdaniem podrzędnym „until” to spójnik.", "Vor einem Nebensatz ist „until“ eine Konjunktion.", "Antes de una cláusula, 'until' es conjunción.", "Devant une proposition, « until » est conjonction.", "לפני פסוקית „until“ היא מילת חיבור.")),
        gPOS("u12", .ultimate, expr: "[still] (Verb)",
            ["The speaker tried to [still] the restless crowd.", "Gentle music can [still] anxious thoughts."],
            pos: .verb,
            rule: gLoc("After 'to' or 'can', 'still' means 'calm/quiet' (verb).", "Tu „still” oznacza „uciszyć” (czasownik).", "Hier bedeutet „still“ beruhigen (Verb).", "Aquí 'still' significa calmar (verbo).", "Ici « still » signifie calmer (verbe).", "כאן „still“ פירושו להרגיע או להשקיט (פועל).")),

        gForm("u13", .ultimate, expr: "persist / persistence",
            ["Her quiet ___ finally overcame every setback.", "Scientific breakthroughs require years of ___."],
            correct: "persistence", distractors: ["persist", "persistent", "persistently"],
            rule: gLoc("After a possessive or 'years of', use the noun form.", "Po zaimku dzierżawczym lub „of” wymagany jest rzeczownik.", "Nach Possessivpronomen oder „of“ steht ein Nomen.", "Tras 'of' o posesivo se requiere sustantivo.", "Après « of » ou un possessif, il faut un nom.", "אחרי „of“ או שייכות נדרש שם עצם.")),
        gForm("u14", .ultimate, expr: "persuade / persuasively",
            ["{SUBJ} {V:argue|argues} ___ during the policy debate.", "The attorney spoke ___ to the jury."],
            correct: "persuasively", distractors: ["persuasive", "persuade", "persuasion"],
            rule: gLoc("Modify 'argue' or 'spoke' with the adverb form.", "Czasownik określamy przysłówkiem.", "Das Verb verlangt ein Adverb.", "Modifica el verbo con un adverbio.", "Modifiez le verbe avec l'adverbe.", "תארו את הפועל בעזרת תואר הפועל.")),

        gMulti("u15", .ultimate, expr: "Conjunctions (ultimate)", pos: .conjunction,
            correct: ["whereas", "provided", "lest", "whenever"], distractors: ["despite", "towards"],
            rule: gLoc("All four introduce dependent clauses rather than nouns.", "Wszystkie cztery wprowadzają zdania podrzędne.", "Alle vier leiten Nebensätze ein.", "Las cuatro introducen cláusulas subordinadas.", "Toutes quatre introduisent des subordonnées.", "ארבעתן פותחות פסוקיות תלויות.")),
        gMulti("u16", .ultimate, expr: "Prepositions (ultimate)", pos: .preposition,
            correct: ["beneath", "throughout", "notwithstanding", "amidst"], distractors: ["although", "seldom"],
            rule: gLoc("Formal prepositions linking noun phrases.", "Formalne przyimki łączące frazy rzeczownikowe.", "Gehobene Präpositionen vor Nomen.", "Preposiciones formales antes de sustantivo.", "Prépositions soutenues devant un nom.", "מילות יחס רשמיות לפני שם עצם.")),

        // MARK: - Godlike (16: 8 prep, 4 POS, 2 form, 2 multi)
        gPrep("g01", .godlike, expr: "tantamount to",
            ["Remaining silent here is tantamount ___ giving consent.", "Canceling the trial was tantamount ___ admitting defeat."],
            correct: "to", distractors: ["with", "as", "for"],
            rule: gLoc("Fixed phrase: 'tantamount to' (equivalent to).", "Stały zwrot: „tantamount to” (równoznaczny z).", "Feste Wendung: „tantamount to“.", "Frase fija: 'tantamount to'.", "Locution figée : « tantamount to ».", "ביטוי קבוע: „tantamount to“.")),
        gPrep("g02", .godlike, expr: "reminiscent of",
            ["The melody is deeply reminiscent ___ 1970s folk.", "This courtyard is reminiscent ___ southern Spain."],
            correct: "of", distractors: ["to", "from", "with"],
            rule: gLoc("Collocation: 'reminiscent of' (reminding one of).", "Stałe połączenie: „reminiscent of” (przypominający).", "Feste Verbindung: „reminiscent of“.", "Colocación: 'reminiscent of'.", "Collocation : « reminiscent of ».", "צירוף קבוע: „reminiscent of“.")),
        gPrep("g03", .godlike, expr: "conducive to",
            ["A quiet room is conducive ___ deep concentration.", "Constant interruptions are rarely conducive ___ creativity."],
            correct: "to", distractors: ["for", "with", "of"],
            rule: gLoc("Collocation: 'conducive to' (helpful in causing).", "Stałe połączenie: „conducive to” (sprzyjający).", "Feste Verbindung: „conducive to“.", "Colocación: 'conducive to'.", "Collocation : « conducive to ».", "צירוף קבוע: „conducive to“.")),
        gPrep("g04", .godlike, expr: "impervious to",
            ["This titanium casing is impervious ___ salt corrosion.", "She remained impervious ___ petty criticism."],
            correct: "to", distractors: ["of", "from", "against"],
            rule: gLoc("Collocation: 'impervious to' (unaffected by).", "Stałe połączenie: „impervious to” (niewrażliwy na).", "Feste Verbindung: „impervious to“.", "Colocación: 'impervious to'.", "Collocation : « impervious to ».", "צירוף קבוע: „impervious to“.")),
        gPrep("g05", .godlike, expr: "devoid of",
            ["The barren crater appeared completely devoid ___ life.", "His dry memo was devoid ___ warmth or humor."],
            correct: "of", distractors: ["from", "with", "to"],
            rule: gLoc("Collocation: 'devoid of' (entirely lacking).", "Stałe połączenie: „devoid of” (pozbawiony).", "Feste Verbindung: „devoid of“.", "Colocación: 'devoid of'.", "Collocation : « devoid of ».", "צירוף קבוע: „devoid of“.")),
        gPrep("g06", .godlike, expr: "commensurate with",
            ["Salaries should be commensurate ___ actual experience.", "The reward was commensurate ___ her huge effort."],
            correct: "with", distractors: ["to", "for", "of"],
            rule: gLoc("Collocation: 'commensurate with' (proportionate to).", "Stałe połączenie: „commensurate with” (współmierny do).", "Feste Verbindung: „commensurate with“.", "Colocación: 'commensurate with'.", "Collocation : « commensurate with ».", "צירוף קבוע: „commensurate with“.")),
        gPrep("g07", .godlike, expr: "inured to",
            ["Polar explorers soon grow inured ___ biting wind.", "Locals became inured ___ the constant harbor noise."],
            correct: "to", distractors: ["with", "from", "by"],
            rule: gLoc("Collocation: 'inured to' (hardened/accustomed to).", "Stałe połączenie: „inured to” (zahartowany na).", "Feste Verbindung: „inured to“.", "Colocación: 'inured to'.", "Collocation : « inured to ».", "צירוף קבוע: „inured to“.")),
        gPrep("g08", .godlike, expr: "beholden to",
            ["Independent judges must never feel beholden ___ donors.", "We remain deeply beholden ___ our early mentors."],
            correct: "to", distractors: ["for", "with", "of"],
            rule: gLoc("Collocation: 'beholden to' someone (indebted to).", "Stałe połączenie: „beholden to” (zobowiązany wobec).", "Feste Verbindung: „beholden to“.", "Colocación: 'beholden to'.", "Collocation : « beholden to ».", "צירוף קבוע: „beholden to“.")),

        gPOS("g09", .godlike, expr: "[down] (Verb)",
            ["{SUBJ} managed to [down] the entire glass quickly.", "He tried to [down] the bitter tonic in one gulp."],
            pos: .verb,
            rule: gLoc("After 'to', 'down' means 'drink quickly / swallow' (verb).", "Tu „down” oznacza „wypić duszkiem” (czasownik).", "Hier bedeutet „down“ hinunterstürzen (Verb).", "Aquí 'down' significa beber de un trago (verbo).", "Ici « down » signifie avaler d'un trait (verbe).", "כאן „down“ פירושו לשתות בבת אחת (פועל).")),
        gPOS("g10", .godlike, expr: "[but] (Preposition)",
            ["Everyone left the auditorium [but] Maya.", "Nobody knew the password [but] Leo."],
            pos: .preposition,
            rule: gLoc("When 'but' means 'except', it functions as a preposition.", "Gdy „but” znaczy „oprócz”, jest przyimkiem.", "Mit der Bedeutung „außer“ ist „but“ Präposition.", "Cuando 'but' significa 'excepto', es preposición.", "Au sens de « sauf », « but » est préposition.", "כש-„but“ פירושו „מלבד“, זוהי מילת יחס.")),
        gPOS("g11", .godlike, expr: "[round] (Preposition)",
            ["{SUBJ} quietly walked [round] the stone corner.", "The moon slowly orbits [round] our planet."],
            pos: .preposition,
            rule: gLoc("Before a noun phrase indicating path, 'round' is a preposition.", "Przed rzeczownikiem wskazującym trasę to przyimek.", "Vor einem Nomen als Wegangabe ist „round“ Präposition.", "Antes de un lugar, 'round' es preposición.", "Devant un lieu, « round » est préposition.", "לפני שם עצם המציין מסלול זו מילת יחס.")),
        gPOS("g12", .godlike, expr: "[near] (Verb)",
            ["Two cargo ships steadily [near] the foggy harbor.", "Our exams rapidly [near] the final deadline."],
            pos: .verb,
            rule: gLoc("Here 'near' means 'approach / draw close to' (verb).", "Tu „near” oznacza „zbliżać się” (czasownik).", "Hier bedeutet „near“ sich nähern (Verb).", "Aquí 'near' significa acercarse (verbo).", "Ici « near » signifie approcher (verbe).", "כאן „near“ פירושו להתקרב (פועל).")),

        gForm("g13", .godlike, expr: "ambiguous / ambiguity",
            ["Legal contracts must eliminate all careless ___.", "The clause contained a costly ___ about dates."],
            correct: "ambiguity", distractors: ["ambiguous", "ambiguously", "ambivalent"],
            rule: gLoc("Use the abstract noun 'ambiguity' after 'all careless' / 'a costly'.", "Po przymiotniku potrzebny jest rzeczownik.", "Nach Adjektiven folgt ein Nomen.", "Tras el adjetivo va el sustantivo.", "Après l'adjectif, le nom est requis.", "אחרי שם תואר דרוש שם עצם.")),
        gForm("g14", .godlike, expr: "unequivocal / unequivocally",
            ["The panel ___ rejected every unfounded claim.", "All witnesses confirmed the timeline ___."],
            correct: "unequivocally", distractors: ["unequivocal", "equivocation", "equivocal"],
            rule: gLoc("Modify 'rejected' / 'confirmed' with the adverb form.", "Czasownik określamy przysłówkiem.", "Verben werden durch ein Adverb bestimmt.", "Modifica el verbo con un adverbio.", "Modifiez le verbe par un adverbe.", "תארו את הפועל בעזרת תואר הפועל.")),

        gMulti("g15", .godlike, expr: "Adverbs (godlike)", pos: .adverb,
            correct: ["heretofore", "erstwhile", "verbatim", "askew"], distractors: ["laconic", "chasm"],
            rule: gLoc("Archaic/formal adverbs modifying time, manner, or position.", "Formalne przysłówki czasu i sposobu.", "Gehobene Adverbien der Zeit und Art.", "Adverbios formales de tiempo y modo.", "Adverbes soutenus de temps et manière.", "תוארי פועל גבוהים של זמן ואופן.")),
        gMulti("g16", .godlike, expr: "Interjections (godlike)", pos: .interjection,
            correct: ["alas", "bravo", "eureka", "huzzah"], distractors: ["seldom", "beneath"],
            rule: gLoc("Classic literary and celebratory exclamations.", "Klasyczne wykrzykniki literackie.", "Klassische Ausrufe (Interjektionen).", "Exclamaciones literarias clásicas.", "Interjections littéraires classiques.", "מילות קריאה ספרותיות קלאסיות."))
    ]

    // MARK: - 56. Parts of Speech & Prepositions Generator

    func generatePartsOfSpeech(level: GameLevel, maxTime: Double) -> Question {
        let pool = grammarPool(for: level)
        let item = pool.randomElement() ?? Self.grammarStorage[0]
        return makePartsOfSpeechQuestion(from: item, maxTime: maxTime)
    }

    func makePartsOfSpeechQuestion(from item: GrammarItem, maxTime: Double) -> Question {
        switch item.mode {
        case .prepositionBlank(let templates, let subjectGroup, let correct, let distractors):
            let subj = pickSubject(for: subjectGroup)
            let raw = templates.randomElement() ?? templates[0]
            let sentence = renderEnglishTemplate(raw, subject: subj)
            let options = makeStringOptions(correct: correct, distractors: distractors.shuffled())
            let correctIdx = options.firstIndex(of: correct) ?? 0
            return Question(
                itemKey: item.key,
                text: verbLTR(sentence),
                subtext: NSLocalizedString("prompt_grammar_preposition", comment: "Choose the correct preposition"),
                options: options,
                correctIndex: correctIdx,
                maxTime: maxTime * 1.2
            )

        case .wordFormBlank(let templates, let subjectGroup, let correct, let distractors):
            let subj = pickSubject(for: subjectGroup)
            let raw = templates.randomElement() ?? templates[0]
            let sentence = renderEnglishTemplate(raw, subject: subj)
            let options = makeStringOptions(correct: correct, distractors: distractors.shuffled())
            let correctIdx = options.firstIndex(of: correct) ?? 0
            return Question(
                itemKey: item.key,
                text: verbLTR(sentence),
                subtext: NSLocalizedString("prompt_grammar_word_form", comment: "Choose the right word form"),
                options: options,
                correctIndex: correctIdx,
                maxTime: maxTime * 1.2
            )

        case .identifyPOS(let templates, let subjectGroup, let targetPOS):
            let subj = pickSubject(for: subjectGroup)
            let raw = templates.randomElement() ?? templates[0]
            let sentence = renderEnglishTemplate(raw, subject: subj)
            let correctName = localizedPartOfSpeech(for: targetPOS)
            let confusing = targetPOS.confusingParts.shuffled()
            let rest = PartOfSpeech.allCases.filter { $0 != targetPOS && !confusing.contains($0) }.shuffled()
            let distractors = (confusing + rest).map { localizedPartOfSpeech(for: $0) }
            let options = makeStringOptions(correct: correctName, distractors: distractors)
            let correctIdx = options.firstIndex(of: correctName) ?? 0
            return Question(
                itemKey: item.key,
                text: verbLTR(sentence),
                subtext: NSLocalizedString("prompt_grammar_pos_identify", comment: "Part of speech of the [word]?"),
                options: options,
                correctIndex: correctIdx,
                maxTime: maxTime * 1.15
            )

        case .posMultiSelect(let targetPOS, let correctWords, let distractorWords):
            let minCorrect = max(1, 4 - distractorWords.count)
            let maxCorrect = min(4, correctWords.count)
            let validCounts = Array(minCorrect...max(minCorrect, maxCorrect))
            let desiredCorrect = validCounts.randomElement() ?? minCorrect

            let chosenCorrect = Array(correctWords.shuffled().prefix(desiredCorrect))
            let neededDistractors = 4 - chosenCorrect.count
            let chosenDistractors = Array(distractorWords.shuffled().prefix(neededDistractors))

            var combined: [(String, Bool)] = chosenCorrect.map { ($0, true) } + chosenDistractors.map { ($0, false) }
            combined.shuffle()

            let options = combined.map(\.0)
            var correctIndices = Set<Int>()
            for (idx, entry) in combined.enumerated() where entry.1 {
                correctIndices.insert(idx)
            }

            return Question(
                itemKey: item.key,
                text: localizedPartOfSpeechPlural(for: targetPOS),
                subtext: NSLocalizedString("prompt_grammar_pos_multi", comment: "Select all words in this group"),
                options: options,
                correctIndex: correctIndices.sorted().first ?? 0,
                maxTime: maxTime * 1.25,
                interactionMode: .multiSelect(correctIndices: correctIndices)
            )
        }
    }
}
