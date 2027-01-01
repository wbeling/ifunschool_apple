import Foundation

// MARK: - Game 78: Guess the Spoken Language (32 Languages × 4 Phrases = 128 Prompts)

enum SpokenLanguageFamily: String, CaseIterable, Equatable {
    case romance
    case germanic
    case slavic
    case otherEuropean
    case middleEastTurkic
    case eastAsian
    case southSEAsian

    var names: [String: String] {
        switch self {
        case .romance:
            return ["en": "Romance", "pl": "Romańskie", "de": "Romanisch", "es": "Romances", "fr": "Romanes", "he": "רומאניות"]
        case .germanic:
            return ["en": "Germanic", "pl": "Germańskie", "de": "Germanisch", "es": "Germánicas", "fr": "Germaniques", "he": "גרמאניות"]
        case .slavic:
            return ["en": "Slavic", "pl": "Słowiańskie", "de": "Slawisch", "es": "Eslavas", "fr": "Slaves", "he": "סלאביות"]
        case .otherEuropean:
            return ["en": "European (Other)", "pl": "Europejskie (inne)", "de": "Europäisch (Sonstige)", "es": "Europeas (otras)", "fr": "Européennes (autres)", "he": "אירופיות (אחרות)"]
        case .middleEastTurkic:
            return ["en": "Semitic & Turkic", "pl": "Semickie i tureckie", "de": "Semitisch & Türkisch", "es": "Semíticas y túrquicas", "fr": "Sémitiques et turques", "he": "שמיות וטורקיות"]
        case .eastAsian:
            return ["en": "East Asian", "pl": "Azja Wschodnia", "de": "Ostasiatisch", "es": "Asia Oriental", "fr": "Asie de l’Est", "he": "מזרח אסיה"]
        case .southSEAsian:
            return ["en": "South & SE Asian", "pl": "Azja Płd. i Płd.-Wsch.", "de": "Süd-/Südostasien", "es": "Asia del Sur / SE", "fr": "Asie du Sud / SE", "he": "דרום ודרום-מזרח אסיה"]
        }
    }
}

struct SpokenPhrase: Equatable {
    let nativeText: String
    let isGreeting: Bool
    let meaning: [String: String]
}

struct SpokenLanguageItem {
    let key: String
    let bcp47: String
    let names: [String: String]
    let family: SpokenLanguageFamily
    let minLevel: GameLevel
    let phrases: [SpokenPhrase]
}

private func slLoc(
    _ en: String,
    pl: String,
    de: String,
    es: String,
    fr: String,
    he: String
) -> [String: String] {
    ["en": en, "pl": pl, "de": de, "es": es, "fr": fr, "he": he]
}

private func slP(_ native: String, greeting: Bool, _ en: String, pl: String, de: String, es: String, fr: String, he: String) -> SpokenPhrase {
    SpokenPhrase(nativeText: native, isGreeting: greeting, meaning: slLoc(en, pl: pl, de: de, es: es, fr: fr, he: he))
}

private func slMeaningHello() -> [String: String] {
    slLoc("Hello, how are you?", pl: "Cześć, jak się masz?", de: "Hallo, wie geht es dir?", es: "Hola, ¿cómo estás?", fr: "Bonjour, comment vas-tu ?", he: "שלום, מה שלומך?")
}

private func slMeaningThanks() -> [String: String] {
    slLoc("Thank you very much!", pl: "Bardzo dziękuję!", de: "Vielen Dank!", es: "¡Muchas gracias!", fr: "Merci beaucoup !", he: "תודה רבה!")
}

private func slMeaningWeather() -> [String: String] {
    slLoc("The weather is very nice today.", pl: "Pogoda jest dzisiaj bardzo ładna.", de: "Das Wetter ist heute sehr schön.", es: "Hoy hace muy buen tiempo.", fr: "Il fait très beau aujourd’hui.", he: "מזג האוויר יפה מאוד היום.")
}

private func slMeaningTrain() -> [String: String] {
    slLoc("The train arrives in five minutes.", pl: "Pociąg przyjeżdża za pięć minut.", de: "Der Zug kommt in fünf Minuten.", es: "El tren llega en cinco minutos.", fr: "Le train arrive dans cinq minutes.", he: "הרכבת מגיעה בעוד חמש דקות.")
}

// MARK: - QuestionGenerator Extension

extension QuestionGenerator {

    private func slangLangCode() -> String {
        let code = Locale.preferredLanguages.first?.lowercased() ?? "en"
        for lang in ["pl", "de", "es", "fr", "he", "en"] {
            if code.hasPrefix(lang) { return lang }
        }
        return "en"
    }

    private func slangLocalized(_ key: String, fallback: String) -> String {
        let v = NSLocalizedString(key, comment: "")
        return v != key ? v : fallback
    }

