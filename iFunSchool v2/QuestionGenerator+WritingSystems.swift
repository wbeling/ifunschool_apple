import Foundation

// MARK: - Languages: World Writing Systems (58)

enum WritingSystemTopic: String, CaseIterable {
    case scriptRecognition
    case letterReading
    case typology
    case scriptHistory

    var names: [String: String] {
        switch self {
        case .scriptRecognition: return ["en": "Script Recognition", "pl": "Rozpoznawanie pisma", "de": "Schrifterkennung", "es": "Reconocer escritura", "fr": "Reconnaître l'écriture", "he": "זיהוי כתב"]
        case .letterReading: return ["en": "Symbols & Letters", "pl": "Litery i znaki", "de": "Buchstaben & Zeichen", "es": "Letras y símbolos", "fr": "Lettres et symboles", "he": "אותיות וסמלים"]
        case .typology: return ["en": "Script Types", "pl": "Typy pisma", "de": "Schrifttypen", "es": "Tipos de escritura", "fr": "Types d'écriture", "he": "סוגי כתב"]
        case .scriptHistory: return ["en": "History & Mechanics", "pl": "Historia i zasady", "de": "Geschichte & Regeln", "es": "Historia y reglas", "fr": "Histoire et règles", "he": "היסטוריה וכללים"]
        }
    }
}

enum WritingSystemMode {
    case singleChoice(correct: [String: String], distractors: [[String: String]])
    case multiSelect(correctOptions: [[String: String]], distractorOptions: [[String: String]])
}

struct WritingSystemItem {
    let key: String
    let expression: [String: String]
    let prompts: [String: String]
    let subtextKey: String
    let summaryAnswer: [String: String]
    let note: [String: String]
    let topic: WritingSystemTopic
    let mode: WritingSystemMode
    let levels: Set<GameLevel>
}

extension QuestionGenerator {

    var allWritingSystemItems: [WritingSystemItem] {
        Self.writingSystemStorage
    }

    func writingSystemByKey(_ key: String) -> WritingSystemItem? {
        Self.writingSystemStorage.first { $0.key == key }
    }

    func writingSystemsPool(for level: GameLevel) -> [WritingSystemItem] {
        Self.writingSystemStorage.filter { $0.levels.contains(level) }
    }

    func localizedWritingTopic(for topic: WritingSystemTopic) -> String {
        let lang = currentPreferredLanguageCode()
        return topic.names[lang] ?? topic.names["en"] ?? topic.rawValue.capitalized
    }

    func localizedWritingExpression(for item: WritingSystemItem) -> String {
        let lang = currentPreferredLanguageCode()
        return item.expression[lang] ?? item.expression["en"] ?? item.key
    }

    func localizedWritingSummary(for item: WritingSystemItem) -> String {
        let lang = currentPreferredLanguageCode()
        return item.summaryAnswer[lang] ?? item.summaryAnswer["en"] ?? ""
    }

    func localizedWritingNote(for item: WritingSystemItem) -> String {
        let lang = currentPreferredLanguageCode()
        return item.note[lang] ?? item.note["en"] ?? ""
    }

    func localizedWritingDetails(for item: WritingSystemItem) -> [String] {
        let ansFmt = NSLocalizedString("script_detail_answer", comment: "Answer: %@")
        let noteFmt = NSLocalizedString("script_detail_note", comment: "Note: %@")
        return [
            String(format: ansFmt, localizedWritingSummary(for: item)),
            String(format: noteFmt, localizedWritingNote(for: item))
        ]
    }

    private static func sLoc(_ en: String, _ pl: String, _ de: String, _ es: String, _ fr: String, _ he: String) -> [String: String] {
        ["en": en, "pl": pl, "de": de, "es": es, "fr": fr, "he": he]
    }

    private static func sAll(_ value: String) -> [String: String] {
        ["en": value, "pl": value, "de": value, "es": value, "fr": value, "he": value]
    }

    /// Unicode First-Strong Isolate so RTL (Arabic, Hebrew) and LTR scripts render cleanly regardless of UI direction.
    private static func fsi(_ value: String) -> String {
        "\u{2068}\(value)\u{2069}"
    }

    // Reusable 6-language script names
    private static let nCyrillic = sLoc("Cyrillic", "Cyrylica", "Kyrillisch", "Cirílico", "Cyrillique", "קירילית")
    private static let nHebrew = sLoc("Hebrew", "Hebrajskie", "Hebräisch", "Hebreo", "Hébreu", "עברית")
    private static let nArabic = sLoc("Arabic", "Arabskie", "Arabisch", "Árabe", "Arabe", "ערבית")
    private static let nHangul = sLoc("Hangul (Korean)", "Hangul (koreańskie)", "Hangul (Koreanisch)", "Hangul (coreano)", "Hangeul (coréen)", "הנגול (קוריאנית)")
    private static let nHiragana = sLoc("Hiragana", "Hiragana", "Hiragana", "Hiragana", "Hiragana", "הירגאנה")
    private static let nKatakana = sLoc("Katakana", "Katakana", "Katakana", "Katakana", "Katakana", "קטקאנה")
    private static let nHanzi = sLoc("Chinese Hanzi", "Chińskie (hanzi)", "Chinesisch (Hanzi)", "Chino (hanzi)", "Chinois (hanzi)", "כתב סיני (האנזי)")
    private static let nDevanagari = sLoc("Devanagari", "Dewanagari", "Devanagari", "Devanagari", "Devanagari", "דוונגארי")
    private static let nGreek = sLoc("Greek", "Greckie", "Griechisch", "Griego", "Grec", "יוונית")
    private static let nThai = sLoc("Thai", "Tajskie", "Thailändisch", "Tailandés", "Thaï", "תאילנדית")
    private static let nGeorgian = sLoc("Georgian", "Gruzińskie", "Georgisch", "Georgiano", "Géorgien", "גאורגית")
    private static let nArmenian = sLoc("Armenian", "Ormiańskie", "Armenisch", "Armenio", "Arménien", "ארמנית")
    private static let nBengali = sLoc("Bengali", "Bengalskie", "Bengalisch", "Bengalí", "Bengali", "בנגלית")
    private static let nTamil = sLoc("Tamil", "Tamilskie", "Tamil", "Tamil", "Tamoul", "טמילית")
    private static let nEthiopic = sLoc("Ethiopic (Ge'ez)", "Etiopskie (gyyz)", "Äthiopisch (Ge'ez)", "Etíope (ge'ez)", "Éthiopien (guèze)", "אתיופית (געז)")
    private static let nGurmukhi = sLoc("Gurmukhi", "Gurmukhi", "Gurmukhi", "Gurmukhi", "Gourmoukhî", "גורמוקי")
    private static let nGujarati = sLoc("Gujarati", "Gudżarati", "Gujarati", "Gujarati", "Gujarati", "גוג'ראטית")
    private static let nTelugu = sLoc("Telugu", "Telugu", "Telugu", "Telugu", "Télougou", "טלוגו")
    private static let nKannada = sLoc("Kannada", "Kannada", "Kannada", "Canarés", "Kannada", "קנאדה")
    private static let nMalayalam = sLoc("Malayalam", "Malajalam", "Malayalam", "Malabar", "Malayalam", "מלאיאלם")
    private static let nSinhala = sLoc("Sinhala", "Syngaleskie", "Singhalesisch", "Cingalés", "Cingalais", "סינהלית")
    private static let nKhmer = sLoc("Khmer", "Khmerskie", "Khmer", "Jemer", "Khmer", "חמרית")
    private static let nMyanmar = sLoc("Myanmar (Burmese)", "Birmańskie", "Birmanisch", "Birmano", "Birman", "בורמזית")
    private static let nTibetan = sLoc("Tibetan", "Tybetańskie", "Tibetisch", "Tibetano", "Tibétain", "טיבטית")
    private static let nLao = sLoc("Lao", "Laotańskie", "Laotisch", "Lao", "Lao", "לאית")
    private static let nCherokee = sLoc("Cherokee", "Czirokeskie", "Cherokee", "Cheroqui", "Cherokee", "צ'רוקי")
    private static let nCanadian = sLoc("Canadian Syllabics", "Kanadyjskie sylabiczne", "Kanadische Silbenschrift", "Silabario canadiense", "Syllabaire canadien", "כתב הברתי קנדי")

    private static func scSingle(
        _ id: String,
        _ levels: Set<GameLevel>,
        _ topic: WritingSystemTopic,
        _ subtextKey: String,
        expr: [String: String],
        prompt: [String: String],
        correct: [String: String],
        distractors: [[String: String]],
        note: [String: String]
    ) -> WritingSystemItem {
        WritingSystemItem(
            key: "script_\(id)",
            expression: expr,
            prompts: prompt,
            subtextKey: subtextKey,
            summaryAnswer: correct,
            note: note,
            topic: topic,
            mode: .singleChoice(correct: correct, distractors: distractors),
            levels: levels
        )
    }

    private static func scMulti(
        _ id: String,
        _ levels: Set<GameLevel>,
        _ topic: WritingSystemTopic,
        expr: [String: String],
        prompt: [String: String],
        summary: [String: String],
        correct: [[String: String]],
        distractors: [[String: String]],
        note: [String: String]
    ) -> WritingSystemItem {
        WritingSystemItem(
            key: "script_\(id)",
            expression: expr,
            prompts: prompt,
            subtextKey: "prompt_script_multi",
            summaryAnswer: summary,
            note: note,
            topic: topic,
            mode: .multiSelect(correctOptions: correct, distractorOptions: distractors),
            levels: levels
        )
    }

