import Foundation

// MARK: - Languages: Synonyms, Antonyms & Confusable Words (55, Option B: English-Learner Mode)

enum WordRelationKind: String, CaseIterable {
    case synonym
    case antonym
    case confusable

    var names: [String: String] {
        switch self {
        case .synonym: return ["en": "Synonym", "pl": "Synonim", "de": "Synonym", "es": "Sinónimo", "fr": "Synonyme", "he": "מילה נרדפת"]
        case .antonym: return ["en": "Antonym", "pl": "Antonim", "de": "Antonym", "es": "Antónimo", "fr": "Antonyme", "he": "הפך"]
        case .confusable: return ["en": "Confusable Word", "pl": "Mylące słowo", "de": "Verwechselbares Wort", "es": "Palabra confusa", "fr": "Mot confondu", "he": "מילה מבלבלת"]
        }
    }
}

enum WordRelationMode {
    case singleChoice(correct: String, distractors: [String])
    case multiSelect(correctOptions: [String], distractorOptions: [String])
}

struct WordRelationItem {
    let key: String
    let expression: String
    let prompt: String
    let subtextKey: String
    let summaryAnswer: String
    let explanation: [String: String]
    let kind: WordRelationKind
    let mode: WordRelationMode
    let level: GameLevel
}

extension QuestionGenerator {

    var allWordRelationItems: [WordRelationItem] {
        Self.wordRelationStorage
    }

    func wordRelationByKey(_ key: String) -> WordRelationItem? {
        Self.wordRelationStorage.first { $0.key == key }
    }

    func wordRelationsPool(for level: GameLevel) -> [WordRelationItem] {
        Self.wordRelationStorage.filter { $0.level == level }
    }

    func localizedWordRelationKind(for kind: WordRelationKind) -> String {
        let lang = currentPreferredLanguageCode()
        return kind.names[lang] ?? kind.names["en"] ?? kind.rawValue.capitalized
    }

    func localizedWordRelationExplanation(for item: WordRelationItem) -> String {
        let lang = currentPreferredLanguageCode()
        return item.explanation[lang] ?? item.explanation["en"] ?? ""
    }

    func localizedWordRelationDetails(for item: WordRelationItem) -> [String] {
        let answerFmt = NSLocalizedString("word_detail_answer", comment: "Answer: %@")
        let usageFmt = NSLocalizedString("word_detail_usage", comment: "Usage: %@")
        return [
            String(format: answerFmt, item.summaryAnswer),
            String(format: usageFmt, localizedWordRelationExplanation(for: item))
        ]
    }

    private static func wLoc(_ en: String, _ pl: String, _ de: String, _ es: String, _ fr: String, _ he: String) -> [String: String] {
        ["en": en, "pl": pl, "de": de, "es": es, "fr": fr, "he": he]
    }

    private static func wLtr(_ s: String) -> String {
        "\u{2066}\(s)\u{2069}"
    }

    private static func wSingle(
        _ id: String,
        _ level: GameLevel,
        _ kind: WordRelationKind,
        _ subtextKey: String,
        expr: String,
        prompt: String,
        correct: String,
        distractors: [String],
        note: [String: String]
    ) -> WordRelationItem {
        WordRelationItem(
            key: "word_\(id)",
            expression: expr,
            prompt: wLtr(prompt),
            subtextKey: subtextKey,
            summaryAnswer: correct,
            explanation: note,
            kind: kind,
            mode: .singleChoice(correct: correct, distractors: distractors),
            level: level
        )
    }

    private static func wMulti(
        _ id: String,
        _ level: GameLevel,
        _ kind: WordRelationKind,
        _ subtextKey: String,
        expr: String,
        prompt: String,
        summary: String,
        correct: [String],
        distractors: [String],
        note: [String: String]
    ) -> WordRelationItem {
        WordRelationItem(
            key: "word_\(id)",
            expression: expr,
            prompt: wLtr(prompt),
            subtextKey: subtextKey,
            summaryAnswer: summary,
            explanation: note,
            kind: kind,
            mode: .multiSelect(correctOptions: correct, distractorOptions: distractors),
            level: level
        )
    }