    func localizedSpokenLanguageName(for item: SpokenLanguageItem) -> String {
        let lang = slangLangCode()
        return item.names[lang] ?? item.names["en"] ?? item.key
    }

    func localizedSpokenLanguageFamily(_ family: SpokenLanguageFamily) -> String {
        let lang = slangLangCode()
        return family.names[lang] ?? family.names["en"] ?? family.rawValue
    }

    private func localizedPhraseMeaning(_ phrase: SpokenPhrase) -> String {
        let lang = slangLangCode()
        return phrase.meaning[lang] ?? phrase.meaning["en"] ?? ""
    }

    func localizedSpokenLanguageDetails(for item: SpokenLanguageItem) -> [String] {
        var details = [localizedSpokenLanguageFamily(item.family)]
        if let greeting = item.phrases.first(where: { $0.isGreeting }) {
            details.append("\(greeting.nativeText) — \(localizedPhraseMeaning(greeting))")
        }
        if let sentence = item.phrases.first(where: { !$0.isGreeting }) {
            details.append("\(sentence.nativeText) — \(localizedPhraseMeaning(sentence))")
        }
        return details
    }

    // MARK: - 32 Apple-TTS Languages × 4 Phrases (= 128 Spoken Prompts)

    private static let spokenLanguagesCatalog: [SpokenLanguageItem] = [
        // ── Beginner (10 iconic global languages) ──
        SpokenLanguageItem(
            key: "slang_en", bcp47: "en-GB",
            names: slLoc("English", pl: "Angielski", de: "Englisch", es: "Inglés", fr: "Anglais", he: "אנגלית"),
            family: .germanic, minLevel: .beginner,
            phrases: [
                SpokenPhrase(nativeText: "Hello, how are you today?", isGreeting: true, meaning: slMeaningHello()),
                SpokenPhrase(nativeText: "Thank you very much!", isGreeting: true, meaning: slMeaningThanks()),
                SpokenPhrase(nativeText: "The weather is very nice today.", isGreeting: false, meaning: slMeaningWeather()),
                SpokenPhrase(nativeText: "The train arrives in five minutes.", isGreeting: false, meaning: slMeaningTrain())
            ]
        ),
        SpokenLanguageItem(
            key: "slang_es", bcp47: "es-ES",
            names: slLoc("Spanish", pl: "Hiszpański", de: "Spanisch", es: "Español", fr: "Espagnol", he: "ספרדית"),
            family: .romance, minLevel: .beginner,
            phrases: [
                SpokenPhrase(nativeText: "Hola, ¿cómo estás hoy?", isGreeting: true, meaning: slMeaningHello()),
                SpokenPhrase(nativeText: "¡Muchas gracias!", isGreeting: true, meaning: slMeaningThanks()),
                SpokenPhrase(nativeText: "Hoy hace muy buen tiempo.", isGreeting: false, meaning: slMeaningWeather()),
                SpokenPhrase(nativeText: "El tren llega en cinco minutos.", isGreeting: false, meaning: slMeaningTrain())
            ]
        ),
        SpokenLanguageItem(
            key: "slang_fr", bcp47: "fr-FR",
            names: slLoc("French", pl: "Francuski", de: "Französisch", es: "Francés", fr: "Français", he: "צרפתית"),
            family: .romance, minLevel: .beginner,
            phrases: [
                SpokenPhrase(nativeText: "Bonjour, comment allez-vous ?", isGreeting: true, meaning: slMeaningHello()),
                SpokenPhrase(nativeText: "Merci beaucoup !", isGreeting: true, meaning: slMeaningThanks()),
                SpokenPhrase(nativeText: "Il fait très beau aujourd’hui.", isGreeting: false, meaning: slMeaningWeather()),
                SpokenPhrase(nativeText: "Le train arrive dans cinq minutes.", isGreeting: false, meaning: slMeaningTrain())
            ]
        ),
        SpokenLanguageItem(
            key: "slang_de", bcp47: "de-DE",
            names: slLoc("German", pl: "Niemiecki", de: "Deutsch", es: "Alemán", fr: "Allemand", he: "גרמנית"),
            family: .germanic, minLevel: .beginner,
            phrases: [
                SpokenPhrase(nativeText: "Hallo, wie geht es dir?", isGreeting: true, meaning: slMeaningHello()),
                SpokenPhrase(nativeText: "Vielen Dank!", isGreeting: true, meaning: slMeaningThanks()),
                SpokenPhrase(nativeText: "Das Wetter ist heute sehr schön.", isGreeting: false, meaning: slMeaningWeather()),
                SpokenPhrase(nativeText: "Der Zug kommt in fünf Minuten an.", isGreeting: false, meaning: slMeaningTrain())
            ]
        ),
        SpokenLanguageItem(
            key: "slang_it", bcp47: "it-IT",
            names: slLoc("Italian", pl: "Włoski", de: "Italienisch", es: "Italiano", fr: "Italien", he: "איטלקית"),
            family: .romance, minLevel: .beginner,
            phrases: [
                SpokenPhrase(nativeText: "Ciao, come stai oggi?", isGreeting: true, meaning: slMeaningHello()),
                SpokenPhrase(nativeText: "Grazie mille!", isGreeting: true, meaning: slMeaningThanks()),
                SpokenPhrase(nativeText: "Oggi c’è davvero un bel tempo.", isGreeting: false, meaning: slMeaningWeather()),
                SpokenPhrase(nativeText: "Il treno arriva tra cinque minuti.", isGreeting: false, meaning: slMeaningTrain())
            ]
        ),
        SpokenLanguageItem(
            key: "slang_ja", bcp47: "ja-JP",
            names: slLoc("Japanese", pl: "Japoński", de: "Japanisch", es: "Japonés", fr: "Japonais", he: "יפנית"),
            family: .eastAsian, minLevel: .beginner,
            phrases: [
                SpokenPhrase(nativeText: "こんにちは、お元気ですか？", isGreeting: true, meaning: slMeaningHello()),
                SpokenPhrase(nativeText: "ありがとうございます！", isGreeting: true, meaning: slMeaningThanks()),
                SpokenPhrase(nativeText: "今日はとてもいい天気です。", isGreeting: false, meaning: slMeaningWeather()),
                SpokenPhrase(nativeText: "電車は五分後に到着します。", isGreeting: false, meaning: slMeaningTrain())
            ]
        ),
        SpokenLanguageItem(
            key: "slang_ru", bcp47: "ru-RU",
            names: slLoc("Russian", pl: "Rosyjski", de: "Russisch", es: "Ruso", fr: "Russe", he: "רוסית"),
            family: .slavic, minLevel: .beginner,
            phrases: [
                SpokenPhrase(nativeText: "Привет, как у тебя дела?", isGreeting: true, meaning: slMeaningHello()),
                SpokenPhrase(nativeText: "Большое спасибо!", isGreeting: true, meaning: slMeaningThanks()),
                SpokenPhrase(nativeText: "Сегодня очень хорошая погода.", isGreeting: false, meaning: slMeaningWeather()),
                SpokenPhrase(nativeText: "Поезд прибывает через пять минут.", isGreeting: false, meaning: slMeaningTrain())
            ]
        ),
        SpokenLanguageItem(
            key: "slang_ar", bcp47: "ar-SA",
            names: slLoc("Arabic", pl: "Arabski", de: "Arabisch", es: "Árabe", fr: "Arabe", he: "ערבית"),
            family: .middleEastTurkic, minLevel: .beginner,
            phrases: [
                SpokenPhrase(nativeText: "مرحباً، كيف حالك اليوم؟", isGreeting: true, meaning: slMeaningHello()),
                SpokenPhrase(nativeText: "شكراً جزيلاً لك!", isGreeting: true, meaning: slMeaningThanks()),
                SpokenPhrase(nativeText: "الطقس جميل جداً اليوم.", isGreeting: false, meaning: slMeaningWeather()),
                SpokenPhrase(nativeText: "يصل القطار بعد خمس دقائق.", isGreeting: false, meaning: slMeaningTrain())
            ]
        ),
        SpokenLanguageItem(
            key: "slang_zh_cn", bcp47: "zh-CN",
            names: slLoc("Mandarin Chinese", pl: "Chiński (mandaryński)", de: "Chinesisch (Mandarin)", es: "Chino mandarín", fr: "Chinois mandarin", he: "סינית (מנדרינית)"),
            family: .eastAsian, minLevel: .beginner,
            phrases: [
                SpokenPhrase(nativeText: "你好，你今天怎么样？", isGreeting: true, meaning: slMeaningHello()),
                SpokenPhrase(nativeText: "非常感谢你！", isGreeting: true, meaning: slMeaningThanks()),
                SpokenPhrase(nativeText: "今天天气非常好。", isGreeting: false, meaning: slMeaningWeather()),
                SpokenPhrase(nativeText: "火车五分钟后到达。", isGreeting: false, meaning: slMeaningTrain())
            ]
        ),
        SpokenLanguageItem(
            key: "slang_pl", bcp47: "pl-PL",
            names: slLoc("Polish", pl: "Polski", de: "Polnisch", es: "Polaco", fr: "Polonais", he: "פולנית"),
            family: .slavic, minLevel: .beginner,
            phrases: [
                SpokenPhrase(nativeText: "Cześć, jak się dzisiaj masz?", isGreeting: true, meaning: slMeaningHello()),
                SpokenPhrase(nativeText: "Bardzo dziękuję!", isGreeting: true, meaning: slMeaningThanks()),
                SpokenPhrase(nativeText: "Pogoda jest dzisiaj bardzo ładna.", isGreeting: false, meaning: slMeaningWeather()),
                SpokenPhrase(nativeText: "Pociąg przyjeżdża za pięć minut.", isGreeting: false, meaning: slMeaningTrain())
            ]
        ),

        // ── Easy (+6 = 16) ──
        SpokenLanguageItem(
            key: "slang_pt", bcp47: "pt-BR",
            names: slLoc("Portuguese", pl: "Portugalski", de: "Portugiesisch", es: "Portugués", fr: "Portugais", he: "פורטוגזית"),
            family: .romance, minLevel: .easy,
            phrases: [
                SpokenPhrase(nativeText: "Olá, tudo bem com você?", isGreeting: true, meaning: slMeaningHello()),
                SpokenPhrase(nativeText: "Muito obrigado!", isGreeting: true, meaning: slMeaningThanks()),
                SpokenPhrase(nativeText: "O tempo está muito bom hoje.", isGreeting: false, meaning: slMeaningWeather()),
                SpokenPhrase(nativeText: "O trem chega em cinco minutos.", isGreeting: false, meaning: slMeaningTrain())
            ]
        ),
        SpokenLanguageItem(
            key: "slang_ko", bcp47: "ko-KR",
            names: slLoc("Korean", pl: "Koreański", de: "Koreanisch", es: "Coreano", fr: "Coréen", he: "קוריאנית"),
            family: .eastAsian, minLevel: .easy,
            phrases: [
                SpokenPhrase(nativeText: "안녕하세요, 오늘 어떠세요?", isGreeting: true, meaning: slMeaningHello()),
                SpokenPhrase(nativeText: "정말 감사합니다!", isGreeting: true, meaning: slMeaningThanks()),
                SpokenPhrase(nativeText: "오늘 날씨가 아주 좋습니다.", isGreeting: false, meaning: slMeaningWeather()),
                SpokenPhrase(nativeText: "기차가 오 분 후에 도착합니다.", isGreeting: false, meaning: slMeaningTrain())
            ]
        ),
        SpokenLanguageItem(
            key: "slang_hi", bcp47: "hi-IN",
            names: slLoc("Hindi", pl: "Hindi", de: "Hindi", es: "Hindi", fr: "Hindi", he: "הינדי"),
            family: .southSEAsian, minLevel: .easy,
            phrases: [
                SpokenPhrase(nativeText: "नमस्ते, आप कैसे हैं?", isGreeting: true, meaning: slMeaningHello()),
                SpokenPhrase(nativeText: "आपका बहुत धन्यवाद!", isGreeting: true, meaning: slMeaningThanks()),
                SpokenPhrase(nativeText: "आज मौसम बहुत सुहावना है।", isGreeting: false, meaning: slMeaningWeather()),
                SpokenPhrase(nativeText: "ट्रेन पाँच मिनट में आएगी।", isGreeting: false, meaning: slMeaningTrain())
            ]
        ),
        SpokenLanguageItem(
            key: "slang_tr", bcp47: "tr-TR",
            names: slLoc("Turkish", pl: "Turecki", de: "Türkisch", es: "Turco", fr: "Turc", he: "טורקית"),
            family: .middleEastTurkic, minLevel: .easy,
            phrases: [
                SpokenPhrase(nativeText: "Merhaba, bugün nasılsın?", isGreeting: true, meaning: slMeaningHello()),
                SpokenPhrase(nativeText: "Çok teşekkür ederim!", isGreeting: true, meaning: slMeaningThanks()),
                SpokenPhrase(nativeText: "Bugün hava çok güzel.", isGreeting: false, meaning: slMeaningWeather()),
                SpokenPhrase(nativeText: "Tren beş dakika içinde geliyor.", isGreeting: false, meaning: slMeaningTrain())
            ]
        ),
        SpokenLanguageItem(
            key: "slang_el", bcp47: "el-GR",
            names: slLoc("Greek", pl: "Grecki", de: "Griechisch", es: "Griego", fr: "Grec", he: "יוונית"),
            family: .otherEuropean, minLevel: .easy,
            phrases: [
                SpokenPhrase(nativeText: "Γεια σου, τι κάνεις σήμερα;", isGreeting: true, meaning: slMeaningHello()),
                SpokenPhrase(nativeText: "Ευχαριστώ πολύ!", isGreeting: true, meaning: slMeaningThanks()),
                SpokenPhrase(nativeText: "Ο καιρός είναι πολύ ωραίος σήμερα.", isGreeting: false, meaning: slMeaningWeather()),
                SpokenPhrase(nativeText: "Το τρένο φτάνει σε πέντε λεπτά.", isGreeting: false, meaning: slMeaningTrain())
            ]
        ),
        SpokenLanguageItem(
            key: "slang_nl", bcp47: "nl-NL",
            names: slLoc("Dutch", pl: "Niderlandzki", de: "Niederländisch", es: "Neerlandés", fr: "Néerlandais", he: "הולנדית"),
            family: .germanic, minLevel: .easy,
            phrases: [
                SpokenPhrase(nativeText: "Hallo, hoe gaat het vandaag?", isGreeting: true, meaning: slMeaningHello()),
                SpokenPhrase(nativeText: "Heel erg bedankt!", isGreeting: true, meaning: slMeaningThanks()),
                SpokenPhrase(nativeText: "Het weer is vandaag erg mooi.", isGreeting: false, meaning: slMeaningWeather()),
                SpokenPhrase(nativeText: "De trein komt over vijf minuten.", isGreeting: false, meaning: slMeaningTrain())
            ]
        ),

        // ── Medium (+6 = 22) ──
        SpokenLanguageItem(
            key: "slang_sv", bcp47: "sv-SE",
            names: slLoc("Swedish", pl: "Szwedzki", de: "Schwedisch", es: "Sueco", fr: "Suédois", he: "שוודית"),
            family: .germanic, minLevel: .medium,
            phrases: [
                SpokenPhrase(nativeText: "Hej, hur mår du idag?", isGreeting: true, meaning: slMeaningHello()),
                SpokenPhrase(nativeText: "Tack så mycket!", isGreeting: true, meaning: slMeaningThanks()),
                SpokenPhrase(nativeText: "Vädret är väldigt fint idag.", isGreeting: false, meaning: slMeaningWeather()),
                SpokenPhrase(nativeText: "Tåget kommer om fem minuter.", isGreeting: false, meaning: slMeaningTrain())
            ]
        ),
        SpokenLanguageItem(
            key: "slang_nb", bcp47: "nb-NO",
            names: slLoc("Norwegian", pl: "Norweski", de: "Norwegisch", es: "Noruego", fr: "Norvégien", he: "נורווגית"),
            family: .germanic, minLevel: .medium,
            phrases: [
                SpokenPhrase(nativeText: "Hei, hvordan har du det i dag?", isGreeting: true, meaning: slMeaningHello()),
                SpokenPhrase(nativeText: "Tusen takk!", isGreeting: true, meaning: slMeaningThanks()),
                SpokenPhrase(nativeText: "Været er veldig fint i dag.", isGreeting: false, meaning: slMeaningWeather()),
                SpokenPhrase(nativeText: "Toget kommer om fem minutter.", isGreeting: false, meaning: slMeaningTrain())
            ]
        ),
        SpokenLanguageItem(
            key: "slang_cs", bcp47: "cs-CZ",
            names: slLoc("Czech", pl: "Czeski", de: "Tschechisch", es: "Checo", fr: "Tchèque", he: "צ׳כית"),
            family: .slavic, minLevel: .medium,
            phrases: [
                SpokenPhrase(nativeText: "Ahoj, jak se dneska máš?", isGreeting: true, meaning: slMeaningHello()),
                SpokenPhrase(nativeText: "Moc děkuji!", isGreeting: true, meaning: slMeaningThanks()),
                SpokenPhrase(nativeText: "Dnes je opravdu krásné počasí.", isGreeting: false, meaning: slMeaningWeather()),
                SpokenPhrase(nativeText: "Vlak přijede za pět minut.", isGreeting: false, meaning: slMeaningTrain())
            ]
        ),
        SpokenLanguageItem(
            key: "slang_he", bcp47: "he-IL",
            names: slLoc("Hebrew", pl: "Hebrajski", de: "Hebräisch", es: "Hebreo", fr: "Hébreu", he: "עברית"),
            family: .middleEastTurkic, minLevel: .medium,
            phrases: [
                SpokenPhrase(nativeText: "שלום, מה שלומך היום?", isGreeting: true, meaning: slMeaningHello()),
                SpokenPhrase(nativeText: "תודה רבה לך!", isGreeting: true, meaning: slMeaningThanks()),
                SpokenPhrase(nativeText: "מזג האוויר יפה מאוד היום.", isGreeting: false, meaning: slMeaningWeather()),
                SpokenPhrase(nativeText: "הרכבת מגיעה בעוד חמש דקות.", isGreeting: false, meaning: slMeaningTrain())
            ]
        ),
        SpokenLanguageItem(
            key: "slang_th", bcp47: "th-TH",
            names: slLoc("Thai", pl: "Tajski", de: "Thailändisch", es: "Tailandés", fr: "Thaï", he: "תאית"),
            family: .southSEAsian, minLevel: .medium,
            phrases: [
                SpokenPhrase(nativeText: "สวัสดีครับ วันนี้สบายดีไหม?", isGreeting: true, meaning: slMeaningHello()),
                SpokenPhrase(nativeText: "ขอบคุณมากครับ!", isGreeting: true, meaning: slMeaningThanks()),
                SpokenPhrase(nativeText: "วันนี้อากาศดีมากเลย", isGreeting: false, meaning: slMeaningWeather()),
                SpokenPhrase(nativeText: "รถไฟจะมาถึงในอีกห้านาที", isGreeting: false, meaning: slMeaningTrain())
            ]
        ),
        SpokenLanguageItem(
            key: "slang_vi", bcp47: "vi-VN",
            names: slLoc("Vietnamese", pl: "Wietnamski", de: "Vietnamesisch", es: "Vietnamita", fr: "Vietnamien", he: "וייטנאמית"),
            family: .southSEAsian, minLevel: .medium,
            phrases: [
                SpokenPhrase(nativeText: "Xin chào, hôm nay bạn khỏe không?", isGreeting: true, meaning: slMeaningHello()),
                SpokenPhrase(nativeText: "Cảm ơn bạn rất nhiều!", isGreeting: true, meaning: slMeaningThanks()),
                SpokenPhrase(nativeText: "Hôm nay thời tiết rất đẹp.", isGreeting: false, meaning: slMeaningWeather()),
                SpokenPhrase(nativeText: "Tàu sẽ đến trong năm phút nữa.", isGreeting: false, meaning: slMeaningTrain())
            ]
        ),

        // ── Hard (+4 = 26) ──
        SpokenLanguageItem(
            key: "slang_da", bcp47: "da-DK",
            names: slLoc("Danish", pl: "Duński", de: "Dänisch", es: "Danés", fr: "Danois", he: "דנית"),
            family: .germanic, minLevel: .hard,
            phrases: [
                SpokenPhrase(nativeText: "Hej, hvordan har du det i dag?", isGreeting: true, meaning: slMeaningHello()),
                SpokenPhrase(nativeText: "Mange tak skal du have!", isGreeting: true, meaning: slMeaningThanks()),
                SpokenPhrase(nativeText: "Vejret er rigtig dejligt i dag.", isGreeting: false, meaning: slMeaningWeather()),
                SpokenPhrase(nativeText: "Toget ankommer om fem minutter.", isGreeting: false, meaning: slMeaningTrain())
            ]
        ),
        SpokenLanguageItem(
            key: "slang_fi", bcp47: "fi-FI",
            names: slLoc("Finnish", pl: "Fiński", de: "Finnisch", es: "Finés", fr: "Finnois", he: "פינית"),
            family: .otherEuropean, minLevel: .hard,
            phrases: [
                SpokenPhrase(nativeText: "Hei, mitä sinulle kuuluu?", isGreeting: true, meaning: slMeaningHello()),
                SpokenPhrase(nativeText: "Kiitos paljon!", isGreeting: true, meaning: slMeaningThanks()),
                SpokenPhrase(nativeText: "Sää on tänään todella kaunis.", isGreeting: false, meaning: slMeaningWeather()),
                SpokenPhrase(nativeText: "Juna saapuu viiden minuutin päästä.", isGreeting: false, meaning: slMeaningTrain())
            ]
        ),
        SpokenLanguageItem(
            key: "slang_hu", bcp47: "hu-HU",
            names: slLoc("Hungarian", pl: "Węgierski", de: "Ungarisch", es: "Húngaro", fr: "Hongrois", he: "הונגרית"),
            family: .otherEuropean, minLevel: .hard,
            phrases: [
                SpokenPhrase(nativeText: "Szia, hogy vagy ma?", isGreeting: true, meaning: slMeaningHello()),
                SpokenPhrase(nativeText: "Köszönöm szépen!", isGreeting: true, meaning: slMeaningThanks()),
                SpokenPhrase(nativeText: "Ma nagyon szép az időjárás.", isGreeting: false, meaning: slMeaningWeather()),
                SpokenPhrase(nativeText: "A vonat öt perc múlva érkezik.", isGreeting: false, meaning: slMeaningTrain())
            ]
        ),
        SpokenLanguageItem(
            key: "slang_id", bcp47: "id-ID",
            names: slLoc("Indonesian", pl: "Indonezyjski", de: "Indonesisch", es: "Indonesio", fr: "Indonésien", he: "אינדונזית"),
            family: .southSEAsian, minLevel: .hard,
            phrases: [
                SpokenPhrase(nativeText: "Halo, apa kabar hari ini?", isGreeting: true, meaning: slMeaningHello()),
                SpokenPhrase(nativeText: "Terima kasih banyak!", isGreeting: true, meaning: slMeaningThanks()),
                SpokenPhrase(nativeText: "Cuaca hari ini sangat cerah.", isGreeting: false, meaning: slMeaningWeather()),
                SpokenPhrase(nativeText: "Kereta tiba dalam lima menit.", isGreeting: false, meaning: slMeaningTrain())
            ]
        ),

        // ── Ultimate (+4 = 30) ──
        SpokenLanguageItem(
            key: "slang_uk", bcp47: "uk-UA",
            names: slLoc("Ukrainian", pl: "Ukraiński", de: "Ukrainisch", es: "Ucraniano", fr: "Ukrainien", he: "אוקראינית"),
            family: .slavic, minLevel: .ultimate,
            phrases: [
                SpokenPhrase(nativeText: "Привіт, як у тебе справи?", isGreeting: true, meaning: slMeaningHello()),
                SpokenPhrase(nativeText: "Дуже дякую!", isGreeting: true, meaning: slMeaningThanks()),
                SpokenPhrase(nativeText: "Сьогодні дуже гарна погода.", isGreeting: false, meaning: slMeaningWeather()),
                SpokenPhrase(nativeText: "Потяг прибуває за п’ять хвилин.", isGreeting: false, meaning: slMeaningTrain())
            ]
        ),
        SpokenLanguageItem(
            key: "slang_ro", bcp47: "ro-RO",
            names: slLoc("Romanian", pl: "Rumuński", de: "Rumänisch", es: "Rumano", fr: "Roumain", he: "רומנית"),
            family: .romance, minLevel: .ultimate,
            phrases: [
                SpokenPhrase(nativeText: "Bună, ce mai faci astăzi?", isGreeting: true, meaning: slMeaningHello()),
                SpokenPhrase(nativeText: "Mulțumesc foarte mult!", isGreeting: true, meaning: slMeaningThanks()),
                SpokenPhrase(nativeText: "Vremea este foarte frumoasă azi.", isGreeting: false, meaning: slMeaningWeather()),
                SpokenPhrase(nativeText: "Trenul sosește în cinci minute.", isGreeting: false, meaning: slMeaningTrain())
            ]
        ),
        SpokenLanguageItem(
            key: "slang_sk", bcp47: "sk-SK",
            names: slLoc("Slovak", pl: "Słowacki", de: "Slowakisch", es: "Eslovaco", fr: "Slovaque", he: "סלובקית"),
            family: .slavic, minLevel: .ultimate,
            phrases: [
                SpokenPhrase(nativeText: "Ahoj, ako sa dnes máš?", isGreeting: true, meaning: slMeaningHello()),
                SpokenPhrase(nativeText: "Ďakujem veľmi pekne!", isGreeting: true, meaning: slMeaningThanks()),
                SpokenPhrase(nativeText: "Dnes je naozaj pekné počasie.", isGreeting: false, meaning: slMeaningWeather()),
                SpokenPhrase(nativeText: "Vlak príde o päť minút.", isGreeting: false, meaning: slMeaningTrain())
            ]
        ),
        SpokenLanguageItem(
            key: "slang_hr", bcp47: "hr-HR",
            names: slLoc("Croatian", pl: "Chorwacki", de: "Kroatisch", es: "Croata", fr: "Croate", he: "קרואטית"),
            family: .slavic, minLevel: .ultimate,
            phrases: [
                SpokenPhrase(nativeText: "Bok, kako si danas?", isGreeting: true, meaning: slMeaningHello()),
                SpokenPhrase(nativeText: "Hvala vam puno!", isGreeting: true, meaning: slMeaningThanks()),
                SpokenPhrase(nativeText: "Danas je jako lijepo vrijeme.", isGreeting: false, meaning: slMeaningWeather()),
                SpokenPhrase(nativeText: "Vlak stiže za pet minuta.", isGreeting: false, meaning: slMeaningTrain())
            ]
        ),

        // ── Godlike (+2 = 32) ──
        SpokenLanguageItem(
            key: "slang_ca", bcp47: "ca-ES",
            names: slLoc("Catalan", pl: "Kataloński", de: "Katalanisch", es: "Catalán", fr: "Catalan", he: "קטלאנית"),
            family: .romance, minLevel: .godlike,
            phrases: [
                SpokenPhrase(nativeText: "Hola, com estàs avui?", isGreeting: true, meaning: slMeaningHello()),
                SpokenPhrase(nativeText: "Moltes gràcies!", isGreeting: true, meaning: slMeaningThanks()),
                SpokenPhrase(nativeText: "Avui fa molt bon temps.", isGreeting: false, meaning: slMeaningWeather()),
                SpokenPhrase(nativeText: "El tren arriba d’aquí a cinc minuts.", isGreeting: false, meaning: slMeaningTrain())
            ]
        ),
        SpokenLanguageItem(
            key: "slang_yue", bcp47: "zh-HK",
            names: slLoc("Cantonese", pl: "Kantoński", de: "Kantonesisch", es: "Cantonés", fr: "Cantonais", he: "קנטונזית"),
            family: .eastAsian, minLevel: .godlike,
            phrases: [
                SpokenPhrase(nativeText: "你好，你今日點呀？", isGreeting: true, meaning: slMeaningHello()),
                SpokenPhrase(nativeText: "多謝晒你！", isGreeting: true, meaning: slMeaningThanks()),
                SpokenPhrase(nativeText: "今日天氣好好呀。", isGreeting: false, meaning: slMeaningWeather()),
                SpokenPhrase(nativeText: "架車五分鐘後到站。", isGreeting: false, meaning: slMeaningTrain())
            ]
        )
    ]