    static let writingSystemStorage: [WritingSystemItem] = [
        // MARK: - Beginner (20 new; b17..b20 overlap +Easy)
        scSingle("b01", [.beginner], .scriptRecognition, "prompt_script_identify",
            expr: sAll(fsi("Привет • Москва")), prompt: sAll(fsi("Привет • Москва")),
            correct: nCyrillic, distractors: [nGreek, nHebrew, nGeorgian],
            note: sLoc("Used for Russian, Ukrainian, Bulgarian, and Serbian.", "Używana m.in. w języku rosyjskim, ukraińskim i bułgarskim.", "Verwendet für Russisch, Ukrainisch und Bulgarisch.", "Usado en ruso, ucraniano y búlgaro.", "Utilisé en russe, ukrainien et bulgare.", "משמש לרוסית, אוקראינית ובולגרית.")),
        scSingle("b02", [.beginner], .scriptRecognition, "prompt_script_identify",
            expr: sAll(fsi("שלום • תודה")), prompt: sAll(fsi("שלום • תודה")),
            correct: nHebrew, distractors: [nArabic, nCyrillic, nGreek],
            note: sLoc("Written right-to-left using 22 square consonant letters.", "Pisane od prawej do lewej, 22 kwadratowe litery.", "Rechts-nach-links mit 22 Konsonantenzeichen.", "Escrito de derecha a izquierda con 22 letras.", "Écrit de droite à gauche avec 22 lettres.", "נכתב מימין לשמאל ב-22 אותיות מרובעות.")),
        scSingle("b03", [.beginner], .scriptRecognition, "prompt_script_identify",
            expr: sAll(fsi("مرحبا • سلام")), prompt: sAll(fsi("مرحبا • سلام")),
            correct: nArabic, distractors: [nHebrew, nDevanagari, nThai],
            note: sLoc("Cursive right-to-left script used for Arabic, Persian, and Urdu.", "Pismo łączone od prawej do lewej (arabski, perski, urdu).", "Kursive Rechts-nach-links-Schrift.", "Escritura cursiva de derecha a izquierda.", "Écriture cursive de droite à gauche.", "כתב מחובר הנכתב מימין לשמאל.")),
        scSingle("b04", [.beginner], .scriptRecognition, "prompt_script_identify",
            expr: sAll(fsi("안녕하세요 • 서울")), prompt: sAll(fsi("안녕하세요 • 서울")),
            correct: nHangul, distractors: [nHanzi, nHiragana, nKatakana],
            note: sLoc("Korean alphabet grouped into crisp square syllable blocks.", "Koreański alfabet składany w kwadratowe bloki sylabowe.", "Koreanische Schrift in quadratischen Silbenblöcken.", "Alfabeto coreano agrupado en bloques silábicos.", "Alphabet coréen regroupé en blocs syllabiques.", "אלפבית קוריאני המסודר בבלוקים מרובעים.")),
        scSingle("b05", [.beginner], .scriptRecognition, "prompt_script_identify",
            expr: sAll(fsi("こんにちは • さくら")), prompt: sAll(fsi("こんにちは • さくら")),
            correct: nHiragana, distractors: [nKatakana, nHanzi, nHangul],
            note: sLoc("Flowing, rounded Japanese syllabary for native words and grammar.", "Zaokrąglony japoński sylabariusz do rodzimych słów.", "Rundliche japanische Silbenschrift für heimische Wörter.", "Silabario japonés curvo para palabras nativas.", "Syllabaire japonais arrondi pour mots natifs.", "כתב הברות יפני מעוגל למילים מקומיות ודקדוק.")),
        scSingle("b06", [.beginner], .scriptRecognition, "prompt_script_identify",
            expr: sAll(fsi("カタカナ • コーヒー")), prompt: sAll(fsi("カタカナ • コーヒー")),
            correct: nKatakana, distractors: [nHiragana, nHanzi, nHangul],
            note: sLoc("Angular Japanese syllabary mainly for loanwords and names.", "Kanciasty japoński sylabariusz do zapożyczeń.", "Kantige japanische Silbenschrift für Fremdwörter.", "Silabario japonés angular para préstamos.", "Syllabaire japonais anguleux pour emprunts.", "כתב הברות יפני זוויתי בעיקר למילים זרות.")),
        scSingle("b07", [.beginner], .scriptRecognition, "prompt_script_identify",
            expr: sAll(fsi("你好 • 北京")), prompt: sAll(fsi("你好 • 北京")),
            correct: nHanzi, distractors: [nHangul, nHiragana, nKatakana],
            note: sLoc("Logographic characters representing words and morphemes.", "Chińskie znaki logograficzne oznaczające pojęcia i sylaby.", "Logografische Schriftzeichen für Bedeutungen.", "Caracteres logográficos que representan morfemas.", "Caractères logographiques représentant des sens.", "סימנים לוגוגרפיים המייצגים מילים ומשמעויות.")),
        scSingle("b08", [.beginner], .scriptRecognition, "prompt_script_identify",
            expr: sAll(fsi("नमस्ते • भारत")), prompt: sAll(fsi("नमस्ते • भारत")),
            correct: nDevanagari, distractors: [nThai, nArabic, nHebrew],
            note: sLoc("Used for Hindi, Marathi, Nepali, and Sanskrit with a top bar.", "Używane dla hindi, sanskrytu i nepalskiego (górna kreska).", "Für Hindi, Marathi und Sanskrit mit oberer Linie.", "Usado en hindi y sánscrito con barra superior.", "Utilisé en hindi et sanskrit avec barre haute.", "משמש להינדי וסנסקריט ומתאפיין בקו עליון.")),
        scSingle("b09", [.beginner], .scriptRecognition, "prompt_script_identify",
            expr: sAll(fsi("Ελλάδα • Αθήνα")), prompt: sAll(fsi("Ελλάδα • Αθήνα")),
            correct: nGreek, distractors: [nCyrillic, nArmenian, nGeorgian],
            note: sLoc("Europe's oldest living alphabet, source of math symbols.", "Najstarszy żywy alfabet Europy, źródło symboli matematycznych.", "Ältestes lebendes Alphabet Europas.", "Alfabeto vivo más antiguo de Europa.", "Plus vieil alphabet vivant d'Europe.", "האלפבית החי העתיק באירופה.")),
        scSingle("b10", [.beginner], .scriptRecognition, "prompt_script_identify",
            expr: sAll(fsi("สวัสดี • ไทย")), prompt: sAll(fsi("สวัสดี • ไทย")),
            correct: nThai, distractors: [nDevanagari, nKhmer, nArabic],
            note: sLoc("Looped Southeast Asian script without spaces between words.", "Pętelkowe pismo bez spacji między słowami.", "Geschwungene Schrift ohne Wortabstände.", "Escritura con bucles sin espacios entre palabras.", "Écriture à boucles sans espaces entre mots.", "כתב מעוגל מדרום-מזרח אסיה ללא רווחים בין מילים.")),
        scSingle("b11", [.beginner], .scriptRecognition, "prompt_script_sample",
            expr: nCyrillic, prompt: nCyrillic,
            correct: sAll(fsi("Доброе утро")),
            distractors: [sAll(fsi("Καλημέρα")), sAll(fsi("בוקר טוב")), sAll(fsi("صباح الخير"))],
            note: sLoc("Cyrillic combines Latin-like shapes with letters such as Д, Ж, and Я.", "Cyrylica zawiera m.in. litery Д, Ж oraz Я.", "Kyrillisch enthält Zeichen wie Д, Ж und Я.", "El cirílico incluye letras como Д, Ж y Я.", "Le cyrillique inclut Д, Ж et Я.", "קירילית כוללת אותיות ייחודיות כמו Д, Ж ו-Я.")),
        scSingle("b12", [.beginner], .scriptRecognition, "prompt_script_sample",
            expr: nHebrew, prompt: nHebrew,
            correct: sAll(fsi("בית ספר")),
            distractors: [sAll(fsi("مدرسة")), sAll(fsi("Школа")), sAll(fsi("Σχολείο"))],
            note: sLoc("Modern Hebrew is the official script of Israel.", "Współczesne pismo hebrajskie używane w Izraelu.", "Moderne hebräische Schrift.", "Escritura hebrea moderna.", "Écriture hébraïque moderne.", "הכתב הרשמי של השפה העברית.")),
        scSingle("b13", [.beginner], .scriptRecognition, "prompt_script_sample",
            expr: nArabic, prompt: nArabic,
            correct: sAll(fsi("مدرسة جميلة")),
            distractors: [sAll(fsi("בית ספר")), sAll(fsi("सुंदर स्कूल")), sAll(fsi("美しい学校"))],
            note: sLoc("Arabic letters connect fluidly along a horizontal baseline.", "Litery arabskie łączą się płynnie wzdłuż linii.", "Arabische Buchstaben verbinden sich fließend.", "Las letras árabes se unen de forma fluida.", "Les lettres arabes se lient fluidement.", "אותיות ערביות מתחברות ברצף לאורך קו הבסיס.")),
        scSingle("b14", [.beginner], .scriptRecognition, "prompt_script_sample",
            expr: nHangul, prompt: nHangul,
            correct: sAll(fsi("한국어 공부")),
            distractors: [sAll(fsi("学习中文")), sAll(fsi("日本語")), sAll(fsi("ภาษาไทย"))],
            note: sLoc("Hangul easily stands out thanks to frequent circles (ㅇ) and ovals.", "Hangul łatwo rozpoznać po kółkach (ㅇ).", "Hangul fällt durch häufige Kreise (ㅇ) auf.", "El hangul destaca por sus círculos (ㅇ).", "Le hangeul se reconnaît à ses cercles (ㅇ).", "קל לזהות הנגול בזכות העיגולים הרבים (ㅇ).")),
        scSingle("b15", [.beginner], .scriptRecognition, "prompt_script_sample",
            expr: nDevanagari, prompt: nDevanagari,
            correct: sAll(fsi("अच्छी किताब")),
            distractors: [sAll(fsi("หนังสือดี")), sAll(fsi("كتاب جيد")), sAll(fsi("ספר טוב"))],
            note: sLoc("Letters hang down from a continuous top horizontal line.", "Litery wiszą pod poziomą górną linią.", "Buchstaben hängen an einer oberen Linie.", "Las letras cuelgan de una línea superior.", "Les lettres pendent sous une ligne haute.", "האותיות תלויות מתחת לקו אופקי עליון.")),
        scSingle("b16", [.beginner], .scriptRecognition, "prompt_script_sample",
            expr: nGreek, prompt: nGreek,
            correct: sAll(fsi("Αλφάβητο")),
            distractors: [sAll(fsi("Алфавит")), sAll(fsi("Այբուբեն")), sAll(fsi("ანბანი"))],
            note: sLoc("Letters like Ω, Δ, Ψ, and Θ make Greek immediately recognizable.", "Litery Ω, Δ, Ψ i Θ wyróżniają alfabet grecki.", "Zeichen wie Ω, Δ, Ψ kennzeichnen Griechisch.", "Letras como Ω, Δ, Ψ distinguen el griego.", "Ω, Δ, Ψ distinguent le grec.", "אותיות כמו Ω, Δ ו-Ψ מזהות את הכתב היווני.")),
        // Overlap b17..b20 into Easy
        scSingle("b17", [.beginner, .easy], .scriptRecognition, "prompt_script_sample",
            expr: nHiragana, prompt: nHiragana,
            correct: sAll(fsi("ひらがな")),
            distractors: [sAll(fsi("カタカナ")), sAll(fsi("漢字")), sAll(fsi("한글"))],
            note: sLoc("Hiragana strokes curve softly, unlike crisp Katakana.", "Hiragana ma miękkie, zaokrąglone kształty.", "Hiragana hat weiche, geschwungene Formen.", "Hiragana tiene trazos suaves y curvos.", "Le hiragana a des traits doux et courbes.", "להירגאנה קווים רכים ומעוגלים.")),
        scSingle("b18", [.beginner, .easy], .scriptRecognition, "prompt_script_sample",
            expr: nKatakana, prompt: nKatakana,
            correct: sAll(fsi("テレビ")),
            distractors: [sAll(fsi("てれび")), sAll(fsi("电视")), sAll(fsi("텔레비전"))],
            note: sLoc("Katakana favors sharp straight angles, often used for foreign words.", "Katakana ma ostre kąty i służy do słów obcych.", "Katakana nutzt scharfe, gerade Striche.", "Katakana usa ángulos rectos y agudos.", "Le katakana privilégie les traits droits.", "לקטקאנה קווים חדים וזוויתיים.")),
        scMulti("b19", [.beginner, .easy], .typology,
            expr: sLoc("RTL Scripts", "Pismo od prawej do lewej", "Rechts-nach-links", "Derecha a izquierda", "Droite à gauche", "כתיבה מימין לשמאל"),
            prompt: sLoc("Select scripts written right-to-left:", "Wybierz pisma czytane od prawej do lewej:", "Wähle Rechts-nach-links-Schriften:", "Selecciona escrituras de derecha a izquierda:", "Sélectionnez les écritures de droite à gauche :", "בחרו כתבים הנקראים מימין לשמאל:"),
            summary: sLoc("Arabic, Hebrew", "Arabskie, Hebrajskie", "Arabisch, Hebräisch", "Árabe, Hebreo", "Arabe, Hébreu", "ערבית, עברית"),
            correct: [nArabic, nHebrew],
            distractors: [nCyrillic, nGreek, nHangul],
            note: sLoc("Both Arabic and Hebrew flow from right to left across the page.", "Arabskie i hebrajskie pisze się od prawej do lewej.", "Arabisch und Hebräisch laufen von rechts nach links.", "Árabe y hebreo se escriben de derecha a izquierda.", "Arabe et hébreu vont de droite à gauche.", "גם ערבית וגם עברית נכתבות מימין לשמאל.")),
        scMulti("b20", [.beginner, .easy], .scriptRecognition,
            expr: sLoc("Japanese Scripts", "Pisma japońskie", "Japanische Schriften", "Escrituras japonesas", "Écritures japonaises", "כתבים יפניים"),
            prompt: sLoc("Select the phonetic syllabaries of Japan:", "Wybierz sylabariusze języka japońskiego:", "Wähle die japanischen Silbenschriften:", "Selecciona los silabarios de Japón:", "Sélectionnez les syllabaires japonais :", "בחרו את כתבי ההברות של יפן:"),
            summary: sLoc("Hiragana, Katakana", "Hiragana, Katakana", "Hiragana, Katakana", "Hiragana, Katakana", "Hiragana, Katakana", "הירגאנה, קטקאנה"),
            correct: [nHiragana, nKatakana],
            distractors: [nHangul, nThai, nBengali],
            note: sLoc("Japan pairs Hiragana and Katakana with borrowed Hanzi (Kanji).", "Japonia łączy hiraganę i katakanę z kanji.", "Japan nutzt Hiragana, Katakana und Kanji.", "Japón combina hiragana, katakana y kanji.", "Le Japon combine hiragana, katakana et kanji.", "יפן משלבת הירגאנה, קטקאנה וקאנג'י.")),

        // MARK: - Easy (16 new; e13..e16 overlap +Medium)
        scSingle("e01", [.easy], .scriptRecognition, "prompt_script_identify",
            expr: sAll(fsi("ありがとう")), prompt: sAll(fsi("ありがとう")),
            correct: nHiragana, distractors: [nKatakana, nHanzi, nHangul],
            note: sLoc("Japanese 'arigatō' (thank you) written in curved Hiragana.", "Japońskie „arigatō” (dziękuję) w hiraganie.", "Japanisch „arigatō“ in Hiragana.", "'Arigatō' (gracias) escrito en hiragana.", "« Arigatō » (merci) en hiragana.", "המילה היפנית „אריגאטו“ (תודה) בהירגאנה.")),
        scSingle("e02", [.easy], .scriptRecognition, "prompt_script_identify",
            expr: sAll(fsi("コンピュータ")), prompt: sAll(fsi("コンピュータ")),
            correct: nKatakana, distractors: [nHiragana, nHanzi, nHangul],
            note: sLoc("Loanword 'computer' written in sharp Katakana.", "Zapożyczenie „komputer” zapisane w katakanie.", "Fremdwort „Computer“ in Katakana.", "Préstamo 'computer' escrito en katakana.", "Mot d'emprunt « computer » en katakana.", "המילה הזרה „קומפיוטר“ (מחשב) בקטקאנה.")),
        scSingle("e03", [.easy], .scriptRecognition, "prompt_script_identify",
            expr: sAll(fsi("Спасибо • Киев")), prompt: sAll(fsi("Спасибо • Киев")),
            correct: nCyrillic, distractors: [nGreek, nArmenian, nGeorgian],
            note: sLoc("Distinctive letters like б, и, and и distinguish Cyrillic from Greek.", "Litery б i и odróżniają cyrylicę od greki.", "Zeichen wie б und и trennen Kyrillisch von Griechisch.", "Letras como б e и distinguen el cirílico.", "б et и distinguent cyrillique et grec.", "האותיות б ו-и מבדילות קירילית מיוונית.")),
        scSingle("e04", [.easy], .scriptRecognition, "prompt_script_identify",
            expr: sAll(fsi("Ευχαριστώ • Ψυχή")), prompt: sAll(fsi("Ευχαριστώ • Ψυχή")),
            correct: nGreek, distractors: [nCyrillic, nArmenian, nGeorgian],
            note: sLoc("Greek 'thank you' and 'soul' featuring ω and Ψ.", "Greckie słowa z literami ω i Ψ.", "Griechische Wörter mit ω und Ψ.", "Palabras griegas con ω y Ψ.", "Mots grecs avec ω et Ψ.", "מילים ביוונית עם האותיות ω ו-Ψ.")),
        scSingle("e05", [.easy], .scriptRecognition, "prompt_script_identify",
            expr: sAll(fsi("القاهرة • كتاب")), prompt: sAll(fsi("القاهرة • كتاب")),
            correct: nArabic, distractors: [nHebrew, nThai, nDevanagari],
            note: sLoc("Arabic 'Cairo' and 'book' with connected dotted letterforms.", "Arabskie „Kair” i „książka” z łączonymi literami.", "Arabisch „Kairo“ und „Buch“.", "'El Cairo' y 'libro' en árabe.", "« Le Caire » et « livre » en arabe.", "„קהיר“ ו„ספר“ בכתב ערבי מחובר.")),
        scSingle("e06", [.easy], .scriptRecognition, "prompt_script_identify",
            expr: sAll(fsi("ירושלים • ספר")), prompt: sAll(fsi("ירושלים • ספר")),
            correct: nHebrew, distractors: [nArabic, nGreek, nCyrillic],
            note: sLoc("Hebrew letters stand separate rather than joining cursively.", "Litery hebrajskie nie łączą się w kursywie.", "Hebräische Buchstaben stehen getrennt.", "Las letras hebreas no se unen.", "Les lettres hébraïques restent séparées.", "אותיות עבריות אינן מתחברות זו לזו.")),
        scSingle("e07", [.easy], .scriptRecognition, "prompt_script_identify",
            expr: sAll(fsi("தமிழ் • சென்னை")), prompt: sAll(fsi("தமிழ் • சென்னை")),
            correct: nTamil, distractors: [nDevanagari, nBengali, nThai],
            note: sLoc("Southern Indian script with swirling loops and no top bar.", "Pismo z południa Indii o zawijasowych pętlach.", "Südindische Schrift mit runden Schleifen.", "Escritura del sur de India sin barra superior.", "Écriture du sud de l'Inde à boucles.", "כתב דרום-הודי בעל לולאות מעוגלות ללא קו עליון.")),
        scSingle("e08", [.easy], .scriptRecognition, "prompt_script_sample",
            expr: nGeorgian, prompt: nGeorgian,
            correct: sAll(fsi("საქართველო")),
            distractors: [sAll(fsi("Հայաստան")), sAll(fsi("Ελλάδα")), sAll(fsi("Москва"))],
            note: sLoc("Georgian Mkhedruli flows in smooth, rounded unicameral curves.", "Gruzińskie pismo ma płynne, równe zaokrąglenia.", "Georgisch hat runde, geschmeidige Kurven.", "El georgiano destaca por sus curvas fluidas.", "Le géorgien a des courbes régulières.", "הכתב הגאורגי מתאפיין בעקומות עגולות וחלקות.")),
        scSingle("e09", [.easy], .scriptRecognition, "prompt_script_sample",
            expr: nArmenian, prompt: nArmenian,
            correct: sAll(fsi("Հայաստան")),
            distractors: [sAll(fsi("საქართველო")), sAll(fsi("Ελλάδα")), sAll(fsi("ישראל"))],
            note: sLoc("Created by Mesrop Mashtots around 405 CE with tall arches.", "Stworzone ok. 405 r. przez Mesropa Masztoca.", "Um 405 n. Chr. von Mesrop Maschtoz erschaffen.", "Creado hacia el 405 d. C. por Mesrop Mashtots.", "Créé vers 405 par Mesrop Machtots.", "נוצר בסביבות שנת 405 לספירה על ידי מסרופ משטוץ.")),
        scSingle("e10", [.easy], .scriptRecognition, "prompt_script_sample",
            expr: nThai, prompt: nThai,
            correct: sAll(fsi("กรุงเทพมหานคร")),
            distractors: [sAll(fsi("नमस्ते")), sAll(fsi("한국어")), sAll(fsi("বাংলা"))],
            note: sLoc("Tiny round loop-heads mark the start of most Thai consonants.", "Małe pętelki oznaczają początek większości liter tajskich.", "Kleine Kreisköpfe prägen thailändische Konsonanten.", "Pequeños bucles marcan consonantes tailandesas.", "Des boucles marquent les consonnes thaïes.", "לולאות קטנות מסמנות את רוב העיצורים התאילנדיים.")),
        scMulti("e11", [.easy], .scriptRecognition,
            expr: sLoc("East Asian Scripts", "Pisma Azji Wschodniej", "Ostasiatische Schriften", "Asia Oriental", "Asie de l'Est", "כתבי מזרח אסיה"),
            prompt: sLoc("Select scripts native to East Asia:", "Wybierz pisma pochodzące z Azji Wschodniej:", "Wähle Schriften Ostasiens:", "Selecciona escrituras de Asia Oriental:", "Sélectionnez les écritures d'Asie de l'Est :", "בחרו כתבים שמקורם במזרח אסיה:"),
            summary: sLoc("Hangul, Hiragana, Katakana, Hanzi", "Hangul, Hiragana, Katakana, Hanzi", "Hangul, Hiragana, Katakana, Hanzi", "Hangul, Hiragana, Katakana, Hanzi", "Hangeul, Hiragana, Katakana, Hanzi", "הנגול, הירגאנה, קטקאנה, האנזי"),
            correct: [nHangul, nHiragana, nKatakana, nHanzi],
            distractors: [nArabic, nCyrillic],
            note: sLoc("Korea, Japan, and China form the core East Asian script sphere.", "Korea, Japonia i Chiny tworzą krąg wschodnioazjatycki.", "Korea, Japan und China.", "Corea, Japón y China.", "Corée, Japon et Chine.", "קוריאה, יפן וסין הן מרכז הכתב המזרח-אסייתי.")),
        scMulti("e12", [.easy], .typology,
            expr: sLoc("Top-Bar Scripts", "Pisma z górną belką", "Schriften mit Oberlinie", "Barra superior", "Barre supérieure", "כתבים עם קו עליון"),
            prompt: sLoc("Select Indic scripts joined by a top horizontal bar:", "Wybierz indyjskie pisma z poziomą linią górną:", "Wähle indische Schriften mit waagerechter Oberlinie:", "Selecciona escrituras índicas con barra superior:", "Sélectionnez les écritures indiennes à barre haute :", "בחרו כתבים הודיים בעלי קו אופקי עליון:"),
            summary: sLoc("Devanagari, Bengali, Gurmukhi", "Dewanagari, Bengalskie, Gurmukhi", "Devanagari, Bengalisch, Gurmukhi", "Devanagari, Bengalí, Gurmukhi", "Devanagari, Bengali, Gourmoukhî", "דוונגארי, בנגלית, גורמוקי"),
            correct: [nDevanagari, nBengali, nGurmukhi],
            distractors: [nGujarati, nTamil],
            note: sLoc("Gujarati and Tamil omit the connecting headline bar.", "Gudżarati i tamilskie nie mają ciągłej górnej belki.", "Gujarati und Tamil verzichten auf die Oberlinie.", "Gujarati y tamil omiten la barra superior.", "Gujarati et tamoul n'ont pas de barre continue.", "גוג'ראטית וטמילית משמיטות את הקו העליון.")),
        // Overlap e13..e16 into Medium
        scSingle("e13", [.easy, .medium], .scriptRecognition, "prompt_script_identify",
            expr: sAll(fsi("გამარჯობა • თბილისი")), prompt: sAll(fsi("გამარჯობა • თბილისი")),
            correct: nGeorgian, distractors: [nArmenian, nGreek, nCyrillic],
            note: sLoc("Official script of Georgia in the Caucasus, with rounded stems.", "Oficjalne pismo Gruzji na Kaukazie.", "Amtsschrift Georgiens im Kaukasus.", "Escritura oficial de Georgia en el Cáucaso.", "Écriture officielle de la Géorgie.", "הכתב הרשמי של גאורגיה בקווקז.")),
        scSingle("e14", [.easy, .medium], .scriptRecognition, "prompt_script_identify",
            expr: sAll(fsi("Բարև • Երևան")), prompt: sAll(fsi("Բարև • Երևան")),
            correct: nArmenian, distractors: [nGeorgian, nGreek, nCyrillic],
            note: sLoc("Distinctive arched alphabet used for the Armenian language.", "Charakterystyczny alfabet języka ormiańskiego.", "Bogenförmiges Alphabet des Armenischen.", "Alfabeto arqueado propio del armenio.", "Alphabet en arches propre à l'arménien.", "אלפבית קשתי ייחודי לשפה הארמנית.")),
        scSingle("e15", [.easy, .medium], .scriptRecognition, "prompt_script_identify",
            expr: sAll(fsi("বাংলা • ঢাকা")), prompt: sAll(fsi("বাংলা • ঢাকা")),
            correct: nBengali, distractors: [nDevanagari, nGurmukhi, nGujarati],
            note: sLoc("Used in Bangladesh and West Bengal; triangular loops under a bar.", "Używane w Bangladeszu i Bengalu Zachodnim.", "Verwendet in Bangladesch und Westbengalen.", "Usado en Bangladés y Bengala Occidental.", "Utilisé au Bangladesh et au Bengale.", "משמש בבנגלדש ובמערב בנגל.")),
        scSingle("e16", [.easy, .medium], .scriptRecognition, "prompt_script_identify",
            expr: sAll(fsi("ሰላም • አዲስ አበባ")), prompt: sAll(fsi("ሰላም • አዲስ አበባ")),
            correct: nEthiopic, distractors: [nArmenian, nGeorgian, nArabic],
            note: sLoc("Used for Amharic and Tigrinya across Ethiopia and Eritrea.", "Używane m.in. w języku amharskim w Etiopii.", "Für Amharisch und Tigrinya in Äthiopien.", "Usado en amhárico y tigriña en Etiopía.", "Utilisé pour l'amharique en Éthiopie.", "משמש לאמהרית וטיגרינית באתיופיה ואריתריאה.")),

        // MARK: - Medium (16 new; m13..m16 overlap +Hard)
        scSingle("m01", [.medium], .scriptRecognition, "prompt_script_identify",
            expr: sAll(fsi("ਪੰਜਾਬੀ • ਅੰਮ੍ਰਿਤਸਰ")), prompt: sAll(fsi("ਪੰਜਾਬੀ • ਅੰਮ੍ਰਿਤਸਰ")),
            correct: nGurmukhi, distractors: [nDevanagari, nBengali, nGujarati],
            note: sLoc("Primary script for Punjabi in India, featuring rounded tops under a bar.", "Główne pismo języka pendżabskiego w Indiach.", "Schrift für Panjabi in Indien.", "Escritura principal del punyabí en India.", "Écriture du pendjabi en Inde.", "הכתב העיקרי לפנג'אבי בהודו.")),
        scSingle("m02", [.medium], .scriptRecognition, "prompt_script_identify",
            expr: sAll(fsi("ગુજરાતી • અમદાવાદ")), prompt: sAll(fsi("ગુજરાતી • અમદાવાદ")),
            correct: nGujarati, distractors: [nDevanagari, nGurmukhi, nBengali],
            note: sLoc("Closely related to Devanagari but noticeably omits the top bar.", "Pokrewne dewanagari, ale bez poziomej górnej kreski.", "Ähnlich wie Devanagari, jedoch ohne Oberlinie.", "Similar al devanagari, pero sin barra superior.", "Proche du devanagari mais sans barre haute.", "דומה לדוונגארי אך ללא הקו האופקי העליון.")),
        scSingle("m03", [.medium], .scriptRecognition, "prompt_script_identify",
            expr: sAll(fsi("తెలుగు • హైదరాబాద్")), prompt: sAll(fsi("తెలుగు • హైదరాబాద్")),
            correct: nTelugu, distractors: [nKannada, nTamil, nMalayalam],
            note: sLoc("Rounded South Indian script with checkmark-like top strokes.", "Zaokrąglone pismo z południowych Indii.", "Runde südindische Schrift mit Häkchen oben.", "Escritura redondeada del sur de India.", "Écriture arrondie du sud de l'Inde.", "כתב דרום-הודי מעוגל עם סימני וי קטנים למעלה.")),
        scSingle("m04", [.medium], .scriptRecognition, "prompt_script_identify",
            expr: sAll(fsi("ಕನ್ನಡ • ಬೆಂಗಳೂರು")), prompt: sAll(fsi("ಕನ್ನಡ • ಬೆಂಗಳೂರು")),
            correct: nKannada, distractors: [nTelugu, nMalayalam, nSinhala],
            note: sLoc("Sister script to Telugu spoken in Karnataka (Bengaluru).", "Siostrzane pismo telugu używane w Karnatace.", "Schwesterschrift von Telugu in Karnataka.", "Hermana del telugu, usada en Karnataka.", "Sœur du télougou parlée au Karnataka.", "כתב אחות לטלוגו המדובר בקרנטקה.")),
        scSingle("m05", [.medium], .scriptRecognition, "prompt_script_identify",
            expr: sAll(fsi("മലയാളം • കൊച്ചി")), prompt: sAll(fsi("മലയാളം • കൊച്ചി")),
            correct: nMalayalam, distractors: [nTamil, nSinhala, nKannada],
            note: sLoc("Curvy dense script of Kerala with prominent double loops.", "Gęsto kręcone pismo ze stanu Kerala.", "Dichte runde Schrift aus Kerala.", "Escritura muy curva de Kerala.", "Écriture très bouclée du Kerala.", "כתב עתיר לולאות עגולות מקראלה.")),
        scSingle("m06", [.medium], .scriptRecognition, "prompt_script_identify",
            expr: sAll(fsi("සිංහල • කොළඹ")), prompt: sAll(fsi("සිංහල • කොළඹ")),
            correct: nSinhala, distractors: [nMalayalam, nTamil, nTelugu],
            note: sLoc("Bubble-shaped circular script used on the island of Sri Lanka.", "Bąbelkowate, okrągłe pismo Sri Lanki.", "Runde blasenartige Schrift Sri Lankas.", "Escritura circular propia de Sri Lanka.", "Écriture circulaire du Sri Lanka.", "כתב בועתי מעוגל מסרי לנקה.")),
        scSingle("m07", [.medium], .scriptRecognition, "prompt_script_identify",
            expr: sAll(fsi("မြန်မာ • ရန်ကုန်")), prompt: sAll(fsi("မြန်မာ • ရန်ကုန်")),
            correct: nMyanmar, distractors: [nThai, nKhmer, nSinhala],
            note: sLoc("Built almost entirely from neat circles, once scratched on palm leaves.", "Zbudowane niemal z samych kółek (liście palmowe).", "Fast vollständig aus runden Kreisen gebildet.", "Compuesta casi por círculos completos.", "Composée de cercles presque parfaits.", "בנוי כמעט כולו מעיגולים מדויקים.")),
        scSingle("m08", [.medium], .scriptRecognition, "prompt_script_identify",
            expr: sAll(fsi("ພາສາລາວ • ວຽງຈັນ")), prompt: sAll(fsi("ພາສາລາວ • ວຽງຈັນ")),
            correct: nLao, distractors: [nThai, nKhmer, nMyanmar],
            note: sLoc("Close cousin of Thai with softer, wider, more minimal curves.", "Bliski krewny pisma tajskiego o szerszych łukach.", "Enger Verwandter des Thai mit weicheren Kurven.", "Pariente del tailandés con curvas más suaves.", "Proche du thaï aux courbes plus douces.", "קרוב משפחה של התאילנדית עם קווים רכים ורחבים יותר.")),
        scMulti("m09", [.medium], .scriptRecognition,
            expr: sLoc("Indic Scripts", "Pisma indyjskie", "Indische Schriften", "Escrituras índicas", "Écritures indiennes", "כתבי תת-היבשת ההודית"),
            prompt: sLoc("Select scripts from the Indian subcontinent:", "Wybierz pisma subkontynentu indyjskiego:", "Wähle Schriften des indischen Subkontinents:", "Selecciona escrituras del subcontinente indio:", "Sélectionnez les écritures d'Inde :", "בחרו כתבים מתת-היבשת ההודית:"),
            summary: sLoc("Devanagari, Bengali, Tamil, Gujarati", "Dewanagari, Bengalskie, Tamilskie, Gudżarati", "Devanagari, Bengalisch, Tamil, Gujarati", "Devanagari, Bengalí, Tamil, Gujarati", "Devanagari, Bengali, Tamoul, Gujarati", "דוונגארי, בנגלית, טמילית, גוג'ראטית"),
            correct: [nDevanagari, nBengali, nTamil, nGujarati],
            distractors: [nThai, nKhmer],
            note: sLoc("All descend from the ancient Brahmi script of India.", "Wszystkie wywodzą się ze starożytnego pisma brahmi.", "Alle stammen von der alten Brahmi-Schrift ab.", "Todas derivan de la antigua escritura brahmi.", "Toutes dérivent de l'ancien brahmi.", "כולם צאצאים של כתב הבראהמי העתיק.")),
        scMulti("m10", [.medium], .scriptRecognition,
            expr: sLoc("SE Asian Scripts", "Pisma Azji Płd.-Wsch.", "Südostasien-Schriften", "Sudeste Asiático", "Asie du Sud-Est", "כתבי דרום-מזרח אסיה"),
            prompt: sLoc("Select scripts native to Southeast Asia:", "Wybierz pisma Azji Południowo-Wschodniej:", "Wähle Schriften Südostasiens:", "Selecciona escrituras del Sudeste Asiático:", "Sélectionnez les écritures d'Asie du Sud-Est :", "בחרו כתבים מדרום-מזרח אסיה:"),
            summary: sLoc("Thai, Khmer, Myanmar, Lao", "Tajskie, Khmerskie, Birmańskie, Laotańskie", "Thai, Khmer, Birmanisch, Laotisch", "Thai, Jemer, Birmano, Lao", "Thaï, Khmer, Birman, Lao", "תאילנדית, חמרית, בורמזית, לאית"),
            correct: [nThai, nKhmer, nMyanmar, nLao],
            distractors: [nTibetan, nEthiopic],
            note: sLoc("Each adapts Indic abugida rules to local tonal or vowel systems.", "Każde dostosowało abugidę do lokalnych samogłosek.", "Alle passen das Abugida-Prinzip an.", "Adaptan el principio abugida local.", "Elles adaptent le modèle abugida.", "כל אחד התאים את מערכת האבוגידה לשפה המקומית.")),
        scMulti("m11", [.medium], .typology,
            expr: sLoc("True Alphabets", "Prawdziwe alfabety", "Echte Alphabete", "Alfabetos verdaderos", "Vrais alphabets", "אלפביתים אמיתיים"),
            prompt: sLoc("Select true alphabets writing vowels & consonants equally:", "Wybierz pełne alfabety (samogłoski i spółgłoski):", "Wähle echte Alphabete mit gleichrangigen Vokalen:", "Selecciona alfabetos completos:", "Sélectionnez les vrais alphabets :", "בחרו אלפביתים מלאים (עיצורים ותנועות יחד):"),
            summary: sLoc("Greek, Cyrillic, Georgian, Armenian", "Greckie, Cyrylica, Gruzińskie, Ormiańskie", "Griechisch, Kyrillisch, Georgisch, Armenisch", "Griego, Cirílico, Georgiano, Armenio", "Grec, Cyrillique, Géorgien, Arménien", "יוונית, קירילית, גאורגית, ארמנית"),
            correct: [nGreek, nCyrillic, nGeorgian, nArmenian],
            distractors: [nArabic, nHebrew],
            note: sLoc("Unlike abjads (Arabic/Hebrew), true alphabets explicitly write vowels.", "W przeciwieństwie do abdżadów zapisują wszystkie samogłoski.", "Im Gegensatz zu Abjads werden Vokale ausgeschrieben.", "A diferencia de los abyads, escriben todas las vocales.", "Contrairement aux abjads, les voyelles sont écrites.", "בניגוד לאבג'ד, אלפבית מלא כותב גם תנועות.")),
        scSingle("m12", [.medium], .scriptRecognition, "prompt_script_sample",
            expr: nLao, prompt: nLao,
            correct: sAll(fsi("ສະບາຍດີ")),
            distractors: [sAll(fsi("สวัสดี")), sAll(fsi("សួស្តី")), sAll(fsi("မင်္ဂလာပါ"))],
            note: sLoc("Lao 'sabaidi' (hello) looks slightly rounder than Thai 'sawatdi'.", "Laotańskie „sabaidi” jest nieco bardziej okrągłe od tajskiego.", "Laotisches „sabaidi“ wirkt runder als Thai.", "Lao 'sabaidi' es más redondeado que el tailandés.", "Le lao est plus arrondi que le thaï.", "לאית נראית עגולה ופתוחה יותר מתאילנדית.")),
        // Overlap m13..m16 into Hard
        scSingle("m13", [.medium, .hard], .scriptRecognition, "prompt_script_identify",
            expr: sAll(fsi("ភាសាខ្មែរ • ភ្នំពេញ")), prompt: sAll(fsi("ភាសាខ្មែរ • ភ្នំពេញ")),
            correct: nKhmer, distractors: [nThai, nLao, nMyanmar],
            note: sLoc("Official script of Cambodia, famous for ornate pointed tops.", "Pismo Kambodży z ozdobnymi „czubkami” nad literami.", "Schrift Kambodschas mit spitzen Bögen.", "Escritura de Camboya con crestas ornamentales.", "Écriture du Cambodge aux crêtes ornées.", "כתב קמבודיה בעל כיפות מעוטרות.")),
        scSingle("m14", [.medium, .hard], .scriptRecognition, "prompt_script_identify",
            expr: sAll(fsi("བོད་ཡིག • ལྷ་ས")), prompt: sAll(fsi("བོད་ཡིག • ལྷ་ས")),
            correct: nTibetan, distractors: [nDevanagari, nBengali, nKhmer],
            note: sLoc("Vertical consonant stacks topped with crisp sweeping headstrokes.", "Pionowe stosy liter z wyraźną górną kreską.", "Vertikale Konsonantenstapel mit klarem Kopfstrich.", "Pilas verticales de consonantes.", "Empilements verticaux de consonnes.", "ערימות עיצורים אנכיות עם קו ראש בולט.")),
        scSingle("m15", [.medium, .hard], .scriptRecognition, "prompt_script_identify",
            expr: sAll(fsi("ᏣᎳᎩ • ᎣᏏᏲ")), prompt: sAll(fsi("ᏣᎳᎩ • ᎣᏏᏲ")),
            correct: nCherokee, distractors: [nGreek, nCyrillic, nCanadian],
            note: sLoc("Syllabary inspired by Latin shapes but given wholly different sounds.", "Sylabariusz inspirowany kształtem liter łacińskich.", "Silbenschrift mit lateinisch anmutenden Formen.", "Silabario inspirado en formas latinas.", "Syllabaire inspiré des formes latines.", "כתב הברות שצורתו שאובה מלטינית אך צליליו שונים.")),
        scSingle("m16", [.medium, .hard], .scriptRecognition, "prompt_script_identify",
            expr: sAll(fsi("ᐃᓄᒃᑎᑐᑦ • ᑲᓇᑕ")), prompt: sAll(fsi("ᐃᓄᒃᑎᑐᑦ • ᑲᓇᑕ")),
            correct: nCanadian, distractors: [nCherokee, nGreek, nHebrew],
            note: sLoc("Geometric triangles and arcs used for Inuktitut, Cree, and Ojibwe.", "Geometryczne trójkąty używane m.in. w języku inuktitut.", "Geometrische Zeichen für Inuktitut und Cree.", "Signos geométricos usados en inuktitut.", "Symboles géométriques pour l'inuktitut.", "משולשים וקשתות גאומטריים לשפת אינוקטיטוט וקרי.")),

        // MARK: - Hard (16 new; h13..h16 overlap +Ultimate)
        scSingle("h01", [.hard], .scriptRecognition, "prompt_script_identify",
            expr: sAll(fsi("స్వాగతం • పుస్తకం")), prompt: sAll(fsi("స్వాగతం • పుస్తకం")),
            correct: nTelugu, distractors: [nKannada, nMalayalam, nTamil],
            note: sLoc("Notice Telugu's sharp floating checkmark tick above letters.", "Telugu ma charakterystyczny „ptaszek” nad literami.", "Telugu trägt ein scharfes Häkchen oben.", "El telugu lleva una pequeña marca superior.", "Le télougou a un coche en haut.", "בטלוגו מופיע סימן וי קטן וחד מעל האות.")),
        scSingle("h02", [.hard], .scriptRecognition, "prompt_script_identify",
            expr: sAll(fsi("ನಮಸ್ಕಾರ • ಪುಸ್ತಕ")), prompt: sAll(fsi("ನಮಸ್ಕಾರ • ಪುಸ್ತಕ")),
            correct: nKannada, distractors: [nTelugu, nMalayalam, nSinhala],
            note: sLoc("Kannada features a horizontal eyebrow cap with a curling tail.", "Kannada ma poziomą kreskę z zawijasem na górze.", "Kannada zeigt einen waagerechten Kamm oben.", "El canarés tiene un remate horizontal.", "Le kannada a une barre courbe.", "לקנאדה גג אופקי עם קצה מסולסל.")),
        scSingle("h03", [.hard], .scriptRecognition, "prompt_script_identify",
            expr: sAll(fsi("નમસ્તે • પુસ્તક")), prompt: sAll(fsi("નમસ્તે • પુસ્તક")),
            correct: nGujarati, distractors: [nDevanagari, nGurmukhi, nBengali],
            note: sLoc("Unlike Devanagari, Gujarati words hang without a top line.", "W odróżnieniu od dewanagari nie ma górnej belki.", "Im Gegensatz zu Devanagari ohne Dachlinie.", "Sin la línea superior del devanagari.", "Sans la barre supérieure du devanagari.", "חסר את הקו העליון האופייני לדוונגארי.")),
        scSingle("h04", [.hard], .scriptRecognition, "prompt_script_identify",
            expr: sAll(fsi("ආයුබෝවන් • පොත")), prompt: sAll(fsi("ආයුබෝවන් • පොත")),
            correct: nSinhala, distractors: [nMalayalam, nKannada, nMyanmar],
            note: sLoc("Sinhala keeps sweeping circular curls distinct from Malayalam.", "Syngaleskie ma zaokrąglone bąbelki.", "Singhalesisch bleibt blasenförmig rund.", "El cingalés es muy redondeado.", "Le cingalais reste très arrondi.", "סינהלית מתאפיינת בקימורים מעוגלים רחבים.")),
        scSingle("h05", [.hard], .letterReading, "prompt_script_letter",
            expr: sAll(fsi("Д (Cyrillic)")), prompt: sAll(fsi("Д")),
            correct: sAll("D"), distractors: [sAll("A"), sAll("L"), sAll("P")],
            note: sLoc("Cyrillic 'De' sounds like 'D' (e.g., дом = dom, house).", "Cyrylica Д wymawia się jak „D” (дом = dom).", "Kyrillisch Д entspricht „D“.", "Cirílico Д suena como 'D'.", "Le cyrillique Д se prononce « D ».", "האות הקירילית Д נהגית כמו D.")),
        scSingle("h06", [.hard], .letterReading, "prompt_script_letter",
            expr: sAll(fsi("П (Cyrillic)")), prompt: sAll(fsi("П")),
            correct: sAll("P"), distractors: [sAll("N"), sAll("H"), sAll("R")],
            note: sLoc("Resembles Greek Pi (Π) and represents the 'P' sound.", "Przypomina greckie Pi (Π) i brzmi jak „P”.", "Ähnelt dem griechischen Pi (Π) = „P“.", "Igual que Pi (Π), suena como 'P'.", "Comme Pi (Π), se prononce « P ».", "דומה לפאי היווני (Π) ונהגית P.")),
        scSingle("h07", [.hard], .letterReading, "prompt_script_letter",
            expr: sAll(fsi("Ф (Cyrillic)")), prompt: sAll(fsi("Ф")),
            correct: sAll("F"), distractors: [sAll("O"), sAll("P"), sAll("T")],
            note: sLoc("Borrowed from Greek Phi (Φ) to represent the 'F' sound.", "Pochodzi od greckiego Fi (Φ), brzmi jak „F”.", "Aus griechisch Phi (Φ) = „F“.", "Proviene de Fi (Φ), suena como 'F'.", "Issu de Phi (Φ), se prononce « F ».", "שאולה מפי היוונית (Φ) ונהגית F.")),
        scSingle("h08", [.hard], .letterReading, "prompt_script_letter",
            expr: sAll(fsi("Ш (Cyrillic)")), prompt: sAll(fsi("Ш")),
            correct: sLoc("Sh", "Sz", "Sch", "Sh", "Ch", "ש (Sh)"),
            distractors: [sAll("W"), sAll("M"), sAll("E")],
            note: sLoc("Looks like a W with three posts; stands for 'sh' (as in 'ship').", "Oznacza dźwięk „sz” (jak w „szkoła”).", "Steht für den Laut „sch“.", "Representa el sonido 'sh'.", "Représente le son « ch ».", "נהגית כמו ש' ימנית (sh).")),
        scSingle("h09", [.hard], .letterReading, "prompt_script_letter",
            expr: sAll(fsi("С (Cyrillic)")), prompt: sAll(fsi("С")),
            correct: sAll("S"), distractors: [sAll("K"), sAll("C (hard)"), sAll("G")],
            note: sLoc("False friend! Looks like Latin C but always sounds like 'S'.", "Fałszywy przyjaciel: wygląda jak C, brzmi jak „S”.", "Falscher Freund: sieht aus wie C, klingt wie „S“.", "Falso amigo: parece C pero suena 'S'.", "Faux-ami : ressemble à C, se lit « S ».", "נראית כמו C אך תמיד נהגית כ-S.")),
        scSingle("h10", [.hard], .letterReading, "prompt_script_letter",
            expr: sAll(fsi("あ / ア")), prompt: sAll(fsi("あ / ア")),
            correct: sAll("a"), distractors: [sAll("i"), sAll("o"), sAll("n")],
            note: sLoc("First vowel character in both Japanese Hiragana and Katakana.", "Pierwsza samogłoska w hiraganie i katakanie.", "Erster Vokal in Hiragana und Katakana.", "Primera vocal en hiragana y katakana.", "Première voyelle en hiragana et katakana.", "תנועת הפתיחה הראשונה בהירגאנה וקטקאנה.")),
        scSingle("h11", [.hard], .scriptRecognition, "prompt_script_sample",
            expr: nMalayalam, prompt: nMalayalam,
            correct: sAll(fsi("കേരളം")),
            distractors: [sAll(fsi("தமிழ்நாடு")), sAll(fsi("కర్ణాటక")), sAll(fsi("ශ්‍රී ලංකා"))],
            note: sLoc("Known for swirling double loops in Kerala's official script.", "Znane z gęstych pętli z Kerali.", "Bekannt für geschwungene Doppelschleifen.", "Famoso por sus dobles bucles de Kerala.", "Célèbre pour ses doubles boucles.", "מוכר בזכות הלולאות הכפולות של קראלה.")),
        scSingle("h12", [.hard], .scriptRecognition, "prompt_script_sample",
            expr: nMyanmar, prompt: nMyanmar,
            correct: sAll(fsi("ရန်ကုန်မြို့")),
            distractors: [sAll(fsi("ភ្នំពេញ")), sAll(fsi("กรุงเทพ")), sAll(fsi("ວຽງຈັນ"))],
            note: sLoc("Round shapes prevented cracking when carved onto palm leaves.", "Okrągłe kształty chroniły liście palmowe przed pękaniem.", "Runde Formen verhinderten das Reißen von Palmblättern.", "Sus formas redondas protegían las hojas de palma.", "Les courbes évitaient de fendre les feuilles de palmier.", "צורות עגולות מנעו קריעה של עלי דקל.")),
        // Overlap h13..h16 into Ultimate
        scSingle("h13", [.hard, .ultimate], .letterReading, "prompt_script_letter",
            expr: sAll(fsi("Р (Cyrillic)")), prompt: sAll(fsi("Р")),
            correct: sAll("R"), distractors: [sAll("P"), sAll("B"), sAll("D")],
            note: sLoc("Classic false friend from Greek Rho (Ρ) — sounds like 'R'.", "Fałszywy przyjaciel z greckiego Ro (Ρ) — brzmi „R”.", "Von griechisch Rho (Ρ) — klingt wie „R“.", "Proviene de Ro (Ρ) — suena como 'R'.", "Issu de Rhô (Ρ) — se lit « R ».", "מאות הרו היוונית (Ρ) — נהגית כ-R.")),
        scSingle("h14", [.hard, .ultimate], .letterReading, "prompt_script_letter",
            expr: sAll(fsi("Ж (Cyrillic)")), prompt: sAll(fsi("Ж")),
            correct: sLoc("Zh", "Ż / Ź", "Sch (stimmh.)", "Zh", "J", "ז' (Zh)"),
            distractors: [sAll("K"), sAll("X"), sAll("F")],
            note: sLoc("Beetle-shaped letter sounding like 's' in 'measure' or French 'j'.", "Brzmi jak polskie „ż” (lub francuskie „j”).", "Klingt wie das französische „j“.", "Suena como la 'j' francesa.", "Se prononce comme le « j » français.", "נהגית כמו ז' (כמו במילה ז'קט).")),
        scSingle("h15", [.hard, .ultimate], .letterReading, "prompt_script_letter",
            expr: sAll(fsi("Я (Cyrillic)")), prompt: sAll(fsi("Я")),
            correct: sLoc("Ya", "Ja", "Ja", "Ya", "Ya", "יא (Ya)"),
            distractors: [sAll("R"), sAll("A"), sAll("O")],
            note: sLoc("Last letter of Russian Cyrillic — pronounced 'ya' (also means 'I').", "Ostatnia litera rosyjskiego alfabetu — „ja”.", "Letzter Buchstabe des Russischen — „ja“.", "Última letra rusa — pronunciada 'ya'.", "Dernière lettre russe — « ya ».", "האות האחרונה באלפבית הרוסי — נהגית יא.")),
        scSingle("h16", [.hard, .ultimate], .letterReading, "prompt_script_letter",
            expr: sAll(fsi("の (Hiragana)")), prompt: sAll(fsi("の")),
            correct: sAll("no"), distractors: [sAll("a"), sAll("ka"), sAll("nu")],
            note: sLoc("One of Japan's most common glyphs, marking possession ('of').", "Jeden z najczęstszych znaków — oznacza przynależność.", "Eines der häufigsten Zeichen (Besitzpartikel).", "Muy frecuente en japonés, indica posesión.", "Très fréquent en japonais (possession).", "אחד הסימנים הנפוצים ביותר ביפנית (מציין שייכות).")),

        // MARK: - Ultimate (16 new; u13..u16 overlap +Godlike)
        scSingle("u01", [.ultimate], .typology, "prompt_script_identify",
            expr: sLoc("Syllabary", "Sylabariusz", "Silbenschrift", "Silabario", "Syllabaire", "כתב הברות"),
            prompt: sLoc("Script where each distinct symbol stands for a full syllable (e.g., Hiragana, Cherokee):", "Pismo, w którym każdy znak oznacza całą sylabę (np. hiragana, czirokeskie):", "Schrift, in der jedes Zeichen eine ganze Silbe darstellt:", "Escritura donde cada signo representa una sílaba:", "Écriture où chaque signe code une syllabe :", "כתב שבו כל סימן מייצג הברה שלמה:"),
            correct: sLoc("Syllabary", "Sylabariusz", "Silbenschrift", "Silabario", "Syllabaire", "כתב הברות"),
            distractors: [
                sLoc("Abjad", "Abdżad", "Abdschad", "Abyad", "Abjad", "אבג'ד"),
                sLoc("Logography", "Pismo logograficzne", "Logografie", "Logografía", "Logographie", "כתב לוגוגרפי"),
                sLoc("True Alphabet", "Alfabet pełny", "Echtes Alphabet", "Alfabeto verdadero", "Vrai alphabet", "אלפבית מלא")
            ],
            note: sLoc("Each syllable like 'ka' or 'no' gets its own unitary glyph.", "Każda sylaba (np. ka, no) ma osobny znak.", "Jede Silbe hat ein eigenes Zeichen.", "Cada sílaba tiene su propio símbolo.", "Chaque syllabe possède un signe unique.", "לכל הברה יש תו עצמאי משלה.")),
        scSingle("u02", [.ultimate], .typology, "prompt_script_identify",
            expr: sLoc("Featural Alphabet", "Alfabet cechowy", "Merkmalsschrift", "Alfabeto de rasgos", "Alphabet de traits", "אלפבית תכונתי"),
            prompt: sLoc("System where letter shapes systematically encode phonetic features (Hangul):", "System, gdzie kształty liter odzwierciedlają artykulację (hangul):", "System, dessen Formen Lautmerkmale abbilden (Hangul):", "Sistema cuyas formas codifican rasgos fonéticos (hangul):", "Système où les formes codent la phonétique (hangeul) :", "שיטה שבה צורת האותיות משקפת את אופן ההגייה (הנגול):"),
            correct: sLoc("Featural Alphabet", "Alfabet cechowy", "Merkmalsschrift", "Alfabeto de rasgos", "Alphabet de traits", "אלפבית תכונתי"),
            distractors: [
                sLoc("Abjad", "Abdżad", "Abdschad", "Abyad", "Abjad", "אבג'ד"),
                sLoc("Abugida", "Abugida", "Abugida", "Abugida", "Abugida", "אבוגידה"),
                sLoc("Logography", "Pismo logograficzne", "Logografie", "Logografía", "Logographie", "כתב לוגוגרפי")
            ],
            note: sLoc("Hangul consonants mimic tongue, lip, and throat positions.", "Spółgłoski hangulu naśladują układ języka i warg.", "Hangul-Konsonanten ahmen Mundstellungen nach.", "Las consonantes imitan la posición bucal.", "Les consonnes imitent les organes vocaux.", "עיצורי ההנגול מחקים את תנוחת הלשון והשפתיים.")),
        scSingle("u03", [.ultimate], .typology, "prompt_script_identify",
            expr: sLoc("Logography", "Pismo logograficzne", "Logografie", "Logografía", "Logographie", "כתב לוגוגרפי"),
            prompt: sLoc("System where characters represent words or morphemes (Chinese Hanzi):", "System, gdzie znaki oznaczają słowa lub morfemy (hanzi):", "Schrift, in der Zeichen Wörter/Morpheme darstellen:", "Sistema donde los signos representan palabras o morfemas:", "Système où les signes codent des mots (hanzi) :", "שיטה שבה כל סימן מייצג מילה או מורפמה (האנזי):"),
            correct: sLoc("Logography", "Pismo logograficzne", "Logografie", "Logografía", "Logographie", "כתב לוגוגרפי"),
            distractors: [
                sLoc("Abjad", "Abdżad", "Abdschad", "Abyad", "Abjad", "אבג'ד"),
                sLoc("Abugida", "Abugida", "Abugida", "Abugida", "Abugida", "אבוגידה"),
                sLoc("True Alphabet", "Alfabet pełny", "Echtes Alphabet", "Alfabeto verdadero", "Vrai alphabet", "אלפבית מלא")
            ],
            note: sLoc("Learners need roughly 2,000–3,000 characters for newspapers.", "Do czytania prasy potrzeba ok. 2000–3000 znaków.", "Für Zeitungen braucht man rund 2.000–3.000 Zeichen.", "Hacen falta unos 2.000–3.000 caracteres.", "Environ 2 000 à 3 000 caractères pour lire la presse.", "כדי לקרוא עיתון נדרשים כ-2,000 עד 3,000 תווים.")),
        scSingle("u04", [.ultimate], .letterReading, "prompt_script_letter",
            expr: sAll(fsi("א (Hebrew)")), prompt: sAll(fsi("א")),
            correct: sLoc("Alef", "Alef", "Aleph", "Álef", "Aleph", "אלף (א)"),
            distractors: [sLoc("Bet", "Bet", "Beth", "Bet", "Beth", "בית (ב)"), sLoc("Shin", "Szin", "Schin", "Shin", "Shin", "שין (ש)"), sLoc("Mem", "Mem", "Mem", "Mem", "Mem", "מם (מ)")],
            note: sLoc("First letter of the Hebrew alphabet (also gives math ℵ₀).", "Pierwsza litera alfabetu hebrajskiego (symbol ℵ₀).", "Erster Buchstabe des hebräischen Alphabets.", "Primera letra del alfabeto hebreo.", "Première lettre de l'alphabet hébreu.", "האות הראשונה באלפבית העברי.")),
        scSingle("u05", [.ultimate], .letterReading, "prompt_script_letter",
            expr: sAll(fsi("ש (Hebrew)")), prompt: sAll(fsi("ש")),
            correct: sLoc("Shin / Sin", "Szin / Sin", "Schin / Sin", "Shin / Sin", "Shin / Sin", "שין (ש)"),
            distractors: [sLoc("Alef", "Alef", "Aleph", "Álef", "Aleph", "אלף (א)"), sLoc("Lamed", "Lamed", "Lamed", "Lámed", "Lamed", "למד (ל)"), sLoc("Dalet", "Dalet", "Daleth", "Dálet", "Daleth", "דלת (ד)")],
            note: sLoc("Three-pronged letter representing 'sh' or 's' depending on dot.", "Trójzębna litera oznaczająca „sz” lub „s”.", "Steht je nach Punkt für „sch“ oder „s“.", "Representa 'sh' o 's' según el punto.", "Représente « ch » ou « s » selon le point.", "מייצגת ש' ימנית או ש' שמאלית לפי מיקום הנקודה.")),
        scSingle("u06", [.ultimate], .letterReading, "prompt_script_letter",
            expr: sAll(fsi("ا (Arabic)")), prompt: sAll(fsi("ا")),
            correct: sLoc("Alif", "Alif", "Alif", "Alif", "Alif", "אליף (ا)"),
            distractors: [sLoc("Ba", "Ba", "Ba", "Ba", "Ba", "בא (ب)"), sLoc("Mim", "Mim", "Mim", "Mim", "Mim", "מים (م)"), sLoc("Nun", "Nun", "Nun", "Nun", "Nun", "נון (ن)")],
            note: sLoc("Tall vertical stroke opening the Arabic alphabet.", "Pierwsza litera alfabetu arabskiego (pionowa kreska).", "Erster Buchstabe des arabischen Alphabets.", "Primera letra del alfabeto árabe.", "Première lettre de l'alphabet arabe.", "האות הראשונה באלפבית הערבי.")),
        scSingle("u07", [.ultimate], .letterReading, "prompt_script_letter",
            expr: sAll(fsi("ب (Arabic)")), prompt: sAll(fsi("ب")),
            correct: sLoc("Ba", "Ba", "Ba", "Ba", "Ba", "בא (ب)"),
            distractors: [sLoc("Alif", "Alif", "Alif", "Alif", "Alif", "אליף (ا)"), sLoc("Ta (2 dots)", "Ta", "Ta", "Ta", "Ta", "תא (ت)"), sLoc("Tha (3 dots)", "Tha", "Tha", "Tha", "Tha", "ת'א (ث)")],
            note: sLoc("Boat shape with one dot underneath — sounds like 'b'.", "Kształt łódki z jedną kropką u dołu — dźwięk „b”.", "Ein Punkt unten — Laut „b“.", "Un punto abajo — sonido 'b'.", "Un point dessous — son « b ».", "צורת סירה עם נקודה אחת מתחתיה — נהגית כ-ב'.")),
        scSingle("u08", [.ultimate], .letterReading, "prompt_script_letter",
            expr: sAll(fsi("한 (Hangul)")), prompt: sAll(fsi("한")),
            correct: sAll("han"), distractors: [sAll("min"), sAll("seo"), sAll("guk")],
            note: sLoc("Combines ㅎ (h) + ㅏ (a) + ㄴ (n) into one syllable block.", "Łączy ㅎ (h) + ㅏ (a) + ㄴ (n) w jeden blok.", "Setzt ㅎ (h) + ㅏ (a) + ㄴ (n) zusammen.", "Combina ㅎ (h) + ㅏ (a) + ㄴ (n).", "Combine ㅎ (h) + ㅏ (a) + ㄴ (n).", "משלבת ㅎ (h) + ㅏ (a) + ㄴ (n) בבלוק אחד.")),
        scSingle("u09", [.ultimate], .letterReading, "prompt_script_letter",
            expr: sAll(fsi("ㅁ (Hangul)")), prompt: sAll(fsi("ㅁ")),
            correct: sAll("m"), distractors: [sAll("n"), sAll("s"), sAll("r")],
            note: sLoc("Square shape mirrors closed lips pronouncing 'm'.", "Kwadrat przypomina zamknięte usta przy głosce „m”.", "Das Quadrat erinnert an geschlossene Lippen (m).", "El cuadrado imita los labios cerrados.", "Le carré évoque les lèvres fermées.", "הריבוע מדמה שפתיים סגורות בהגיית האות M.")),
        scSingle("u10", [.ultimate], .letterReading, "prompt_script_letter",
            expr: sAll(fsi("क (Devanagari)")), prompt: sAll(fsi("क")),
            correct: sAll("ka"), distractors: [sAll("ma"), sAll("sa"), sAll("na")],
            note: sLoc("First consonant of Devanagari, carrying an inherent 'a' vowel.", "Pierwsza spółgłoska dewanagari (domyślna samogłoska „a”).", "Erster Konsonant mit inhärentem Vokal „a“.", "Primera consonante con vocal inherente 'a'.", "Première consonne avec voyelle « a ».", "העיצור הראשון בדוונגארי, עם תנועת 'a' מובנית.")),
        scSingle("u11", [.ultimate], .letterReading, "prompt_script_letter",
            expr: sAll(fsi("ॐ (Devanagari)")), prompt: sAll(fsi("ॐ")),
            correct: sAll("Om"), distractors: [sAll("Sri"), sAll("Ka"), sAll("Ma")],
            note: sLoc("Sacred ligature symbolizing the syllable 'Om' in Hindu/Buddhist traditions.", "Święty symbol sylaby „Om”.", "Heiliges Symbol der Silbe „Om“.", "Símbolo sagrado de la sílaba 'Om'.", "Symbole sacré de la syllabe « Om ».", "סמל מקודש המייצג את ההברה 'אום'.")),
        scMulti("u12", [.ultimate], .typology,
            expr: sLoc("Abugidas", "Abugidy", "Abugidas", "Abugidas", "Abugidas", "אבוגידות"),
            prompt: sLoc("Select abugida scripts (consonants carry a default vowel):", "Wybierz abugidy (spółgłoski mają domyślną samogłoskę):", "Wähle Abugidas (inhärenter Vokal):", "Selecciona escrituras abugida:", "Sélectionnez les abugidas :", "בחרו כתבי אבוגידה (תנועה מובנית בעיצור):"),
            summary: sLoc("Devanagari, Thai, Ethiopic, Tibetan", "Dewanagari, Tajskie, Etiopskie, Tybetańskie", "Devanagari, Thai, Äthiopisch, Tibetisch", "Devanagari, Thai, Etíope, Tibetano", "Devanagari, Thaï, Éthiopien, Tibétain", "דוונגארי, תאילנדית, אתיופית, טיבטית"),
            correct: [nDevanagari, nThai, nEthiopic, nTibetan],
            distractors: [nGreek, nCyrillic],
            note: sLoc("Vowel marks attach directly around base consonant letters.", "Znaki samogłosek dopisuje się wokół spółgłoski.", "Vokalzeichen werden an Konsonanten angehängt.", "Las marcas vocálicas rodean la consonante.", "Les voyelles s'accolent aux consonnes.", "סימני תנועות מצורפים סביב אות העיצור.")),
        // Overlap u13..u16 into Godlike
        scSingle("u13", [.ultimate, .godlike], .typology, "prompt_script_identify",
            expr: sLoc("Abjad", "Abdżad", "Abdschad", "Abyad", "Abjad", "אבג'ד"),
            prompt: sLoc("Script primarily writing consonants, with vowels optional or omitted:", "Pismo zapisujące głównie spółgłoski (np. arabskie, hebrajskie):", "Schrift, die primär Konsonanten schreibt:", "Escritura que anota principalmente consonantes:", "Écriture notant surtout les consonnes :", "כתב הכותב בעיקר עיצורים (תנועות חלקיות או מושמטות):"),
            correct: sLoc("Abjad", "Abdżad", "Abdschad", "Abyad", "Abjad", "אבג'ד"),
            distractors: [
                sLoc("Abugida", "Abugida", "Abugida", "Abugida", "Abugida", "אבוגידה"),
                sLoc("Syllabary", "Sylabariusz", "Silbenschrift", "Silabario", "Syllabaire", "כתב הברות"),
                sLoc("Logography", "Pismo logograficzne", "Logografie", "Logografía", "Logographie", "כתב לוגוגרפי")
            ],
            note: sLoc("Arabic and Hebrew mark short vowels optionally via diacritics.", "Samogłoski oznacza się opcjonalnie znakami diakrytycznymi.", "Kurzvokale sind optional durch Punkte markierbar.", "Las vocales cortas son opcionales.", "Les voyelles brèves sont facultatives.", "התנועות הקצרות מסומנות רק לעיתים כניקוד.")),
        scSingle("u14", [.ultimate, .godlike], .typology, "prompt_script_identify",
            expr: sLoc("Abugida", "Abugida", "Abugida", "Abugida", "Abugida", "אבוגידה"),
            prompt: sLoc("Script where each consonant has an inherent vowel changed by diacritics:", "Pismo, gdzie spółgłoski mają domyślną samogłoskę (np. dewanagari, tajskie):", "Schrift mit inhärentem Vokal pro Konsonant:", "Escritura con vocal inherente en cada consonante:", "Écriture où chaque consonne porte une voyelle :", "כתב שבו לכל עיצור תנועה מובנית המשתנה עם סימן:"),
            correct: sLoc("Abugida", "Abugida", "Abugida", "Abugida", "Abugida", "אבוגידה"),
            distractors: [
                sLoc("Abjad", "Abdżad", "Abdschad", "Abyad", "Abjad", "אבג'ד"),
                sLoc("True Alphabet", "Alfabet pełny", "Echtes Alphabet", "Alfabeto verdadero", "Vrai alphabet", "אלפבית מלא"),
                sLoc("Logography", "Pismo logograficzne", "Logografie", "Logografía", "Logographie", "כתב לוגוגרפי")
            ],
            note: sLoc("Named after Ethiopic 'a-bu-gi-da', unifying Indic and SE Asian scripts.", "Nazwa pochodzi od etiopskiej kolejności liter.", "Benannt nach dem äthiopischen „a-bu-gi-da“.", "Nombrado por la secuencia etíope 'a-bu-gi-da'.", "Nommé d'après l'ordre éthiopien « a-bu-gi-da ».", "נקרא על שם רצף האותיות האתיופי.")),
        scMulti("u15", [.ultimate, .godlike], .typology,
            expr: sLoc("Abjads", "Abdżady", "Abdschads", "Abyads", "Abjads", "כתבי אבג'ד"),
            prompt: sLoc("Select scripts classified as abjads:", "Wybierz pisma klasyfikowane jako abdżady:", "Wähle Abdschad-Schriften:", "Selecciona escrituras abyad:", "Sélectionnez les écritures abjad :", "בחרו כתבים המסווגים כאבג'ד:"),
            summary: sLoc("Arabic, Hebrew", "Arabskie, Hebrajskie", "Arabisch, Hebräisch", "Árabe, Hebreo", "Arabe, Hébreu", "ערבית, עברית"),
            correct: [nArabic, nHebrew],
            distractors: [nGreek, nCyrillic, nDevanagari],
            note: sLoc("Both trace back to the ancient Phoenician consonant script.", "Oba pochodzą ze starożytnego pisma fenickiego.", "Beide stammen vom phönizischen Konsonantenalphabet ab.", "Ambos descienden del fenicio.", "Tous deux dérivent du phénicien.", "שניהם צאצאים של כתב העיצורים הפיניקי.")),
        scMulti("u16", [.ultimate, .godlike], .typology,
            expr: sLoc("Unicameral Scripts", "Pisma bez wielkich liter", "Einkasige Schriften", "Sin mayúsculas", "Unicamerales", "כתבים ללא אותיות גדולות"),
            prompt: sLoc("Select scripts with NO uppercase/lowercase distinction:", "Wybierz pisma bez rozróżnienia wielkich i małych liter:", "Wähle Schriften ohne Groß-/Kleinschreibung:", "Selecciona escrituras sin mayúsculas ni minúsculas:", "Sélectionnez les écritures sans majuscules :", "בחרו כתבים שאין בהם אותיות גדולות וקטנות:"),
            summary: sLoc("Arabic, Hebrew, Hangul, Georgian", "Arabskie, Hebrajskie, Hangul, Gruzińskie", "Arabisch, Hebräisch, Hangul, Georgisch", "Árabe, Hebreo, Hangul, Georgiano", "Arabe, Hébreu, Hangeul, Géorgien", "ערבית, עברית, הנגול, גאורגית"),
            correct: [nArabic, nHebrew, nHangul, nGeorgian],
            distractors: [nGreek, nCyrillic],
            note: sLoc("Greek, Cyrillic, Latin, and Armenian are bicameral (upper & lower case).", "Greka, cyrylica i ormiańskie mają wielkie i małe litery.", "Griechisch, Kyrillisch und Armenisch haben Groß-/Kleinschreibung.", "Griego, cirílico y armenio tienen dos cajas.", "Grec, cyrillique et arménien ont majuscules/minuscules.", "ליוונית, קירילית וארמנית יש אותיות גדולות וקטנות.")),

        // MARK: - Godlike (16 new + 4 overlap = 20)
        scSingle("g01", [.godlike], .scriptHistory, "prompt_script_identify",
            expr: sLoc("King Sejong (1443)", "Król Sedżong (1443)", "König Sejong (1443)", "Rey Sejong (1443)", "Roi Sejong (1443)", "המלך סג'ונג (1443)"),
            prompt: sLoc("Which script was purposefully invented in 1443 under Korea's King Sejong?", "Które pismo stworzono w 1443 r. za króla Sedżonga Wielkiego?", "Welche Schrift wurde 1443 unter König Sejong erfunden?", "¿Qué escritura creó el rey Sejong en 1443?", "Quelle écriture fut créée en 1443 sous Sejong ?", "איזה כתב הומצא ב-1443 בהוראת המלך סג'ונג?"),
            correct: nHangul, distractors: [nHanzi, nHiragana, nKatakana],
            note: sLoc("Published in the 1446 Hunminjeongeum to boost literacy for all.", "Opublikowane w 1446 r., by ułatwić naukę czytania.", "1446 veröffentlicht, um Alphabetisierung zu fördern.", "Publicado en 1446 para universalizar la lectura.", "Publié en 1446 pour faciliter l'alphabétisation.", "פורסם ב-1446 כדי להנגיש קריאה וכתיבה לכולם.")),
        scSingle("g02", [.godlike], .scriptHistory, "prompt_script_identify",
            expr: sLoc("Phoenician Ancestor", "Przodkowie: Fenickie", "Phönizischer Ursprung", "Ancestro fenicio", "Ancêtre phénicien", "מוצא פיניקי"),
            prompt: sLoc("Which ancient Mediterranean script gave rise to Greek, Hebrew, Arabic & Latin?", "Które starożytne pismo dało początek grece, łacinie, arabskiemu i hebrajskiemu?", "Aus welcher Schrift entstanden Griechisch, Hebräisch, Arabisch und Latein?", "¿Qué escritura antigua originó griego, latín, hebreo y árabe?", "Quelle écriture ancienne engendra grec, latin, hébreu et arabe ?", "איזה כתב קדום הוליד את היוונית, הלטינית, העברית והערבית?"),
            correct: sLoc("Phoenician", "Fenickie", "Phönizisch", "Fenicio", "Phénicien", "פיניקית"),
            distractors: [
                sLoc("Cuneiform", "Klinowe", "Keilschrift", "Cuneiforme", "Cunéiforme", "כתב יתדות"),
                sLoc("Brahmi", "Brahmi", "Brahmi", "Brahmi", "Brahmi", "בראהמי"),
                sLoc("Linear B", "Linearne B", "Linear B", "Lineal B", "Linéaire B", "ליניאר B")
            ],
            note: sLoc("Spread across the Mediterranean by Phoenician maritime traders.", "Rozpowszechnione przez fenickich żeglarzy.", "Durch phönizische Seefahrer verbreitet.", "Difundido por comerciantes fenicios.", "Diffusé par les marchands phéniciens.", "הופץ ברחבי הים התיכון על ידי סוחרים פיניקים.")),
        scSingle("g03", [.godlike], .scriptHistory, "prompt_script_identify",
            expr: sLoc("Brahmi Ancestor", "Przodek: Brahmi", "Brahmi-Ursprung", "Ancestro brahmi", "Ancêtre brahmi", "מוצא בראהמי"),
            prompt: sLoc("Which ancient Indian script is ancestor to Devanagari, Thai, Khmer & Tibetan?", "Które starożytne pismo jest przodkiem dewanagari, tajskiego i tybetańskiego?", "Welche altindische Schrift ist Vorfahr von Devanagari, Thai und Tibetisch?", "¿Qué escritura antigua originó devanagari, tailandés y tibetano?", "Quelle écriture indienne engendra devanagari, thaï et tibétain ?", "איזה כתב הודי קדום הוא אבי הדוונגארי, התאילנדית והטיבטית?"),
            correct: sLoc("Brahmi", "Brahmi", "Brahmi", "Brahmi", "Brahmi", "בראהמי"),
            distractors: [
                sLoc("Phoenician", "Fenickie", "Phönizisch", "Fenicio", "Phénicien", "פיניקית"),
                sLoc("Glagolitic", "Głagolica", "Glagolitisch", "Glagolítico", "Glagolitique", "גלאגוליטי"),
                sLoc("Runic", "Runiczne", "Runen", "Rúnico", "Runique", "רונות")
            ],
            note: sLoc("Famous from Emperor Ashoka's rock and pillar edicts (3rd c. BCE).", "Znane z edyktów cesarza Aśoki (III w. p.n.e.).", "Bekannt aus den Edikten Kaiser Ashokas.", "Famosa por los edictos de Ashoka.", "Célèbre pour les édits d'Ashoka.", "מפורסם מכתובות הקיסר אשוקה במאה ה-3 לפנה״ס.")),
        scSingle("g04", [.godlike], .scriptHistory, "prompt_script_identify",
            expr: sLoc("Shirorekha", "Szirorekha", "Shirorekha", "Shirorekha", "Shirorekha", "שירו-רקה"),
            prompt: sLoc("What is the continuous horizontal top line linking Devanagari letters called?", "Jak nazywa się ciągła pozioma linia nad literami dewanagari?", "Wie heißt die verbindende Oberlinie im Devanagari?", "¿Cómo se llama la barra superior del devanagari?", "Comment s'appelle la ligne supérieure du devanagari ?", "איך נקרא הקו האופקי העליון המחבר אותיות דוונגארי?"),
            correct: sAll("Shirorekha"), distractors: [sAll("Nikkud"), sAll("Tashkil"), sAll("Kanji")],
            note: sLoc("Sanskrit for 'headline' — helps readers quickly scan word boundaries.", "W sanskrycie oznacza „górną linię” łączącą słowa.", "Sanskrit für „Kopflinie“.", "Del sánscrito 'línea de cabeza'.", "Du sanskrit « ligne de tête ».", "בסנסקריט: 'קו ראש', מסייע לזהות גבולות מילים.")),
        scSingle("g05", [.godlike], .scriptHistory, "prompt_script_identify",
            expr: sLoc("Arabic Contextual Forms", "4 formy liter arabskich", "4 Buchstabenformen", "4 formas contextuales", "4 formes contextuelles", "4 צורות לאות ערבית"),
            prompt: sLoc("How many positional shapes can a typical connecting Arabic letter take?", "Ile kształtów ma typowa łączona litera arabska?", "Wie viele Positionsformen hat ein arabischer Buchstabe?", "¿Cuántas formas posicionales tiene una letra árabe típica?", "Combien de formes prend une lettre arabe liée ?", "כמה צורות מיקום יש לאות ערבית מחוברת טיפוסית?"),
            correct: sAll("4"), distractors: [sAll("2"), sAll("3"), sAll("6")],
            note: sLoc("Isolated, initial, medial, and final shapes within words.", "Izolowana, początkowa, środkowa i końcowa.", "Isoliert, Anfang, Mitte, Ende.", "Aislada, inicial, media y final.", "Isolée, initiale, médiane et finale.", "מבודדת, תחילית, אמצעית וסופית.")),
        scSingle("g06", [.godlike], .scriptHistory, "prompt_script_identify",
            expr: sLoc("Hebrew Vowel Points", "Znaki samogłoskowe", "Hebräische Vokalpunkte", "Puntos vocálicos", "Points-voyelles", "ניקוד עברי"),
            prompt: sLoc("What is the Hebrew system of vowel dots and dashes called?", "Jak nazywa się hebrajski system kropek i kresek samogłoskowych?", "Wie heißt das hebräische System von Vokalpunkten?", "¿Cómo se llama el sistema hebreo de diacríticos vocálicos?", "Comment s'appelle le système de voyelles hébreu ?", "איך נקראת מערכת סימני התנועה בעברית?"),
            correct: sLoc("Nikkud", "Nikud", "Niqqud", "Niqud", "Nikkoud", "ניקוד"),
            distractors: [sAll("Shirorekha"), sAll("Pinyin"), sAll("Furigana")],
            note: sLoc("Used mainly in dictionaries, poetry, liturgy, and children's books.", "Używane głównie w słownikach, poezji i książkach dla dzieci.", "Verwendet in Wörterbüchern, Poesie und Kinderbüchern.", "Usado en diccionarios, poesía y libros infantiles.", "Utilisé dans dictionnaires, poésie et livres jeunesse.", "משמש בעיקר במילונים, שירה, תפילה וספרי ילדים.")),
        scSingle("g07", [.godlike], .scriptHistory, "prompt_script_identify",
            expr: sLoc("Glagolitic → Cyrillic", "Głagolica → Cyrylica", "Glagolitisch → Kyrillisch", "Glagolítico → Cirílico", "Glagolitique → Cyrillique", "גלאגוליטי ← קירילית"),
            prompt: sLoc("Which 9th-century Slavic script preceded Cyrillic (created by Cyril & Methodius)?", "Które IX-wieczne pismo słowiańskie poprzedziło cyrylicę?", "Welche slawische Schrift ging dem Kyrillischen voraus?", "¿Qué escritura eslava del siglo IX precedió al cirílico?", "Quelle écriture slave du IXe siècle précéda le cyrillique ?", "איזה כתב סלאבי מהמאה ה-9 קדם לקירילית?"),
            correct: sLoc("Glagolitic", "Głagolica", "Glagolitisch", "Glagolítico", "Glagolitique", "גלאגוליטי"),
            distractors: [
                sLoc("Runic", "Runiczne", "Runen", "Rúnico", "Runique", "רונות"),
                sLoc("Coptic", "Koptyjskie", "Koptisch", "Copto", "Copte", "קופטי"),
                sLoc("Gothic", "Gockie", "Gotisch", "Gótico", "Gotique", "גותי")
            ],
            note: sLoc("Cyrillic was developed in the First Bulgarian Empire inspired by Greek.", "Cyrylica powstała w Bułgarii na bazie greki i głagolicy.", "Kyrillisch entstand im Ersten Bulgarischen Reich.", "El cirílico surgió en el Primer Imperio Búlgaro.", "Le cyrillique naquit en Bulgarie.", "הקירילית פותחה בבולגריה בהשראת יוונית וגלאגוליטית.")),
        scSingle("g08", [.godlike], .scriptHistory, "prompt_script_identify",
            expr: sLoc("Sequoyah (1821)", "Sekwoja (1821)", "Sequoyah (1821)", "Sequoyah (1821)", "Sequoyah (1821)", "סקוויה (1821)"),
            prompt: sLoc("Which syllabary was invented independently in 1821 by Sequoyah?", "Który sylabariusz wymyślił w 1821 r. Sekwoja?", "Welche Silbenschrift erfand Sequoyah 1821?", "¿Qué silabario inventó Sequoyah en 1821?", "Quel syllabaire inventa Sequoyah en 1821 ?", "איזה כתב הברות המציא סקוויה בשנת 1821?"),
            correct: nCherokee, distractors: [nCanadian, nEthiopic, nKhmer],
            note: sLoc("Enabled rapid Cherokee literacy within just a few years.", "Pozwolił narodowi Czirokezów szybko opanować czytanie.", "Ermöglichte rasche Alphabetisierung der Cherokee.", "Permitió una rápida alfabetización cheroqui.", "Permis une alphabétisation rapide.", "איפשר אוריינות מהירה מאוד בקרב בני הצ'רוקי.")),
        scSingle("g09", [.godlike], .scriptHistory, "prompt_script_identify",
            expr: sLoc("Rotating Vowels", "Obracane samogłoski", "Gedrehte Vokale", "Vocales rotadas", "Voyelles pivotées", "תנועות מסתובבות"),
            prompt: sLoc("In which script does rotating the same geometric shape change its vowel?", "W którym piśmie obrót znaku zmienia samogłoskę?", "In welcher Schrift ändert Drehen den Vokal?", "¿En qué escritura girar el signo cambia la vocal?", "Dans quelle écriture pivoter le signe change la voyelle ?", "באיזה כתב סיבוב של אותה צורה משנה את התנועה?"),
            correct: nCanadian, distractors: [nCherokee, nHangul, nTibetan],
            note: sLoc("Example: ᐱ (pi), ᐳ (pu), ᐸ (pa), ᐯ (pe) share one triangle rotated.", "Np. ᐱ (pi), ᐳ (pu), ᐸ (pa), ᐯ (pe).", "Beispiel: ᐱ (pi), ᐳ (pu), ᐸ (pa), ᐯ (pe).", "Ej.: ᐱ (pi), ᐳ (pu), ᐸ (pa), ᐯ (pe).", "Ex. : ᐱ (pi), ᐳ (pu), ᐸ (pa), ᐯ (pe).", "למשל: ᐱ (pi), ᐳ (pu), ᐸ (pa), ᐯ (pe).")),
        scSingle("g10", [.godlike], .scriptHistory, "prompt_script_identify",
            expr: sLoc("Rosetta Stone", "Kamień z Rosetty", "Stein von Rosetta", "Piedra de Rosetta", "Pierre de Rosette", "אבן רוזטה"),
            prompt: sLoc("Which three scripts appear on the 196 BCE Rosetta Stone?", "Jakie trzy pisma widnieją na Kamieniu z Rosetty?", "Welche drei Schriften trägt der Stein von Rosetta?", "¿Qué tres escrituras tiene la Piedra de Rosetta?", "Quelles trois écritures figurent sur la pierre de Rosette ?", "אילו שלושה כתבים מופיעים על אבן רוזטה?"),
            correct: sLoc("Hieroglyphs, Demotic, Greek", "Hieroglify, demotyka, greka", "Hieroglyphen, Demotisch, Griechisch", "Jeroglíficos, demótico, griego", "Hiéroglyphes, démotique, grec", "הירוגליפים, דמוטית, יוונית"),
            distractors: [
                sLoc("Hieroglyphs, Latin, Hebrew", "Hieroglify, łacina, hebrajskie", "Hieroglyphen, Latein, Hebräisch", "Jeroglíficos, latín, hebreo", "Hiéroglyphes, latin, hébreu", "הירוגליפים, לטינית, עברית"),
                sLoc("Cuneiform, Phoenician, Greek", "Klinowe, fenickie, greka", "Keilschrift, Phönizisch, Griechisch", "Cuneiforme, fenicio, griego", "Cunéiforme, phénicien, grec", "יתדות, פיניקית, יוונית"),
                sLoc("Hieroglyphs, Coptic, Arabic", "Hieroglify, koptyjskie, arabskie", "Hieroglyphen, Koptisch, Arabisch", "Jeroglíficos, copto, árabe", "Hiéroglyphes, copte, arabe", "הירוגליפים, קופטית, ערבית")
            ],
            note: sLoc("Key to Jean-François Champollion deciphering hieroglyphs in 1822.", "Pozwolił Champollionowi odczytać hieroglify w 1822 r.", "Schlüssel zur Entzifferung 1822 durch Champollion.", "Clave para descifrar los jeroglíficos en 1822.", "Clé du déchiffrement en 1822 par Champollion.", "המפתח לפענוח ההירוגליפים בידי שמפוליון ב-1822.")),
        scSingle("g11", [.godlike], .scriptHistory, "prompt_script_identify",
            expr: sLoc("Wedge Clay Script", "Pismo klinowe", "Keilschrift", "Escritura cuneiforme", "Écriture cunéiforme", "כתב יתדות"),
            prompt: sLoc("Earliest known writing system pressed into wet clay with a reed stylus:", "Najstarsze znane pismo odciskane trzciną na glinianych tabliczkach:", "Älteste bekannte Schrift auf Tontafeln:", "Escritura más antigua impresa en tablillas de arcilla:", "Plus ancienne écriture gravée sur argile :", "מערכת הכתב הקדומה ביותר שנחרטה על לוחות חמר:"),
            correct: sLoc("Sumerian Cuneiform", "Sumeryjskie pismo klinowe", "Sumerische Keilschrift", "Cuneiforme sumerio", "Cunéiforme sumérien", "כתב יתדות שומרי"),
            distractors: [
                sLoc("Linear B", "Linearne B", "Linear B", "Lineal B", "Linéaire B", "ליניאר B"),
                sLoc("Brahmi", "Brahmi", "Brahmi", "Brahmi", "Brahmi", "בראהמי"),
                sLoc("Phoenician", "Fenickie", "Phönizisch", "Fenicio", "Phénicien", "פיניקית")
            ],
            note: sLoc("Emerged in southern Mesopotamia around 3400–3100 BCE.", "Powstało w Mezopotamii ok. 3400–3100 r. p.n.e.", "Entstand in Mesopotamien um 3400–3100 v. Chr.", "Surgió en Mesopotamia hacia 3400–3100 a. C.", "Apparu en Mésopotamie vers 3400 av. J.-C.", "התפתח במסופוטמיה סביב 3400–3100 לפנה״ס.")),
        scSingle("g12", [.godlike], .scriptHistory, "prompt_script_identify",
            expr: sLoc("Linear B", "Linearne B", "Linear B", "Lineal B", "Linéaire B", "ליניאר B"),
            prompt: sLoc("Bronze Age syllabary deciphered in 1952 as an early form of Greek:", "Sylabariusz epoki brązu odczytany w 1952 r. jako wczesna greka:", "1952 als frühes Griechisch entzifferte Silbenschrift:", "Silabario descifrado en 1952 como griego antiguo:", "Syllabaire déchiffré en 1952 comme grec ancien :", "כתב הברות מתקופת הברונזה שפוענח ב-1952 כיוונית קדומה:"),
            correct: sLoc("Linear B", "Linearne B", "Linear B", "Lineal B", "Linéaire B", "ליניאר B"),
            distractors: [
                sLoc("Linear A", "Linearne A", "Linear A", "Lineal A", "Linéaire A", "ליניאר A"),
                sLoc("Phoenician", "Fenickie", "Phönizisch", "Fenicio", "Phénicien", "פיניקית"),
                sLoc("Cuneiform", "Klinowe", "Keilschrift", "Cuneiforme", "Cunéiforme", "כתב יתדות")
            ],
            note: sLoc("Deciphered by architect Michael Ventris; Linear A remains unread.", "Odczytane przez Michaela Ventrisa; Linear A wciąż nieodczytane.", "Von Michael Ventris entziffert.", "Descifrado por Michael Ventris.", "Déchiffré par Michael Ventris.", "פוענח על ידי מייקל ונטריס; ליניאר A טרם פוענח.")),
        scSingle("g13", [.godlike], .scriptHistory, "prompt_script_identify",
            expr: sLoc("3-Script Language", "Język 3 pism", "3-Schriften-Sprache", "Idioma de 3 escrituras", "Langue à 3 écritures", "שפה עם 3 כתבים"),
            prompt: sLoc("Which modern language routinely mixes Kanji, Hiragana, and Katakana in one sentence?", "Który współczesny język miesza trzy systemy pisma w jednym zdaniu?", "Welche Sprache mischt drei Schriften in einem Satz?", "¿Qué idioma mezcla tres escrituras en una misma frase?", "Quelle langue mêle trois écritures dans une phrase ?", "איזו שפה מודרנית משלבת שלושה כתבים במשפט אחד?"),
            correct: sLoc("Japanese", "Japoński", "Japanisch", "Japonés", "Japonais", "יפנית"),
            distractors: [
                sLoc("Korean", "Koreański", "Koreanisch", "Coreano", "Coréen", "קוריאנית"),
                sLoc("Vietnamese", "Wietnamski", "Vietnamesisch", "Vietnamita", "Vietnamien", "וייטנאמית"),
                sLoc("Mandarin", "Mandaryński", "Mandarin", "Mandarín", "Mandarin", "מנדרינית")
            ],
            note: sLoc("Kanji for content roots, Hiragana for grammar, Katakana for loanwords.", "Kanji — rdzenie, hiragana — gramatyka, katakana — zapożyczenia.", "Kanji für Wortstämme, Hiragana für Grammatik, Katakana für Fremdwörter.", "Kanji raíces, hiragana gramática, katakana préstamos.", "Kanji sens, hiragana grammaire, katakana emprunts.", "קאנג'י לשורשים, הירגאנה לדקדוק, קטקאנה למילים זרות.")),
        scSingle("g14", [.godlike], .scriptHistory, "prompt_script_identify",
            expr: sLoc("Mkhedruli", "Mchedruli", "Mchedruli", "Mkhedruli", "Mkhédrouli", "מחדרוֹלי"),
            prompt: sLoc("'Mkhedruli' is the modern rounded alphabet of which country?", "„Mchedruli” to współczesny zaokrąglony alfabet którego kraju?", "„Mchedruli“ ist das moderne Alphabet welches Landes?", "¿De qué país es el alfabeto moderno 'mkhedruli'?", "« Mkhédrouli » est l'alphabet de quel pays ?", "מחדרוֹלי הוא האלפבית המודרני של איזו מדינה?"),
            correct: sLoc("Georgia", "Gruzja", "Georgien", "Georgia", "Géorgie", "גאורגיה"),
            distractors: [
                sLoc("Armenia", "Armenia", "Armenien", "Armenia", "Arménie", "ארמניה"),
                sLoc("Ethiopia", "Etiopia", "Äthiopien", "Etiopía", "Éthiopie", "אתיופיה"),
                sLoc("Greece", "Grecja", "Griechenland", "Grecia", "Grèce", "יוון")
            ],
            note: sLoc("One of three historic Georgian scripts (Asomtavruli, Nuskhuri, Mkhedruli).", "Jedno z trzech historycznych pism gruzińskich.", "Eine der drei historischen Schriften Georgiens.", "Una de las tres escrituras históricas georgianas.", "L'une des trois écritures géorgiennes.", "אחד משלושת הכתבים ההיסטוריים של גאורגיה.")),
        scSingle("g15", [.godlike], .scriptRecognition, "prompt_script_identify",
            expr: sAll(fsi("කාලය • විද්‍යාව")), prompt: sAll(fsi("කාලය • විද්‍යාව")),
            correct: nSinhala, distractors: [nMalayalam, nKannada, nTamil],
            note: sLoc("Sinhala letters evolved curvy shapes suited to palm-leaf engraving.", "Zaokrąglony kształt dopasowany do rycia w liściach palmowych.", "Geschwungene Form für Palmblätter.", "Formas curvas adaptadas a hojas de palma.", "Formes courbes pour gravure sur palmier.", "צורות עגולות שהותאמו לחריטה על עלי דקל.")),
        scSingle("g16", [.godlike], .scriptRecognition, "prompt_script_identify",
            expr: sAll(fsi("សិល្បៈ • វិទ្យាសាស្ត្រ")), prompt: sAll(fsi("សិល្បៈ • វិទ្យាសាស្ត្រ")),
            correct: nKhmer, distractors: [nLao, nThai, nMyanmar],
            note: sLoc("Khmer carries subscript stacked consonants and one of the largest alphabets.", "Khmerskie ma podpięte spółgłoski i ogromny zestaw znaków.", "Khmer besitzt untergestellte Konsonanten.", "El jemer apila consonantes subscritas.", "Le khmer empile des consonnes souscrites.", "לחמרית עיצורים תת-שורתיים ומאגר אותיות גדול במיוחד."))
    ]