    static let wordRelationStorage: [WordRelationItem] = [
        // MARK: - Beginner (16: 5 syn, 5 ant, 6 confusable)
        wSingle("b01", .beginner, .synonym, "prompt_word_synonym",
            expr: "Big", prompt: "Big", correct: "large", distractors: ["tiny", "slow", "cold"],
            note: wLoc("'Big' and 'large' both mean great in size.", "„Big” i „large” oznaczają duży.", "„Big“ und „large“ bedeuten beide groß.", "'Big' y 'large' significan grande.", "« Big » et « large » signifient grand.", "שתי המילים מתארות גודל רב.")),
        wSingle("b02", .beginner, .synonym, "prompt_word_synonym",
            expr: "Fast", prompt: "Fast", correct: "quick", distractors: ["heavy", "quiet", "early"],
            note: wLoc("'Fast' and 'quick' describe moving at high speed.", "„Fast” i „quick” oznaczają szybki.", "„Fast“ und „quick“ bedeuten schnell.", "'Fast' y 'quick' significan rápido.", "« Fast » et « quick » signifient rapide.", "שתי המילים מתארות מהירות גבוהה.")),
        wMulti("b03", .beginner, .synonym, "prompt_word_synonym_multi",
            expr: "Happy", prompt: "Happy", summary: "glad, joyful, cheerful",
            correct: ["glad", "joyful", "cheerful"], distractors: ["angry", "sad"],
            note: wLoc("Glad, joyful, and cheerful all express happiness.", "„Glad”, „joyful” i „cheerful” wyrażają radość.", "Glad, joyful und cheerful drücken Freude aus.", "Glad, joyful y cheerful expresan alegría.", "Glad, joyful et cheerful expriment la joie.", "כולן מתארות שמחה ומצב רוח טוב.")),
        wSingle("b04", .beginner, .synonym, "prompt_word_synonym",
            expr: "Smart", prompt: "Smart", correct: "clever", distractors: ["tired", "loud", "soft"],
            note: wLoc("'Smart' and 'clever' mean quick to learn and understand.", "„Smart” i „clever” oznaczają mądry, bystry.", "„Smart“ und „clever“ bedeuten klug.", "'Smart' y 'clever' significan inteligente.", "« Smart » et « clever » signifient intelligent.", "שתי המילים מתארות חכמה ופיקחות.")),
        wSingle("b05", .beginner, .synonym, "prompt_word_synonym",
            expr: "Begin", prompt: "Begin", correct: "start", distractors: ["finish", "forget", "sleep"],
            note: wLoc("'Begin' and 'start' both mean to take the first step.", "„Begin” i „start” oznaczają zaczynać.", "„Begin“ und „start“ bedeuten anfangen.", "'Begin' y 'start' significan empezar.", "« Begin » et « start » signifient commencer.", "שתי המילים פירושן להתחיל.")),

        wSingle("b06", .beginner, .antonym, "prompt_word_antonym",
            expr: "Hot", prompt: "Hot", correct: "cold", distractors: ["warm", "bright", "dry"],
            note: wLoc("'Cold' is the direct opposite of 'hot'.", "„Cold” (zimny) to przeciwieństwo „hot” (gorący).", "„Cold“ ist das Gegenteil von „hot“.", "'Cold' es lo opuesto de 'hot'.", "« Cold » est le contraire de « hot ».", "„Cold“ (קר) הוא ההפך של „hot“ (חם).")),
        wSingle("b07", .beginner, .antonym, "prompt_word_antonym",
            expr: "Open", prompt: "Open", correct: "closed", distractors: ["wide", "clean", "empty"],
            note: wLoc("'Closed' means shut, opposite of 'open'.", "„Closed” (zamknięty) to przeciwieństwo „open”.", "„Closed“ ist das Gegenteil von „open“.", "'Closed' significa cerrado, opuesto de 'open'.", "« Closed » est l'opposé de « open ».", "„Closed“ (סגור) הוא ההפך של „open“ (פתוח).")),
        wMulti("b08", .beginner, .antonym, "prompt_word_antonym_multi",
            expr: "Easy", prompt: "Easy", summary: "hard, difficult",
            correct: ["hard", "difficult"], distractors: ["simple", "short", "calm"],
            note: wLoc("'Hard' and 'difficult' are opposites of 'easy'; 'simple' is a synonym.", "„Hard” i „difficult” to przeciwieństwa „easy”.", "Hard und difficult sind Gegenteile von easy.", "Hard y difficult son antónimos de easy.", "Hard et difficult sont contraires à easy.", "„Hard“ ו-„difficult“ הן הפכים של „easy“.")),
        wSingle("b09", .beginner, .antonym, "prompt_word_antonym",
            expr: "Early", prompt: "Early", correct: "late", distractors: ["soon", "loud", "tall"],
            note: wLoc("'Late' means after the expected time, opposite of 'early'.", "„Late” (późno) to przeciwieństwo „early” (wcześnie).", "„Late“ ist das Gegenteil von „early“.", "'Late' es lo opuesto de 'early'.", "« Late » est le contraire de « early ».", "„Late“ (מאוחר) הוא ההפך של „early“ (מוקדם).")),
        wSingle("b10", .beginner, .antonym, "prompt_word_antonym",
            expr: "Empty", prompt: "Empty", correct: "full", distractors: ["dark", "wet", "round"],
            note: wLoc("'Full' means containing as much as possible, opposite of 'empty'.", "„Full” (pełny) to przeciwieństwo „empty” (pusty).", "„Full“ ist das Gegenteil von „empty“.", "'Full' es lo opuesto de 'empty'.", "« Full » est l'opposé de « empty ».", "„Full“ (מלא) הוא ההפך של „empty“ (ריק).")),

        wSingle("b11", .beginner, .confusable, "prompt_word_confusable",
            expr: "their / there", prompt: "The kids put ___ backpacks by the door.", correct: "their", distractors: ["there", "they're", "then"],
            note: wLoc("Use 'their' to show possession (belonging to them).", "„Their” oznacza przynależność (ich).", "„Their“ zeigt Besitz (ihr).", "'Their' indica posesión (su/de ellos).", "« Their » marque la possession (leur).", "משתמשים ב-„their“ כדי לציין שייכות (שלהם).")),
        wSingle("b12", .beginner, .confusable, "prompt_word_confusable",
            expr: "to / too", prompt: "This bag is ___ heavy for me to lift.", correct: "too", distractors: ["to", "two", "tow"],
            note: wLoc("'Too' means 'excessively' or 'also'.", "„Too” oznacza „zbyt” albo „także”.", "„Too“ bedeutet „zu“ oder „auch“.", "'Too' significa 'demasiado' o 'también'.", "« Too » signifie « trop » ou « aussi ».", "„Too“ פירושו „יותר מדי“ או „גם“.")),
        wSingle("b13", .beginner, .confusable, "prompt_word_confusable",
            expr: "your / you're", prompt: "Call me when ___ ready to leave.", correct: "you're", distractors: ["your", "yore", "yours"],
            note: wLoc("'You're' is the contraction for 'you are'.", "„You're” to skrót od „you are” (jesteś).", "„You're“ ist die Kurzform von „you are“.", "'You're' es la contracción de 'you are'.", "« You're » est la contraction de « you are ».", "„You're“ הוא קיצור של „you are“ (אתה).")),
        wSingle("b14", .beginner, .confusable, "prompt_word_confusable",
            expr: "hear / here", prompt: "Can you ___ the birds singing outside?", correct: "hear", distractors: ["here", "hair", "hare"],
            note: wLoc("'Hear' means perceive sound; 'here' means this place.", "„Hear” to słyszeć, a „here” to tutaj.", "„Hear“ = hören, „here“ = hier.", "'Hear' es oír; 'here' es aquí.", "« Hear » = entendre ; « here » = ici.", "„Hear“ = לשמוע, „here“ = כאן.")),
        wSingle("b15", .beginner, .confusable, "prompt_word_confusable",
            expr: "right / write", prompt: "Please ___ your name at the top of the page.", correct: "write", distractors: ["right", "rite", "ride"],
            note: wLoc("'Write' means form words on paper; 'right' means correct or direction.", "„Write” to pisać, a „right” to prawy / poprawny.", "„Write“ = schreiben, „right“ = richtig/rechts.", "'Write' es escribir; 'right' es correcto/derecha.", "« Write » = écrire ; « right » = correct/droite.", "„Write“ = לכתוב, „right“ = נכון או ימין.")),
        wSingle("b16", .beginner, .confusable, "prompt_word_confusable",
            expr: "buy / by", prompt: "We need to ___ milk from the store.", correct: "buy", distractors: ["by", "bye", "bi"],
            note: wLoc("'Buy' means purchase; 'by' means next to or via.", "„Buy” to kupować, a „by” to obok / przez.", "„Buy“ = kaufen, „by“ = neben/von.", "'Buy' es comprar; 'by' es junto a/por.", "« Buy » = acheter ; « by » = près de/par.", "„Buy“ = לקנות, „by“ = ליד או על ידי.")),

        // MARK: - Easy (16: 5 syn, 5 ant, 6 confusable)
        wSingle("e01", .easy, .synonym, "prompt_word_synonym",
            expr: "Ancient", prompt: "Ancient", correct: "very old", distractors: ["modern", "sharp", "fresh"],
            note: wLoc("'Ancient' describes something from long ago.", "„Ancient” oznacza bardzo stary, starożytny.", "„Ancient“ bedeutet sehr alt / antik.", "'Ancient' describe algo muy antiguo.", "« Ancient » décrit quelque chose de très ancien.", "„Ancient“ מתאר דבר עתיק מאוד.")),
        wMulti("e02", .easy, .synonym, "prompt_word_synonym_multi",
            expr: "Brave", prompt: "Brave", summary: "courageous, fearless, bold",
            correct: ["courageous", "fearless", "bold"], distractors: ["timid", "cowardly"],
            note: wLoc("Courageous, fearless, and bold all mean showing bravery.", "„Courageous”, „fearless” i „bold” znaczą odważny.", "Mutig, furchtlos und kühn sind Synonyme.", "Valiente, intrépido y audaz son sinónimos.", "Courageux, intrépide et audacieux sont synonymes.", "כולן מתארות אומץ לב.")),
        wMulti("e03", .easy, .synonym, "prompt_word_synonym_multi",
            expr: "Tiny", prompt: "Tiny", summary: "miniature, minuscule, petite",
            correct: ["miniature", "minuscule", "petite"], distractors: ["enormous", "giant"],
            note: wLoc("Miniature, minuscule, and petite all mean extremely small.", "Wszystkie trzy oznaczają bardzo mały.", "Alle drei bedeuten winzig klein.", "Las tres significan diminuto.", "Toutes trois signifient minuscule.", "כולן מתארות משהו קטן במיוחד.")),
        wSingle("e04", .easy, .synonym, "prompt_word_synonym",
            expr: "Huge", prompt: "Huge", correct: "enormous", distractors: ["narrow", "shallow", "weak"],
            note: wLoc("'Enormous' and 'huge' both describe tremendous size.", "„Enormous” i „huge” oznaczają ogromny.", "„Enormous“ und „huge“ bedeuten riesig.", "'Enormous' y 'huge' significan enorme.", "« Enormous » et « huge » signifient immense.", "שתי המילים פירושן ענק.")),
        wSingle("e05", .easy, .synonym, "prompt_word_synonym",
            expr: "Calm", prompt: "Calm", correct: "peaceful", distractors: ["chaotic", "rough", "nervous"],
            note: wLoc("'Peaceful' means quiet and free from stress, like 'calm'.", "„Peaceful” oznacza spokojny, podobnie jak „calm”.", "„Peaceful“ bedeutet ruhig wie „calm“.", "'Peaceful' significa tranquilo, como 'calm'.", "« Peaceful » signifie paisible, comme « calm ».", "„Peaceful“ פירושו שליו ורגוע.")),

        wSingle("e06", .easy, .antonym, "prompt_word_antonym",
            expr: "Generous", prompt: "Generous", correct: "stingy", distractors: ["kind", "wealthy", "polite"],
            note: wLoc("'Stingy' means unwilling to share or spend, opposite of 'generous'.", "„Stingy” (skąpy) to przeciwieństwo „generous” (hojny).", "„Stingy“ (geizig) ist das Gegenteil von „generous“.", "'Stingy' (tacaño) es lo opuesto de 'generous'.", "« Stingy » (avare) s'oppose à « generous ».", "„Stingy“ (קמצן) הוא ההפך של „generous“ (נדיב).")),
        wSingle("e07", .easy, .antonym, "prompt_word_antonym",
            expr: "Fragile", prompt: "Fragile", correct: "sturdy", distractors: ["delicate", "glassy", "brittle"],
            note: wLoc("'Sturdy' means strong and solid, opposite of 'fragile'.", "„Sturdy” (solidny) to przeciwieństwo „fragile” (kruchy).", "„Sturdy“ (robust) ist das Gegenteil von „fragile“.", "'Sturdy' (resistente) es opuesto de 'fragile'.", "« Sturdy » (robuste) s'oppose à « fragile ».", "„Sturdy“ (חזק ויציב) הוא ההפך של „fragile“ (שביר).")),
        wSingle("e08", .easy, .antonym, "prompt_word_antonym",
            expr: "Polite", prompt: "Polite", correct: "rude", distractors: ["gentle", "honest", "quiet"],
            note: wLoc("'Rude' means impolite or disrespectful.", "„Rude” (niegrzeczny) to przeciwieństwo „polite”.", "„Rude“ (unhöflich) ist das Gegenteil von „polite“.", "'Rude' (grosero) es opuesto de 'polite'.", "« Rude » (impoli) s'oppose à « polite ».", "„Rude“ (גס רוח) הוא ההפך של „polite“ (מנומס).")),
        wSingle("e09", .easy, .antonym, "prompt_word_antonym",
            expr: "Modern", prompt: "Modern", correct: "outdated", distractors: ["current", "fresh", "digital"],
            note: wLoc("'Outdated' means old-fashioned, opposite of 'modern'.", "„Outdated” (przestarzały) to przeciwieństwo „modern”.", "„Outdated“ (veraltet) ist das Gegenteil von „modern“.", "'Outdated' (anticuado) es opuesto de 'modern'.", "« Outdated » (dépassé) s'oppose à « modern ».", "„Outdated“ (מיושן) הוא ההפך של „modern“ (מודרני).")),
        wMulti("e10", .easy, .antonym, "prompt_word_antonym_multi",
            expr: "Scarce", prompt: "Scarce", summary: "plentiful, abundant",
            correct: ["plentiful", "abundant"], distractors: ["rare", "missing", "limited"],
            note: wLoc("'Plentiful' and 'abundant' mean available in large amounts.", "„Plentiful” i „abundant” oznaczają obfity.", "Plentiful und abundant bedeuten reichlich.", "Plentiful y abundant significan abundante.", "Plentiful et abundant signifient abondant.", "„Plentiful“ ו-„abundant“ פירושן בשפע.")),

        wSingle("e11", .easy, .confusable, "prompt_word_confusable",
            expr: "accept / except", prompt: "Everyone came to the party ___ Mark.", correct: "except", distractors: ["accept", "expect", "aspect"],
            note: wLoc("'Except' means excluding; 'accept' means agree to receive.", "„Except” = z wyjątkiem; „accept” = przyjąć.", "„Except“ = außer; „accept“ = annehmen.", "'Except' = excepto; 'accept' = aceptar.", "« Except » = sauf ; « accept » = accepter.", "„Except“ = מלבד; „accept“ = לקבל.")),
        wSingle("e12", .easy, .confusable, "prompt_word_confusable",
            expr: "lose / loose", prompt: "Be careful not to ___ your house keys.", correct: "lose", distractors: ["loose", "loss", "louse"],
            note: wLoc("'Lose' (verb) = misplace; 'loose' (adj) = not tight.", "„Lose” (gubić) vs „loose” (luźny).", "„Lose“ = verlieren; „loose“ = locker.", "'Lose' = perder; 'loose' = flojo.", "« Lose » = perdre ; « loose » = ample/lâche.", "„Lose“ = לאבד; „loose“ = רפוי.")),
        wSingle("e13", .easy, .confusable, "prompt_word_confusable",
            expr: "desert / dessert", prompt: "We ordered chocolate cake for ___.", correct: "dessert", distractors: ["desert", "decent", "descent"],
            note: wLoc("Trick: 'dessert' has two s's for 'sweet stuff'.", "„Dessert” (deser) ma dwa „s”; „desert” to pustynia.", "„Dessert“ = Nachtisch (2 s); „desert“ = Wüste.", "'Dessert' = postre; 'desert' = desierto.", "« Dessert » = dessert ; « desert » = désert.", "„Dessert“ = קינוח (שני s); „desert“ = מדבר.")),
        wSingle("e14", .easy, .confusable, "prompt_word_confusable",
            expr: "weather / whether", prompt: "I don't know ___ she will join us tonight.", correct: "whether", distractors: ["weather", "feather", "neither"],
            note: wLoc("'Whether' introduces a choice or doubt; 'weather' is rain/sun.", "„Whether” = czy; „weather” = pogoda.", "„Whether“ = ob; „weather“ = Wetter.", "'Whether' = si (duda); 'weather' = clima.", "« Whether » = si ; « weather » = météo.", "„Whether“ = האם; „weather“ = מזג אוויר.")),
        wSingle("e15", .easy, .confusable, "prompt_word_confusable",
            expr: "brake / break", prompt: "Hit the ___ before the red light!", correct: "brake", distractors: ["break", "brick", "brook"],
            note: wLoc("'Brake' stops a vehicle; 'break' means shatter or pause.", "„Brake” = hamulec; „break” = złamać / przerwa.", "„Brake“ = Bremse; „break“ = brechen/Pause.", "'Brake' = freno; 'break' = romper/pausa.", "« Brake » = frein ; « break » = casser/pause.", "„Brake“ = בלם; „break“ = לשבור או הפסקה.")),
        wSingle("e16", .easy, .confusable, "prompt_word_confusable",
            expr: "peace / piece", prompt: "She ate a small ___ of apple pie.", correct: "piece", distractors: ["peace", "pace", "peach"],
            note: wLoc("'Piece' means a portion (pie-ce of pie); 'peace' means calm.", "„Piece” = kawałek; „peace” = pokój.", "„Piece“ = Stück; „peace“ = Frieden.", "'Piece' = pedazo; 'peace' = paz.", "« Piece » = morceau ; « peace » = paix.", "„Piece“ = חתיכה; „peace“ = שלום.")),

        // MARK: - Medium (16: 5 syn, 5 ant, 6 confusable)
        wMulti("m01", .medium, .synonym, "prompt_word_synonym_multi",
            expr: "Abundant", prompt: "Abundant", summary: "plentiful, ample, copious",
            correct: ["plentiful", "ample", "copious"], distractors: ["scarce", "meager"],
            note: wLoc("Plentiful, ample, and copious mean existing in large quantities.", "Wszystkie trzy oznaczają obfity, liczny.", "Alle drei bedeuten reichlich vorhanden.", "Todas significan abundante.", "Toutes signifient abondant.", "כולן מתארות שפע וכמות גדולה.")),
        wSingle("m02", .medium, .synonym, "prompt_word_synonym",
            expr: "Reluctant", prompt: "Reluctant", correct: "hesitant", distractors: ["eager", "prompt", "reckless"],
            note: wLoc("'Reluctant' means unwilling or hesitant to act.", "„Reluctant” oznacza niechętny, wahający się.", "„Reluctant“ bedeutet zögerlich / widerwillig.", "'Reluctant' significa reacio o vacilante.", "« Reluctant » signifie réticent.", "„Reluctant“ פירושו מהסס או לא שש.")),
        wSingle("m03", .medium, .synonym, "prompt_word_synonym",
            expr: "Vivid", prompt: "Vivid", correct: "bright", distractors: ["dull", "faint", "murky"],
            note: wLoc("'Vivid' describes intensely clear colors or memories.", "„Vivid” oznacza żywy, jaskrawy, wyraźny.", "„Vivid“ bedeutet lebhaft / kräftig.", "'Vivid' significa vívido o brillante.", "« Vivid » signifie vif / éclatant.", "„Vivid“ מתאר צבעים או זיכרונות חדים ומלאי חיים.")),
        wSingle("m04", .medium, .synonym, "prompt_word_synonym",
            expr: "Diligent", prompt: "Diligent", correct: "hardworking", distractors: ["lazy", "careless", "fickle"],
            note: wLoc("'Diligent' means showing steady, careful effort.", "„Diligent” oznacza pilny, pracowity.", "„Diligent“ bedeutet fleißig / sorgfältig.", "'Diligent' significa diligente y trabajador.", "« Diligent » signifie assidu / appliqué.", "„Diligent“ פירושו חרוץ ושקדן.")),
        wSingle("m05", .medium, .synonym, "prompt_word_synonym",
            expr: "Sincere", prompt: "Sincere", correct: "genuine", distractors: ["fake", "sly", "hollow"],
            note: wLoc("'Sincere' means honest and free of pretense.", "„Sincere” oznacza szczery, autentyczny.", "„Sincere“ bedeutet aufrichtig / echt.", "'Sincere' significa sincero o genuino.", "« Sincere » signifie sincère / authentique.", "„Sincere“ פירושו כן ואמיתי.")),

        wMulti("m06", .medium, .antonym, "prompt_word_antonym_multi",
            expr: "Hostile", prompt: "Hostile", summary: "friendly, welcoming, amicable",
            correct: ["friendly", "welcoming", "amicable"], distractors: ["aggressive", "bitter"],
            note: wLoc("Friendly, welcoming, and amicable oppose 'hostile'.", "„Friendly”, „welcoming” i „amicable” to przeciwieństwa wrogiego.", "Freundlich und einladend sind Gegenteile von feindselig.", "Amigable y acogedor son antónimos de hostil.", "Amical et accueillant s'opposent à hostile.", "כולן הפכים של „hostile“ (עוין).")),
        wSingle("m07", .medium, .antonym, "prompt_word_antonym",
            expr: "Lenient", prompt: "Lenient", correct: "strict", distractors: ["gentle", "mild", "soft"],
            note: wLoc("'Strict' demands rigid rules, opposite of 'lenient'.", "„Strict” (surowy) to przeciwieństwo „lenient” (łagodny).", "„Strict“ (streng) ist das Gegenteil von „lenient“.", "'Strict' (estricto) es opuesto de 'lenient'.", "« Strict » s'oppose à « lenient » (indulgent).", "„Strict“ (קפדני) הוא ההפך של „lenient“ (סלחני).")),
        wSingle("m08", .medium, .antonym, "prompt_word_antonym",
            expr: "Opaque", prompt: "Opaque", correct: "transparent", distractors: ["cloudy", "dark", "thick"],
            note: wLoc("'Transparent' lets light pass clearly, opposite of 'opaque'.", "„Transparent” (przezroczysty) vs „opaque” (nieprzezroczysty).", "„Transparent“ ist das Gegenteil von „opaque“ (undurchsichtig).", "'Transparent' es opuesto de 'opaque' (opaco).", "« Transparent » s'oppose à « opaque ».", "„Transparent“ (שקוף) הוא ההפך של „opaque“ (אטום).")),
        wSingle("m09", .medium, .antonym, "prompt_word_antonym",
            expr: "Frugal", prompt: "Frugal", correct: "wasteful", distractors: ["thrifty", "careful", "modest"],
            note: wLoc("'Frugal' saves money wisely; 'wasteful' spends recklessly.", "„Frugal” (oszczędny) vs „wasteful” (rozrzutny).", "„Frugal“ (sparsam) vs. „wasteful“ (verschwenderisch).", "'Frugal' (ahorrador) vs 'wasteful' (derrochador).", "« Frugal » (économe) vs « wasteful » (gaspilleur).", "„Frugal“ (חסכן) מול „wasteful“ (בזבזן).")),
        wSingle("m10", .medium, .antonym, "prompt_word_antonym",
            expr: "Temporary", prompt: "Temporary", correct: "permanent", distractors: ["brief", "short", "passing"],
            note: wLoc("'Permanent' lasts forever, opposite of 'temporary'.", "„Permanent” (stały) vs „temporary” (tymczasowy).", "„Permanent“ (dauerhaft) vs. „temporary“ (vorübergehend).", "'Permanent' (permanente) vs 'temporary' (temporal).", "« Permanent » s'oppose à « temporary ».", "„Permanent“ (קבוע) הוא ההפך של „temporary“ (זמני).")),

        wSingle("m11", .medium, .confusable, "prompt_word_confusable",
            expr: "affect / effect", prompt: "Heavy rain may ___ our picnic plans.", correct: "affect", distractors: ["effect", "infect", "defect"],
            note: wLoc("'Affect' is usually a verb (influence); 'effect' is usually a noun (result).", "„Affect” (wpływać) to czasownik; „effect” (skutek) to rzeczownik.", "„Affect“ = beeinflussen (Verb); „effect“ = Wirkung (Nomen).", "'Affect' = afectar (verbo); 'effect' = efecto (sustantivo).", "« Affect » = influencer (verbe) ; « effect » = effet (nom).", "„Affect“ = להשפיע (פועל); „effect“ = השפעה/תוצאה (שם עצם).")),
        wSingle("m12", .medium, .confusable, "prompt_word_confusable",
            expr: "principal / principle", prompt: "Honesty is an important moral ___.", correct: "principle", distractors: ["principal", "printable", "particle"],
            note: wLoc("'Principle' = rule or belief; 'principal' = head of a school / main.", "„Principle” = zasada; „principal” = dyrektor / główny.", "„Principle“ = Prinzip; „principal“ = Schulleiter/Haupt-.", "'Principle' = principio; 'principal' = director/principal.", "« Principle » = principe ; « principal » = directeur/principal.", "„Principle“ = עיקרון; „principal“ = מנהל/עיקרי.")),
        wSingle("m13", .medium, .confusable, "prompt_word_confusable",
            expr: "compliment / complement", prompt: "That red scarf will ___ your gray coat nicely.", correct: "complement", distractors: ["compliment", "implement", "supplement"],
            note: wLoc("'Complement' = completes well; 'compliment' = praise.", "„Complement” = uzupełniać; „compliment” = komplement.", "„Complement“ = ergänzen; „compliment“ = Kompliment.", "'Complement' = complementar; 'compliment' = cumplido.", "« Complement » = compléter ; « compliment » = éloge.", "„Complement“ = משלים; „compliment“ = מחמאה.")),
        wSingle("m14", .medium, .confusable, "prompt_word_confusable",
            expr: "advice / advise", prompt: "Doctors ___ patients to sleep eight hours.", correct: "advise", distractors: ["advice", "device", "devise"],
            note: wLoc("'Advise' (s, /z/) is the verb; 'advice' (c, /s/) is the noun.", "„Advise” to czasownik (radzić); „advice” to rzeczownik (rada).", "„Advise“ = raten (Verb); „advice“ = Rat (Nomen).", "'Advise' = aconsejar (verbo); 'advice' = consejo (sustantivo).", "« Advise » = conseiller ; « advice » = conseil.", "„Advise“ = לייעץ (פועל); „advice“ = עצה (שם עצם).")),
        wSingle("m15", .medium, .confusable, "prompt_word_confusable",
            expr: "stationary / stationery", prompt: "The train remained ___ for ten minutes.", correct: "stationary", distractors: ["stationery", "sanitary", "solitary"],
            note: wLoc("'Stationary' (a) = standing still; 'stationery' (e) = paper/envelopes.", "„Stationary” = nieruchomy; „stationery” = artykuły papiernicze.", "„Stationary“ = stillstehend; „stationery“ = Schreibwaren.", "'Stationary' = inmóvil; 'stationery' = papelería.", "« Stationary » = immobile ; « stationery » = papeterie.", "„Stationary“ = נייח; „stationery“ = כלי כתיבה.")),
        wSingle("m16", .medium, .confusable, "prompt_word_confusable",
            expr: "borrow / lend", prompt: "Could you ___ me your pen for a minute?", correct: "lend", distractors: ["borrow", "rent", "loaned"],
            note: wLoc("'Lend' means give temporarily; 'borrow' means take temporarily.", "„Lend” = pożyczyć komuś; „borrow” = pożyczyć od kogoś.", "„Lend“ = verleihen; „borrow“ = ausleihen.", "'Lend' = prestar; 'borrow' = pedir prestado.", "« Lend » = prêter ; « borrow » = emprunter.", "„Lend“ = להשאיל (לתת); „borrow“ = לשאול (לקבל).")),

        // MARK: - Hard (16: 5 syn, 5 ant, 6 confusable)
        wSingle("h01", .hard, .synonym, "prompt_word_synonym",
            expr: "Ambiguous", prompt: "Ambiguous", correct: "unclear", distractors: ["obvious", "definite", "exact"],
            note: wLoc("'Ambiguous' means open to more than one interpretation.", "„Ambiguous” oznacza dwuznaczny, niejasny.", "„Ambiguous“ bedeutet mehrdeutig / unklar.", "'Ambiguous' significa ambiguo o confuso.", "« Ambiguous » signifie ambigu / peu clair.", "„Ambiguous“ פירושו דו-משמעי או לא ברור.")),
        wMulti("h02", .hard, .synonym, "prompt_word_synonym_multi",
            expr: "Candid", prompt: "Candid", summary: "frank, blunt, forthright",
            correct: ["frank", "blunt", "forthright"], distractors: ["evasive", "deceitful"],
            note: wLoc("Frank, blunt, and forthright all mean openly honest.", "„Frank”, „blunt” i „forthright” znaczą szczery, otwarty.", "Offen, direkt und freimütig sind Synonyme.", "Franco, directo y sincero son sinónimos.", "Franc, direct et ouvert sont synonymes.", "כולן מתארות כנות וישירות.")),
        wSingle("h03", .hard, .synonym, "prompt_word_synonym",
            expr: "Concise", prompt: "Concise", correct: "brief", distractors: ["wordy", "lengthy", "rambling"],
            note: wLoc("'Concise' conveys a lot in very few clear words.", "„Concise” oznacza zwięzły, treściwy.", "„Concise“ bedeutet prägnant / kurz.", "'Concise' significa conciso o breve.", "« Concise » signifie concis / bref.", "„Concise“ פירושו תמציתי וקולע.")),
        wSingle("h04", .hard, .synonym, "prompt_word_synonym",
            expr: "Pragmatic", prompt: "Pragmatic", correct: "practical", distractors: ["dreamy", "abstract", "reckless"],
            note: wLoc("'Pragmatic' focuses on sensible, workable solutions.", "„Pragmatic” oznacza praktyczny, rzeczowy.", "„Pragmatic“ bedeutet praktisch / sachlich.", "'Pragmatic' significa práctico o realista.", "« Pragmatic » signifie pragmatique / pratique.", "„Pragmatic“ פירושו מעשי ותכליתי.")),
        wMulti("h05", .hard, .synonym, "prompt_word_synonym_multi",
            expr: "Meticulous", prompt: "Meticulous", summary: "thorough, painstaking, precise",
            correct: ["thorough", "painstaking", "precise"], distractors: ["sloppy", "hasty"],
            note: wLoc("Thorough, painstaking, and precise describe extreme attention to detail.", "Wszystkie trzy oznaczają skrupulatny i dokładny.", "Gründlich, sorgfältig und präzise sind Synonyme.", "Minucioso, riguroso y preciso son sinónimos.", "Minutieux, rigoureux et précis sont synonymes.", "כולן מתארות דייקנות וקפדנות.")),

        wSingle("h06", .hard, .antonym, "prompt_word_antonym",
            expr: "Adversity", prompt: "Adversity", correct: "fortune", distractors: ["hardship", "trouble", "misery"],
            note: wLoc("'Adversity' means hardship; 'fortune' / prosperity is its opposite.", "„Adversity” (przeciwności) vs „fortune” (pomyślność).", "„Adversity“ (Widrigkeit) vs. „fortune“ (Glück).", "'Adversity' (adversidad) vs 'fortune' (fortuna).", "« Adversity » s'oppose à « fortune ».", "„Adversity“ (מצוקה) מול „fortune“ (מזל/שפע).")),
        wSingle("h07", .hard, .antonym, "prompt_word_antonym",
            expr: "Benevolent", prompt: "Benevolent", correct: "malevolent", distractors: ["kind", "charitable", "generous"],
            note: wLoc("Latin 'bene' (good) vs 'male' (ill/wicked).", "„Benevolent” (życzliwy) vs „malevolent” (złoczynny).", "„Benevolent“ (wohlwollend) vs. „malevolent“ (böswillig).", "'Benevolent' (benévolo) vs 'malevolent' (malévolo).", "« Benevolent » vs « malevolent ».", "„Benevolent“ (מיטיב) מול „malevolent“ (מרושע).")),
        wSingle("h08", .hard, .antonym, "prompt_word_antonym",
            expr: "Resilient", prompt: "Resilient", correct: "vulnerable", distractors: ["tough", "flexible", "adaptable"],
            note: wLoc("'Resilient' recovers quickly; 'vulnerable' is easily harmed.", "„Resilient” (odporny) vs „vulnerable” (podatny na zranienie).", "„Resilient“ (widerstandsfähig) vs. „vulnerable“ (verletzlich).", "'Resilient' (resiliente) vs 'vulnerable' (vulnerable).", "« Resilient » (résilient) vs « vulnerable ».", "„Resilient“ (חסין) מול „vulnerable“ (פגיע).")),
        wSingle("h09", .hard, .antonym, "prompt_word_antonym",
            expr: "Coherent", prompt: "Coherent", correct: "muddled", distractors: ["logical", "clear", "lucid"],
            note: wLoc("'Coherent' makes clear logical sense; 'muddled' is confused.", "„Coherent” (spójny) vs „muddled” (chaotyczny, mętny).", "„Coherent“ (schlüssig) vs. „muddled“ (verworren).", "'Coherent' (coherente) vs 'muddled' (confuso).", "« Coherent » (cohérent) vs « muddled » (confus).", "„Coherent“ (קוהרנטי/עקבי) מול „muddled“ (מבולבל).")),
        wSingle("h10", .hard, .antonym, "prompt_word_antonym",
            expr: "Trivial", prompt: "Trivial", correct: "crucial", distractors: ["minor", "petty", "slight"],
            note: wLoc("'Trivial' means unimportant; 'crucial' means vital.", "„Trivial” (błahy) vs „crucial” (kluczowy).", "„Trivial“ (unbedeutend) vs. „crucial“ (entscheidend).", "'Trivial' vs 'crucial' (decisivo).", "« Trivial » (insignifiant) vs « crucial ».", "„Trivial“ (שולי) מול „crucial“ (מכריע).")),

        wSingle("h11", .hard, .confusable, "prompt_word_confusable",
            expr: "allusion / illusion", prompt: "The novel contains a subtle ___ to Greek mythology.", correct: "allusion", distractors: ["illusion", "delusion", "elusion"],
            note: wLoc("'Allusion' = indirect reference; 'illusion' = false visual impression.", "„Allusion” = aluzja; „illusion” = złudzenie.", "„Allusion“ = Anspielung; „illusion“ = Täuschung.", "'Allusion' = alusión; 'illusion' = ilusión.", "« Allusion » = référence ; « illusion » = illusion.", "„Allusion“ = רמיזה; „illusion“ = אשליה.")),
        wSingle("h12", .hard, .confusable, "prompt_word_confusable",
            expr: "emigrate / immigrate", prompt: "Millions of people ___ to Canada seeking new jobs.", correct: "immigrate", distractors: ["emigrate", "migrate", "evacuate"],
            note: wLoc("'Immigrate' = enter (In); 'emigrate' = leave (Exit).", "„Immigrate” = przybywać (do); „emigrate” = wyjeżdżać (z).", "„Immigrate“ = einwandern; „emigrate“ = auswandern.", "'Immigrate' = inmigrar (entrar); 'emigrate' = emigrar (salir).", "« Immigrate » = immigrer ; « emigrate » = émigrer.", "„Immigrate“ = להגר פנימה; „emigrate“ = להגר החוצה.")),
        wSingle("h13", .hard, .confusable, "prompt_word_confusable",
            expr: "council / counsel", prompt: "The city ___ voted to renovate the public library.", correct: "council", distractors: ["counsel", "consul", "cancel"],
            note: wLoc("'Council' = governing group; 'counsel' = advice or legal advisor.", "„Council” = rada (organ); „counsel” = porada / doradca.", "„Council“ = Rat (Gremium); „counsel“ = Ratschlag/Anwalt.", "'Council' = consejo (junta); 'counsel' = asesorar.", "« Council » = conseil (assemblée) ; « counsel » = avis.", "„Council“ = מועצה; „counsel“ = ייעוץ/יועץ.")),
        wSingle("h14", .hard, .confusable, "prompt_word_confusable",
            expr: "farther / further", prompt: "The gas station is two miles ___ down the highway.", correct: "farther", distractors: ["further", "feather", "father"],
            note: wLoc("'Farther' = measurable physical distance; 'further' = metaphorical/more.", "„Farther” = odległość fizyczna; „further” = dalszy/ponadto.", "„Farther“ = räumlich weiter; „further“ = zusätzlich/weiter.", "'Farther' = distancia física; 'further' = adicional.", "« Farther » = distance physique ; « further » = davantage.", "„Farther“ = מרחק פיזי; „further“ = נוסף/מעבר.")),
        wSingle("h15", .hard, .confusable, "prompt_word_confusable",
            expr: "ensure / insure", prompt: "Double-check the locks to ___ the door is secure.", correct: "ensure", distractors: ["insure", "assure", "endure"],
            note: wLoc("'Ensure' = make certain; 'insure' = protect financially with a policy.", "„Ensure” = upewnić się; „insure” = ubezpieczyć.", "„Ensure“ = sicherstellen; „insure“ = versichern.", "'Ensure' = asegurar que; 'insure' = asegurar con póliza.", "« Ensure » = s'assurer ; « insure » = assurer (contrat).", "„Ensure“ = לוודא; „insure“ = לבטח.")),
        wSingle("h16", .hard, .confusable, "prompt_word_confusable",
            expr: "cite / site", prompt: "Always ___ your sources at the end of an essay.", correct: "cite", distractors: ["site", "sight", "side"],
            note: wLoc("'Cite' = quote/credit; 'site' = location; 'sight' = vision.", "„Cite” = cytować; „site” = miejsce/strona; „sight” = wzrok.", "„Cite“ = zitieren; „site“ = Ort/Website; „sight“ = Sicht.", "'Cite' = citar; 'site' = sitio; 'sight' = vista.", "« Cite » = citer ; « site » = lieu ; « sight » = vue.", "„Cite“ = לצטט; „site“ = אתר; „sight“ = ראייה.")),

        // MARK: - Ultimate (16: 5 syn, 5 ant, 6 confusable)
        wMulti("u01", .ultimate, .synonym, "prompt_word_synonym_multi",
            expr: "Ephemeral", prompt: "Ephemeral", summary: "fleeting, transient, evanescent",
            correct: ["fleeting", "transient", "evanescent"], distractors: ["eternal", "perpetual"],
            note: wLoc("Fleeting, transient, and evanescent mean lasting a very short time.", "Wszystkie trzy oznaczają ulotny, krótkotrwały.", "Kurzlebig, flüchtig und vergänglich sind Synonyme.", "Efímero, fugaz y pasajero son sinónimos.", "Éphémère, fugace et transitoire sont synonymes.", "כולן מתארות דבר חולף וקצר-מועד.")),
        wSingle("u02", .ultimate, .synonym, "prompt_word_synonym",
            expr: "Ubiquitous", prompt: "Ubiquitous", correct: "omnipresent", distractors: ["scarce", "obscure", "isolated"],
            note: wLoc("'Ubiquitous' and 'omnipresent' mean found everywhere at once.", "„Ubiquitous” oznacza wszechobecny.", "„Ubiquitous“ bedeutet allgegenwärtig.", "'Ubiquitous' significa omnipresente.", "« Ubiquitous » signifie omniprésent.", "„Ubiquitous“ פירושו מצוי בכל מקום.")),
        wMulti("u03", .ultimate, .synonym, "prompt_word_synonym_multi",
            expr: "Altruistic", prompt: "Altruistic", summary: "selfless, charitable, philanthropic",
            correct: ["selfless", "charitable", "philanthropic"], distractors: ["selfish", "greedy"],
            note: wLoc("Selfless, charitable, and philanthropic put others first.", "Wszystkie trzy oznaczają bezinteresowny.", "Selbstlos, wohltätig und philanthropisch sind Synonyme.", "Altruista, desinteresado y filantrópico son sinónimos.", "Altruiste, désintéressé et philanthropique sont synonymes.", "כולן מתארות נתינה ללא אנוכיות.")),
        wSingle("u04", .ultimate, .synonym, "prompt_word_synonym",
            expr: "Mitigate", prompt: "Mitigate", correct: "alleviate", distractors: ["aggravate", "provoke", "amplify"],
            note: wLoc("'Mitigate' and 'alleviate' mean make less severe or painful.", "„Mitigate” oznacza łagodzić, zmniejszać skutki.", "„Mitigate“ bedeutet mildern / abschwächen.", "'Mitigate' significa mitigar o aliviar.", "« Mitigate » signifie atténuer.", "„Mitigate“ פירושו להקל או למתן.")),
        wSingle("u05", .ultimate, .synonym, "prompt_word_synonym",
            expr: "Arduous", prompt: "Arduous", correct: "grueling", distractors: ["effortless", "breezy", "trivial"],
            note: wLoc("'Arduous' describes something requiring strenuous effort.", "„Arduous” oznacza żmudny, wyczerpujący.", "„Arduous“ bedeutet mühsam / beschwerlich.", "'Arduous' significa arduo o agotador.", "« Arduous » signifie ardu / pénible.", "„Arduous“ פירושו מפרך וקשה מאוד.")),

        wSingle("u06", .ultimate, .antonym, "prompt_word_antonym",
            expr: "Taciturn", prompt: "Taciturn", correct: "talkative", distractors: ["reserved", "silent", "aloof"],
            note: wLoc("'Taciturn' says very little; 'talkative' chats readily.", "„Taciturn” (małomówny) vs „talkative” (gadatliwy).", "„Taciturn“ (wortkarg) vs. „talkative“ (gesprächig).", "'Taciturn' (taciturno) vs 'talkative' (hablador).", "« Taciturn » (taciturne) vs « talkative » (bavard).", "„Taciturn“ (שקטן) מול „talkative“ (דברן).")),
        wSingle("u07", .ultimate, .antonym, "prompt_word_antonym",
            expr: "Lucid", prompt: "Lucid", correct: "obscure", distractors: ["clear", "articulate", "vivid"],
            note: wLoc("'Lucid' means crystal clear; 'obscure' means hard to understand.", "„Lucid” (klarowny) vs „obscure” (niejasny).", "„Lucid“ (klar) vs. „obscure“ (unklar).", "'Lucid' (lúcido) vs 'obscure' (oscuro).", "« Lucid » (limpide) vs « obscure » (obscur).", "„Lucid“ (צלול) מול „obscure“ (עמום).")),
        wSingle("u08", .ultimate, .antonym, "prompt_word_antonym",
            expr: "Eloquent", prompt: "Eloquent", correct: "inarticulate", distractors: ["fluent", "persuasive", "expressive"],
            note: wLoc("'Eloquent' speaks gracefully; 'inarticulate' struggles to express ideas.", "„Eloquent” (elokwentny) vs „inarticulate” (niewyraźny).", "„Eloquent“ (wortgewandt) vs. „inarticulate“ (unbeholfen).", "'Eloquent' (elocuente) vs 'inarticulate' (inarticulado).", "« Eloquent » (éloquent) vs « inarticulate ».", "„Eloquent“ (רהוט) מול „inarticulate“ (עילג).")),
        wSingle("u09", .ultimate, .antonym, "prompt_word_antonym",
            expr: "Obstinate", prompt: "Obstinate", correct: "compliant", distractors: ["stubborn", "rigid", "defiant"],
            note: wLoc("'Obstinate' refuses to yield; 'compliant' agrees willingly.", "„Obstinate” (uparty) vs „compliant” (ustępliwy).", "„Obstinate“ (stur) vs. „compliant“ (nachgiebig).", "'Obstinate' (obstinado) vs 'compliant' (dócil).", "« Obstinate » (obstiné) vs « compliant » (souple).", "„Obstinate“ (עקשן) מול „compliant“ (גמיש/צייתן).")),
        wSingle("u10", .ultimate, .antonym, "prompt_word_antonym",
            expr: "Superfluous", prompt: "Superfluous", correct: "essential", distractors: ["excess", "surplus", "redundant"],
            note: wLoc("'Superfluous' is more than needed; 'essential' is strictly necessary.", "„Superfluous” (zbędny) vs „essential” (niezbędny).", "„Superfluous“ (überflüssig) vs. „essential“ (wesentlich).", "'Superfluous' (superfluo) vs 'essential' (esencial).", "« Superfluous » (superflu) vs « essential ».", "„Superfluous“ (מיותר) מול „essential“ (חיוני).")),

        wSingle("u11", .ultimate, .confusable, "prompt_word_confusable",
            expr: "discreet / discrete", prompt: "The survey separates answers into four ___ categories.", correct: "discrete", distractors: ["discreet", "decrete", "secret"],
            note: wLoc("'Discrete' = distinct/separate; 'discreet' = tactful/cautious.", "„Discrete” = odrębny; „discreet” = dyskretny.", "„Discrete“ = getrennt; „discreet“ = diskret.", "'Discrete' = separado; 'discreet' = discreto.", "« Discrete » = distinct ; « discreet » = discret.", "„Discrete“ = נפרד/מובחן; „discreet“ = דיסקרטי/זהיר.")),
        wSingle("u12", .ultimate, .confusable, "prompt_word_confusable",
            expr: "elicit / illicit", prompt: "Her question failed to ___ a clear reply from the witness.", correct: "elicit", distractors: ["illicit", "solicit", "explicit"],
            note: wLoc("'Elicit' (verb) = draw out; 'illicit' (adj) = unlawful.", "„Elicit” = wywołać odpowiedź; „illicit” = nielegalny.", "„Elicit“ = entlocken; „illicit“ = unerlaubt.", "'Elicit' = provocar/obtener; 'illicit' = ilícito.", "« Elicit » = susciter ; « illicit » = illicite.", "„Elicit“ = לעורר/להוציא; „illicit“ = בלתי-חוקי.")),
        wSingle("u13", .ultimate, .confusable, "prompt_word_confusable",
            expr: "disinterested / uninterested", prompt: "A judge must remain ___ and free from personal bias.", correct: "disinterested", distractors: ["uninterested", "indifferent", "detachedly"],
            note: wLoc("'Disinterested' = impartial; 'uninterested' = bored/indifferent.", "„Disinterested” = bezstronny; „uninterested” = niezainteresowany.", "„Disinterested“ = unparteiisch; „uninterested“ = desinteressiert.", "'Disinterested' = imparcial; 'uninterested' = aburrido.", "« Disinterested » = impartial ; « uninterested » = désintéressé.", "„Disinterested“ = חסר פניות; „uninterested“ = חסר עניין.")),
        wSingle("u14", .ultimate, .confusable, "prompt_word_confusable",
            expr: "flaunt / flout", prompt: "He continued to ___ the parking rules despite several fines.", correct: "flout", distractors: ["flaunt", "float", "taunt"],
            note: wLoc("'Flout' = openly defy rules; 'flaunt' = show off ostentatiously.", "„Flout” = lekceważyć zasady; „flaunt” = obnosić się z czymś.", "„Flout“ = missachten; „flaunt“ = zur Schau stellen.", "'Flout' = desafiar normas; 'flaunt' = presumir.", "« Flout » = bafouer ; « flaunt » = exhiber.", "„Flout“ = לזלזל בחוקים; „flaunt“ = להתפאר.")),
        wSingle("u15", .ultimate, .confusable, "prompt_word_confusable",
            expr: "proscribe / prescribe", prompt: "The new treaty seeks to ___ the use of toxic gases.", correct: "proscribe", distractors: ["prescribe", "subscribe", "inscribe"],
            note: wLoc("'Proscribe' = forbid; 'prescribe' = recommend medicine/action.", "„Proscribe” = zakazać; „prescribe” = przepisać (lek).", "„Proscribe“ = verbieten; „prescribe“ = verschreiben.", "'Proscribe' = prohibir; 'prescribe' = recetar.", "« Proscribe » = interdire ; « prescribe » = prescrire.", "„Proscribe“ = לאסור; „prescribe“ = לרשום תרופה.")),
        wSingle("u16", .ultimate, .confusable, "prompt_word_confusable",
            expr: "imply / infer", prompt: "From her quiet tone, I could ___ that she disagreed.", correct: "infer", distractors: ["imply", "refer", "defer"],
            note: wLoc("A speaker implies (hints); a listener infers (deduces).", "Mówca „implies” (sugeruje); słuchacz „infers” (wnioskuje).", "Der Sprecher impliziert; der Zuhörer folgert (infer).", "El emisor implica; el oyente infiere.", "L'orateur implique ; l'auditeur infère.", "הדובר רומז (imply); המאזין מסיק (infer).")),

        // MARK: - Godlike (16: 5 syn, 5 ant, 6 confusable)
        wSingle("g01", .godlike, .synonym, "prompt_word_synonym",
            expr: "Obsequious", prompt: "Obsequious", correct: "sycophantic", distractors: ["defiant", "aloof", "candor"],
            note: wLoc("'Obsequious' means overly eager to flatter or obey.", "„Obsequious” oznacza służalczy, nadmiernie uległy.", "„Obsequious“ bedeutet unterwürfig / schmeichlerisch.", "'Obsequious' significa servil o adulador.", "« Obsequious » signifie obséquieux / servile.", "„Obsequious“ פירושו חנפן וכנוע יתר על המידה.")),
        wMulti("g02", .godlike, .synonym, "prompt_word_synonym_multi",
            expr: "Perspicacious", prompt: "Perspicacious", summary: "astute, discerning, insightful",
            correct: ["astute", "discerning", "insightful"], distractors: ["obtuse", "naive"],
            note: wLoc("Astute, discerning, and insightful describe keen mental judgment.", "Wszystkie trzy oznaczają przenikliwy, bystry.", "Scharfsinnig, urteilsfähig und klug sind Synonyme.", "Astuto, perspicaz y sagaz son sinónimos.", "Astucieux, perspicace et avisé sont synonymes.", "כולן מתארות חדות מחשבה והבנה עמוקה.")),
        wSingle("g03", .godlike, .synonym, "prompt_word_synonym",
            expr: "Quixotic", prompt: "Quixotic", correct: "idealistic", distractors: ["pragmatic", "cynical", "sordid"],
            note: wLoc("From Don Quixote: nobly but unrealistically idealistic.", "Od Don Kichota: romantycznie, nierealistycznie idealistyczny.", "Nach Don Quijote: unrealistisch idealistisch.", "De Don Quijote: noble pero poco realista.", "D'après Don Quichotte : idéaliste irréaliste.", "על שם דון קישוט: אידיאליסט לא-מעשי.")),
        wSingle("g04", .godlike, .synonym, "prompt_word_synonym",
            expr: "Laconic", prompt: "Laconic", correct: "terse", distractors: ["garrulous", "verbose", "prolix"],
            note: wLoc("From Laconia (Sparta): using very few words.", "Od Lakonii (Sparty): bardzo zwięzły, oszczędny w słowach.", "Von Lakonien (Sparta): extrem wortkarg.", "De Laconia (Esparta): extremadamente breve.", "De Laconie (Sparte) : très bref.", "מלאקוניה (ספרטה): קצר וחסכני במילים.")),
        wSingle("g05", .godlike, .synonym, "prompt_word_synonym",
            expr: "Fastidious", prompt: "Fastidious", correct: "meticulous", distractors: ["slovenly", "lax", "heedless"],
            note: wLoc("'Fastidious' demands extreme accuracy and cleanliness.", "„Fastidious” oznacza wybredny, niezwykle skrupulatny.", "„Fastidious“ bedeutet übergenau / wählerisch.", "'Fastidious' significa extremadamente exigente.", "« Fastidious » signifie méticuleux / difficile.", "„Fastidious“ פירושו קפדן ובררן מאוד.")),

        wSingle("g06", .godlike, .antonym, "prompt_word_antonym",
            expr: "Magnanimous", prompt: "Magnanimous", correct: "petty", distractors: ["noble", "forgiving", "chivalrous"],
            note: wLoc("'Magnanimous' is generous in spirit; 'petty' is small-minded.", "„Magnanimous” (wielkoduszny) vs „petty” (małostkowy).", "„Magnanimous“ (großmütig) vs. „petty“ (kleinlich).", "'Magnanimous' (magnánimo) vs 'petty' (mezquino).", "« Magnanimous » vs « petty » (mesquin).", "„Magnanimous“ (נדיב רוח) מול „petty“ (קטנוני).")),
        wMulti("g07", .godlike, .antonym, "prompt_word_antonym_multi",
            expr: "Recalcitrant", prompt: "Recalcitrant", summary: "tractable, docile, amenable",
            correct: ["tractable", "docile", "amenable"], distractors: ["obstinate", "defiant"],
            note: wLoc("Tractable, docile, and amenable yield to guidance, opposing 'recalcitrant'.", "„Tractable”, „docile” i „amenable” to przeciwieństwa krnąbrnego.", "Fügsam und lenkbar sind Gegenteile von widerspenstig.", "Dócil y manejable se oponen a recalcitrante.", "Docile et malléable s'opposent à récalcitrant.", "כולן הפכים של „recalcitrant“ (סרבן ועיקש).")),
        wSingle("g08", .godlike, .antonym, "prompt_word_antonym",
            expr: "Pernicious", prompt: "Pernicious", correct: "salutary", distractors: ["deadly", "noxious", "baneful"],
            note: wLoc("'Pernicious' causes gradual harm; 'salutary' promotes health.", "„Pernicious” (zgubny) vs „salutary” (zbawienny).", "„Pernicious“ (verderblich) vs. „salutary“ (heilsam).", "'Pernicious' (pernicioso) vs 'salutary' (saludable).", "« Pernicious » (pernicieux) vs « salutary ».", "„Pernicious“ (הרסני) מול „salutary“ (מועיל/מרפא).")),
        wSingle("g09", .godlike, .antonym, "prompt_word_antonym",
            expr: "Equanimity", prompt: "Equanimity", correct: "agitation", distractors: ["composure", "serenity", "poise"],
            note: wLoc("'Equanimity' is mental steadiness under stress.", "„Equanimity” (równowaga ducha) vs „agitation” (wzburzenie).", "„Equanimity“ (Gleichmut) vs. „agitation“ (Aufregung).", "'Equanimity' (ecuanimidad) vs 'agitation' (agitación).", "« Equanimity » (sérénité) vs « agitation ».", "„Equanimity“ (שלוות נפש) מול „agitation“ (נסערות).")),
        wSingle("g10", .godlike, .antonym, "prompt_word_antonym",
            expr: "Sanguine", prompt: "Sanguine", correct: "despondent", distractors: ["optimistic", "buoyant", "hopeful"],
            note: wLoc("'Sanguine' means cheerfully optimistic; 'despondent' is hopeless.", "„Sanguine” (optymistyczny) vs „despondent” (przygnębiony).", "„Sanguine“ (zuversichtlich) vs. „despondent“ (mutlos).", "'Sanguine' (optimista) vs 'despondent' (abatido).", "« Sanguine » (optimiste) vs « despondent ».", "„Sanguine“ (אופטימי) מול „despondent“ (מיואש).")),

        wSingle("g11", .godlike, .confusable, "prompt_word_confusable",
            expr: "venal / venial", prompt: "The ___ official accepted bribes in exchange for permits.", correct: "venal", distractors: ["venial", "venous", "venerable"],
            note: wLoc("'Venal' = corrupt/bribable; 'venial' = minor and easily forgiven.", "„Venal” = przekupny; „venial” = wybaczalny, lekki.", "„Venal“ = käuflich; „venial“ = verzeihlich.", "'Venal' = corrupto; 'venial' = leve/perdonable.", "« Venal » = corruptible ; « venial » = véniel.", "„Venal“ = מושחת/ניתן לשיחוד; „venial“ = קל לסליחה.")),
        wSingle("g12", .godlike, .confusable, "prompt_word_confusable",
            expr: "tortuous / torturous", prompt: "The ___ mountain road wound through dozens of hairpin turns.", correct: "tortuous", distractors: ["torturous", "tortoise", "torpid"],
            note: wLoc("'Tortuous' = full of twists; 'torturous' = causing agony.", "„Tortuous” = kręty; „torturous” = bolesny jak tortura.", "„Tortuous“ = kurvenreich; „torturous“ = qualvoll.", "'Tortuous' = sinuoso; 'torturous' = tortuoso/doloroso.", "« Tortuous » = sinueux ; « torturous » = atroce.", "„Tortuous“ = מפותל; „torturous“ = מענה/מכאיב.")),
        wSingle("g13", .godlike, .confusable, "prompt_word_confusable",
            expr: "enervate / invigorate", prompt: "Days of oppressive humidity can completely ___ even fit runners.", correct: "enervate", distractors: ["invigorate", "energize", "elevate"],
            note: wLoc("Counterintuitive! 'Enervate' means DRAIN energy, not add it.", "Uwaga! „Enervate” oznacza osłabić, pozbawić energii.", "Achtung: „Enervate“ bedeutet schwächen, nicht stärken!", "¡Ojo! 'Enervate' significa debilitar, no energizar.", "Piège ! « Enervate » signifie affaiblir.", "זהירות: „enervate“ פירושו להתיש, לא להמריץ!")),
        wSingle("g14", .godlike, .confusable, "prompt_word_confusable",
            expr: "apprise / appraise", prompt: "Please ___ the board of any sudden budget changes.", correct: "apprise", distractors: ["appraise", "apologize", "appease"],
            note: wLoc("'Apprise' = inform; 'appraise' = assess financial value.", "„Apprise” = poinformować; „appraise” = wycenić.", "„Apprise“ = informieren; „appraise“ = bewerten.", "'Apprise' = informar; 'appraise' = tasar/evaluar.", "« Apprise » = informer ; « appraise » = évaluer.", "„Apprise“ = ליידע; „appraise“ = להעריך שווי.")),
        wSingle("g15", .godlike, .confusable, "prompt_word_confusable",
            expr: "peremptory / preemptive", prompt: "The admiral dismissed the objection with a ___ wave.", correct: "peremptory", distractors: ["preemptive", "temporary", "repertory"],
            note: wLoc("'Peremptory' = commanding/final; 'preemptive' = done first to prevent.", "„Peremptory” = kategoryczny; „preemptive” = wyprzedzający.", "„Peremptory“ = gebieterisch; „preemptive“ = präventiv.", "'Peremptory' = perentorio; 'preemptive' = preventivo.", "« Peremptory » = péremptoire ; « preemptive » = préventif.", "„Peremptory“ = נחרץ/סופי; „preemptive“ = מקדים.")),
        wSingle("g16", .godlike, .confusable, "prompt_word_confusable",
            expr: "mitigate / militate", prompt: "Strong winds will ___ against launching the weather balloon.", correct: "militate", distractors: ["mitigate", "imitate", "meditate"],
            note: wLoc("'Militate against' = weigh/work against; 'mitigate' = soften harm.", "„Militate against” = działać przeciwko; „mitigate” = łagodzić.", "„Militate against“ = dagegen sprechen; „mitigate“ = mildern.", "'Militate against' = obrar en contra; 'mitigate' = mitigar.", "« Militate against » = jouer contre ; « mitigate » = atténuer.", "„Militate against“ = פועל נגד; „mitigate“ = למתן."))
    ]