    // MARK: - Pools & Generators

    var allSpokenLanguageItems: [SpokenLanguageItem] { Self.spokenLanguagesCatalog }

    func spokenLanguagePool(for level: GameLevel) -> [SpokenLanguageItem] {
        Self.spokenLanguagesCatalog.filter { $0.minLevel.rawValue <= level.rawValue }
    }

    private func spokenLanguageRate(for level: GameLevel) -> Float {
        switch level {
        case .beginner: return 0.44
        case .easy: return 0.46
        case .medium: return 0.47
        case .hard: return 0.48
        case .ultimate: return 0.50
        case .godlike: return 0.52
        }
    }

    private func spokenLanguageMaxTime(for level: GameLevel) -> Double {
        switch level {
        case .beginner: return 14
        case .easy: return 14
        case .medium: return 15
        case .hard: return 15
        case .ultimate: return 16
        case .godlike: return 16
        }
    }

    func generateSpokenLanguage(level: GameLevel, maxTime: Double) -> Question {
        let pool = spokenLanguagePool(for: level)
        let item = pool.randomElement() ?? Self.spokenLanguagesCatalog[0]
        return makeSpokenLanguageQuestion(from: item, level: level, maxTime: maxTime)
    }

    func generateSpokenLanguageQuestions(level: GameLevel, playerID: String, count: Int, maxTime: Double) -> [Question] {
        let pool = spokenLanguagePool(for: level)
        let selected = selectPrioritizedItems(pool, keyForItem: { $0.key }, playerID: playerID, count: count)
        var usedCounts: [String: Int] = [:]
        return selected.map { item in
            let seen = usedCounts[item.key, default: 0]
            usedCounts[item.key] = seen + 1
            return makeSpokenLanguageQuestion(from: item, level: level, maxTime: maxTime, phraseVariantIndex: seen)
        }
    }