    // MARK: - 58. World Writing Systems Generator

    func generateWritingSystems(level: GameLevel, maxTime: Double) -> Question {
        let pool = writingSystemsPool(for: level)
        let item = pool.randomElement() ?? Self.writingSystemStorage[0]
        return makeWritingSystemQuestion(from: item, maxTime: maxTime)
    }

    func makeWritingSystemQuestion(from item: WritingSystemItem, maxTime: Double) -> Question {
        let lang = currentPreferredLanguageCode()
        let promptText = item.prompts[lang] ?? item.prompts["en"] ?? localizedWritingExpression(for: item)
        let subtext = NSLocalizedString(item.subtextKey, comment: "World writing systems prompt")

        switch item.mode {
        case .singleChoice(let correctDict, let distractorDicts):
            let correctText = correctDict[lang] ?? correctDict["en"] ?? ""
            let distractors = distractorDicts.map { $0[lang] ?? $0["en"] ?? "" }.shuffled()
            let options = makeStringOptions(correct: correctText, distractors: distractors)
            let correctIdx = options.firstIndex(of: correctText) ?? 0
            return Question(
                itemKey: item.key,
                text: promptText,
                subtext: subtext,
                options: options,
                correctIndex: correctIdx,
                maxTime: maxTime
            )

        case .multiSelect(let correctOptions, let distractorOptions):
            let correctLoc = correctOptions.map { $0[lang] ?? $0["en"] ?? "" }
            let distractorLoc = distractorOptions.map { $0[lang] ?? $0["en"] ?? "" }

            let minCorrect = max(1, 4 - distractorLoc.count)
            let maxCorrect = min(4, correctLoc.count)
            let validCounts = Array(minCorrect...max(minCorrect, maxCorrect))
            let desiredCorrect = validCounts.randomElement() ?? minCorrect

            let chosenCorrect = Array(correctLoc.shuffled().prefix(desiredCorrect))
            let neededDistractors = 4 - chosenCorrect.count
            let chosenDistractors = Array(distractorLoc.shuffled().prefix(neededDistractors))

            var combined: [(String, Bool)] = chosenCorrect.map { ($0, true) } + chosenDistractors.map { ($0, false) }
            combined.shuffle()

            let options = combined.map(\.0)
            var correctIndices = Set<Int>()
            for (idx, entry) in combined.enumerated() where entry.1 {
                correctIndices.insert(idx)
            }

            return Question(
                itemKey: item.key,
                text: promptText,
                subtext: subtext,
                options: options,
                correctIndex: correctIndices.sorted().first ?? 0,
                maxTime: maxTime * 1.25,
                interactionMode: .multiSelect(correctIndices: correctIndices)
            )
        }
    }
}