    // MARK: - 55. Synonyms, Antonyms & Confusable Words Generator

    func generateWordRelations(level: GameLevel, maxTime: Double) -> Question {
        let pool = wordRelationsPool(for: level)
        let item = pool.randomElement() ?? Self.wordRelationStorage[0]
        return makeWordRelationQuestion(from: item, maxTime: maxTime)
    }

    func makeWordRelationQuestion(from item: WordRelationItem, maxTime: Double) -> Question {
        let subtext = NSLocalizedString(item.subtextKey, comment: "Word relations prompt")

        switch item.mode {
        case .singleChoice(let correct, let distractors):
            let options = makeStringOptions(correct: correct, distractors: distractors.shuffled())
            let correctIdx = options.firstIndex(of: correct) ?? 0
            return Question(
                itemKey: item.key,
                text: item.prompt,
                subtext: subtext,
                options: options,
                correctIndex: correctIdx,
                maxTime: maxTime
            )

        case .multiSelect(let correctOptions, let distractorOptions):
            let minCorrect = max(1, 4 - distractorOptions.count)
            let maxCorrect = min(4, correctOptions.count)
            let validCounts = Array(minCorrect...max(minCorrect, maxCorrect))
            let desiredCorrect = validCounts.randomElement() ?? minCorrect

            let chosenCorrect = Array(correctOptions.shuffled().prefix(desiredCorrect))
            let neededDistractors = 4 - chosenCorrect.count
            let chosenDistractors = Array(distractorOptions.shuffled().prefix(neededDistractors))

            var combined: [(String, Bool)] = chosenCorrect.map { ($0, true) } + chosenDistractors.map { ($0, false) }
            combined.shuffle()

            let options = combined.map(\.0)
            var correctIndices = Set<Int>()
            for (idx, entry) in combined.enumerated() where entry.1 {
                correctIndices.insert(idx)
            }

            return Question(
                itemKey: item.key,
                text: item.prompt,
                subtext: subtext,
                options: options,
                correctIndex: correctIndices.sorted().first ?? 0,
                maxTime: maxTime * 1.25,
                interactionMode: .multiSelect(correctIndices: correctIndices)
            )
        }
    }
}