    func makeSpokenLanguageQuestion(
        from item: SpokenLanguageItem,
        level: GameLevel,
        maxTime: Double,
        phraseVariantIndex: Int? = nil
    ) -> Question {
        let eligiblePhrases: [SpokenPhrase]
        switch level {
        case .beginner, .easy:
            eligiblePhrases = item.phrases.filter { $0.isGreeting }
        case .medium:
            eligiblePhrases = item.phrases
        case .hard, .ultimate, .godlike:
            eligiblePhrases = item.phrases.filter { !$0.isGreeting }
        }
        let phrasePool = eligiblePhrases.isEmpty ? item.phrases : eligiblePhrases
        let phrase: SpokenPhrase
        if let variant = phraseVariantIndex {
            phrase = phrasePool[variant % phrasePool.count]
        } else {
            phrase = phrasePool.randomElement() ?? item.phrases[0]
        }

        let levelPool = spokenLanguagePool(for: level)
        let sameFamPool = levelPool.filter { $0.key != item.key && $0.family == item.family }.shuffled()
        let diffFamPool = levelPool.filter { $0.key != item.key && $0.family != item.family }.shuffled()
        let extraSameFam = Self.spokenLanguagesCatalog.filter { $0.key != item.key && $0.family == item.family }.shuffled()
        let extraAll = Self.spokenLanguagesCatalog.filter { $0.key != item.key }.shuffled()

        let candidates: [SpokenLanguageItem]
        switch level {
        case .beginner, .easy:
            candidates = diffFamPool + sameFamPool + extraAll
        case .medium:
            candidates = Array(sameFamPool.prefix(1)) + diffFamPool + sameFamPool + extraAll
        case .hard, .ultimate, .godlike:
            candidates = sameFamPool + extraSameFam + diffFamPool + extraAll
        }

        let correctName = localizedSpokenLanguageName(for: item)
        var used: Set<String> = [correctName]
        var opts: [String] = [correctName]
        for cand in candidates where opts.count < 4 {
            let nm = localizedSpokenLanguageName(for: cand)
            if !used.contains(nm) {
                used.insert(nm)
                opts.append(nm)
            }
        }
        opts.shuffle()

        let reveal = "\(phrase.nativeText) — \(localizedPhraseMeaning(phrase))"
        return Question(
            itemKey: item.key,
            text: slangLocalized("spoken_lang_prompt", fallback: "Which language is being spoken?"),
            subtext: slangLocalized("spoken_lang_subtext", fallback: "Listen carefully and identify the language"),
            options: opts,
            correctIndex: opts.firstIndex(of: correctName) ?? 0,
            maxTime: spokenLanguageMaxTime(for: level),
            promptImageCaption: reveal,
            audioPrompt: .speech(text: phrase.nativeText, languageCode: item.bcp47, rate: spokenLanguageRate(for: level)),
            autoPlayAudioPrompt: true
        )
    }
}
