import Foundation

// MARK: - Data Units & CS Fundamentals Models (102 items across 6 topics)

enum CSFundamentalTopic: String, CaseIterable, Equatable {
    case dataUnits
    case powersOfTwo
    case fileExtensions
    case httpStatus
    case networking
    case algorithmsDS

    var titles: [String: String] {
        switch self {
        case .dataUnits:
            return ["en": "Data Units & Prefixes", "pl": "Jednostki danych", "de": "Dateneinheiten", "es": "Unidades de datos", "fr": "Unités de données", "he": "יחידות נתונים"]
        case .powersOfTwo:
            return ["en": "Powers of 2 & Limits", "pl": "Potęgi dwójki i limity", "de": "Zweierpotenzen & Grenzen", "es": "Potencias de 2 y límites", "fr": "Puissances de 2 et limites", "he": "חזקות של 2 וגבולות"]
        case .fileExtensions:
            return ["en": "File Extensions", "pl": "Rozszerzenia plików", "de": "Dateiendungen", "es": "Extensiones de archivo", "fr": "Extensions de fichiers", "he": "סיומות קבצים"]
        case .httpStatus:
            return ["en": "HTTP Status Codes", "pl": "Kody statusu HTTP", "de": "HTTP-Statuscodes", "es": "Códigos HTTP", "fr": "Codes d’état HTTP", "he": "קודי סטטוס HTTP"]
        case .networking:
            return ["en": "Network Ports & Protocols", "pl": "Porty i protokoły sieciowe", "de": "Ports & Protokolle", "es": "Puertos y protocolos", "fr": "Ports et protocoles", "he": "פורטים ופרוטוקולים"]
        case .algorithmsDS:
            return ["en": "Data Structures & Big-O", "pl": "Struktury danych i Big-O", "de": "Datenstrukturen & Big-O", "es": "Estructuras y Big-O", "fr": "Structures et Big-O", "he": "מבני נתונים ו-Big-O"]
        }
    }
}

struct CSFundamentalItem {
    let key: String
    let token: String
    let topic: CSFundamentalTopic
    let levels: Set<GameLevel>
    let answers: [String: String]
    let notes: [String: String]
}

private func csLoc(_ en: String, _ pl: String, _ de: String, _ es: String, _ fr: String, _ he: String) -> [String: String] {
    ["en": en, "pl": pl, "de": de, "es": es, "fr": fr, "he": he]
}

// MARK: - QuestionGenerator Extension

extension QuestionGenerator {

    private func csLangCode() -> String {
        let code = Locale.preferredLanguages.first?.lowercased() ?? "en"
        for lang in ["pl", "de", "es", "fr", "he", "en"] {
            if code.hasPrefix(lang) { return lang }
        }
        return "en"
    }

    private func csLocalized(_ key: String, fallback: String) -> String {
        let v = NSLocalizedString(key, comment: "")
        return v != key ? v : fallback
    }

    private func csFormat(_ key: String, fallback: String, _ args: CVarArg...) -> String {
        let template = csLocalized(key, fallback: fallback)
        return String(format: template, arguments: args)
    }

    func localizedCSAnswer(for item: CSFundamentalItem) -> String {
        let lang = csLangCode()
        return item.answers[lang] ?? item.answers["en"] ?? item.key
    }

    func localizedCSNote(for item: CSFundamentalItem) -> String {
        let lang = csLangCode()
        return item.notes[lang] ?? item.notes["en"] ?? ""
    }

    func localizedCSTopic(_ topic: CSFundamentalTopic) -> String {
        let lang = csLangCode()
        return topic.titles[lang] ?? topic.titles["en"] ?? topic.rawValue
    }

    func localizedCSDetails(for item: CSFundamentalItem) -> [String] {
        let note = localizedCSNote(for: item)
        return note.isEmpty ? [] : [note]
    }

    // Complete 102-item CS Fundamentals catalog
    private static let csCatalog: [CSFundamentalItem] = [
        // ── 1. Data Units & Prefixes (16) ────────────────────────────────────
        CSFundamentalItem(
            key: "cs_unit_bit", token: "1 bit", topic: .dataUnits, levels: [.beginner],
            answers: csLoc("Single 0 or 1", "Pojedyncze 0 lub 1", "Einzelnes 0 oder 1", "Un solo 0 o 1", "Un seul 0 ou 1", "0 או 1 בודד"),
            notes: csLoc("Smallest unit of digital information.", "Najmniejsza jednostka informacji cyfrowej.", "Kleinste digitale Informationseinheit.", "Unidad mínima de información digital.", "Plus petite unité d’information.", "יחידת המידע הדיגיטלית הקטנה ביותר.")
        ),
        CSFundamentalItem(
            key: "cs_unit_nibble", token: "1 nibble", topic: .dataUnits, levels: [.easy, .medium],
            answers: csLoc("4 bits (half a byte)", "4 bity (pół bajtu)", "4 Bit (halbes Byte)", "4 bits (medio byte)", "4 bits (demi-octet)", "4 סיביות (חצי בית)"),
            notes: csLoc("Exactly one hexadecimal digit (0–F).", "Dokładnie jedna cyfra szesnastkowa (0–F).", "Genau eine Hexadezimalziffer (0–F).", "Exactamente un dígito hexadecimal.", "Un chiffre hexadécimal exact.", "ספרה הקסדצימלית אחת בדיוק.")
        ),
        CSFundamentalItem(
            key: "cs_unit_byte", token: "1 byte (B)", topic: .dataUnits, levels: [.beginner, .easy],
            answers: csLoc("8 bits", "8 bitów", "8 Bit", "8 bits", "8 bits (1 octet)", "8 סיביות"),
            notes: csLoc("Standard unit storing 256 distinct values (0–255).", "Podstawowa jednostka mieszcząca 256 wartości.", "Standardeinheit mit 256 Werten.", "Unidad con 256 valores distintos.", "Unité standard de 256 valeurs.", "יחידה סטנדרטית של 256 ערכים.")
        ),
        CSFundamentalItem(
            key: "cs_unit_kb", token: "1 KB (SI)", topic: .dataUnits, levels: [.beginner],
            answers: csLoc("1,000 bytes (10³)", "1 000 bajtów (10³)", "1.000 Bytes (10³)", "1.000 bytes (10³)", "1 000 octets (10³)", "1,000 בתים (10³)"),
            notes: csLoc("Decimal kilobyte used by storage makers.", "Dziesiętny kilobajt stosowany przez producentów dysków.", "Dezimal-Kilobyte im SI-System.", "Kilobyte decimal del SI.", "Kilooctet décimal (SI).", "קילובייט עשרוני בתקן SI.")
        ),
        CSFundamentalItem(
            key: "cs_unit_kib", token: "1 KiB (IEC)", topic: .dataUnits, levels: [.medium, .ultimate, .godlike],
            answers: csLoc("1,024 bytes (2¹⁰)", "1 024 bajty (2¹⁰)", "1.024 Bytes (2¹⁰)", "1.024 bytes (2¹⁰)", "1 024 octets (2¹⁰)", "1,024 בתים (2¹⁰)"),
            notes: csLoc("Binary kibibyte = 1,024 bytes (used in RAM & OS math).", "Binarny kibibajt = 1 024 bajty.", "Binäres Kibibyte = 1.024 Bytes.", "Kibibyte binario = 1.024 bytes.", "Kibioctet binaire = 1 024 octets.", "קיבי-בייט בינארי = 1,024 בתים.")
        ),
        CSFundamentalItem(
            key: "cs_unit_mb", token: "1 MB (SI)", topic: .dataUnits, levels: [.beginner],
            answers: csLoc("1,000 KB (10⁶ B)", "1 000 KB (10⁶ B)", "1.000 KB (10⁶ B)", "1.000 KB (10⁶ B)", "1 000 Ko (10⁶ o)", "1,000 KB (10⁶ B)"),
            notes: csLoc("Decimal megabyte — roughly one short photo or minute of MP3.", "Megabajt dziesiętny — np. małe zdjęcie.", "Dezimales Megabyte.", "Megabyte decimal.", "Mégaoctet décimal.", "מגה-בייט עשרוני.")
        ),
        CSFundamentalItem(
            key: "cs_unit_gb", token: "1 GB (SI)", topic: .dataUnits, levels: [.beginner],
            answers: csLoc("1,000 MB (10⁹ B)", "1 000 MB (10⁹ B)", "1.000 MB (10⁹ B)", "1.000 MB (10⁹ B)", "1 000 Mo (10⁹ o)", "1,000 MB (10⁹ B)"),
            notes: csLoc("Decimal gigabyte — about an hour of SD video.", "Gigabajt dziesiętny.", "Dezimales Gigabyte.", "Gigabyte decimal.", "Gigaoctet décimal.", "ג׳יגה-בייט עשרוני.")
        ),
        CSFundamentalItem(
            key: "cs_unit_tb", token: "1 TB (SI)", topic: .dataUnits, levels: [.beginner],
            answers: csLoc("1,000 GB (10¹² B)", "1 000 GB (10¹² B)", "1.000 GB (10¹² B)", "1.000 GB (10¹² B)", "1 000 Go (10¹² o)", "1,000 GB (10¹² B)"),
            notes: csLoc("Decimal terabyte — common laptop SSD size.", "Terabajt dziesiętny — typowy dysk SSD.", "Dezimales Terabyte.", "Terabyte decimal.", "Téraoctet décimal.", "טרה-בייט עשרוני.")
        ),
        CSFundamentalItem(
            key: "cs_unit_pb", token: "1 PB (SI)", topic: .dataUnits, levels: [.easy],
            answers: csLoc("1,000 TB (10¹⁵ B)", "1 000 TB (10¹⁵ B)", "1.000 TB (10¹⁵ B)", "1.000 TB (10¹⁵ B)", "1 000 To (10¹⁵ o)", "1,000 TB (10¹⁵ B)"),
            notes: csLoc("Petabyte — data-center and cloud-archive scale.", "Petabajt — skala centrów danych.", "Petabyte — Rechenzentrums-Maßstab.", "Petabyte — escala de centro de datos.", "Pétaoctet — échelle serveur.", "פטה-בייט — קנה מידה של מרכז נתונים.")
        ),
        CSFundamentalItem(
            key: "cs_unit_eb", token: "1 EB (SI)", topic: .dataUnits, levels: [.medium],
            answers: csLoc("1,000 PB (10¹⁸ B)", "1 000 PB (10¹⁸ B)", "1.000 PB (10¹⁸ B)", "1.000 PB (10¹⁸ B)", "1 000 Po (10¹⁸ o)", "1,000 PB (10¹⁸ B)"),
            notes: csLoc("Exabyte — global internet traffic scale.", "Eksabajt — skala ruchu w internecie.", "Exabyte — globaler Datenverkehr.", "Exabyte — tráfico global de internet.", "Exaoctet — trafic mondial.", "אקסה-בייט — תעבורת אינטרנט עולמית.")
        ),
        CSFundamentalItem(
            key: "cs_unit_zb", token: "1 ZB (SI)", topic: .dataUnits, levels: [.hard],
            answers: csLoc("1,000 EB (10²¹ B)", "1 000 EB (10²¹ B)", "1.000 EB (10²¹ B)", "1.000 EB (10²¹ B)", "1 000 Eo (10²¹ o)", "1,000 EB (10²¹ B)"),
            notes: csLoc("Zettabyte — total worldwide annual data created.", "Zettabajt — roczna pula danych świata.", "Zettabyte — globale Datenmenge.", "Zettabyte — datos anuales globales.", "Zettaoctet — données mondiales.", "זטה-בייט — נפח המידע העולמי.")
        ),
        CSFundamentalItem(
            key: "cs_unit_8mbps", token: "8 Mbps", topic: .dataUnits, levels: [.easy, .ultimate, .godlike],
            answers: csLoc("1 MB/s", "1 MB/s", "1 MB/s", "1 MB/s", "1 Mo/s", "1 MB/s"),
            notes: csLoc("8 megabits per second equals 1 megabyte per second.", "8 megabitów/s to dokładnie 1 megabajt/s.", "8 Mbit/s entsprechen 1 MB/s.", "8 megabits/s equivalen a 1 MB/s.", "8 Mbit/s = 1 Mo/s.", "8 מגה-ביט לשנייה = 1 מגה-בייט לשנייה.")
        ),
        CSFundamentalItem(
            key: "cs_unit_100mbps", token: "100 Mbps", topic: .dataUnits, levels: [.medium, .ultimate],
            answers: csLoc("12.5 MB/s", "12,5 MB/s", "12,5 MB/s", "12,5 MB/s", "12,5 Mo/s", "12.5 MB/s"),
            notes: csLoc("Divide Mbps by 8 to get MB/s: 100 ÷ 8 = 12.5.", "Podziel Mbps przez 8: 100 ÷ 8 = 12,5 MB/s.", "Durch 8 teilen: 100 ÷ 8 = 12,5 MB/s.", "Divide por 8: 100 ÷ 8 = 12,5 MB/s.", "Diviser par 8 : 100 ÷ 8 = 12,5 Mo/s.", "חלק ב-8: 100 ÷ 8 = 12.5.")
        ),
        CSFundamentalItem(
            key: "cs_unit_1gbps", token: "1 Gbps", topic: .dataUnits, levels: [.hard, .godlike],
            answers: csLoc("125 MB/s", "125 MB/s", "125 MB/s", "125 MB/s", "125 Mo/s", "125 MB/s"),
            notes: csLoc("1,000 Mbps ÷ 8 = 125 MB/s max throughput.", "1 000 Mbps ÷ 8 = 125 MB/s.", "1.000 Mbit/s ÷ 8 = 125 MB/s.", "1.000 Mbps ÷ 8 = 125 MB/s.", "1 000 Mbit/s ÷ 8 = 125 Mo/s.", "1,000 Mbps ÷ 8 = 125 MB/s.")
        ),
        CSFundamentalItem(
            key: "cs_unit_ascii", token: "ASCII", topic: .dataUnits, levels: [.hard],
            answers: csLoc("7-bit text (128 chars)", "Tekst 7-bitowy (128 znaków)", "7-Bit-Zeichensatz (128)", "Texto 7 bits (128 car.)", "Texte 7 bits (128 car.)", "טקסט 7 סיביות (128 תווים)"),
            notes: csLoc("Encodes basic English letters, digits, and punctuation.", "Koduje litery angielskie, cyfry i podstawowe znaki.", "Englische Buchstaben und Ziffern.", "Letras inglesas y dígitos básicos.", "Lettres anglaises et chiffres.", "אותיות אנגליות, ספרות וסימני פיסוק.")
        ),
        CSFundamentalItem(
            key: "cs_unit_utf8", token: "UTF-8", topic: .dataUnits, levels: [.hard],
            answers: csLoc("1–4 byte Unicode", "Unicode 1–4 bajty", "1–4-Byte-Unicode", "Unicode de 1–4 bytes", "Unicode 1 à 4 octets", "Unicode של 1–4 בתים"),
            notes: csLoc("Variable-length encoding covering every script & emoji.", "Kodowanie o zmiennej długości dla wszystkich języków.", "Variable Kodierung für alle Schriften.", "Codificación variable para todo idioma.", "Codage variable universel.", "קידוד אוניברסלי לכל השפות ואימוג׳י.")
        ),

        // ── 2. Powers of 2 & Integer Limits (16) ─────────────────────────────
        CSFundamentalItem(
            key: "cs_pow_4", token: "2⁴", topic: .powersOfTwo, levels: [.beginner],
            answers: csLoc("16", "16", "16", "16", "16", "16"),
            notes: csLoc("Also the base of hexadecimal (0–F).", "Podstawa systemu szesnastkowego (0–F).", "Basis des Hexadezimalsystems.", "Base hexadecimal (0–F).", "Base hexadécimale (0–F).", "בסיס המערכת ההקסדצימלית.")
        ),
        CSFundamentalItem(
            key: "cs_pow_5", token: "2⁵", topic: .powersOfTwo, levels: [.beginner],
            answers: csLoc("32", "32", "32", "32", "32", "32"),
            notes: csLoc("Common bit width for classic CPUs and color depth.", "Popularna szerokość słowa procesora.", "Gängige Bitbreite.", "Ancho de bit común.", "Largeur de bits courante.", "רוחב ביטים נפוץ.")
        ),
        CSFundamentalItem(
            key: "cs_pow_6", token: "2⁶", topic: .powersOfTwo, levels: [.beginner, .easy],
            answers: csLoc("64", "64", "64", "64", "64", "64"),
            notes: csLoc("Base64 encoding uses 64 printable characters.", "Kodowanie Base64 używa 64 znaków.", "Basis für Base64.", "Base del formato Base64.", "Base du format Base64.", "בסיס לקידוד Base64.")
        ),
        CSFundamentalItem(
            key: "cs_pow_7", token: "2⁷", topic: .powersOfTwo, levels: [.easy],
            answers: csLoc("128", "128", "128", "128", "128", "128"),
            notes: csLoc("Total characters in 7-bit ASCII.", "Liczba znaków w standardzie ASCII.", "Anzahl der ASCII-Zeichen.", "Caracteres del ASCII estándar.", "Caractères ASCII standard.", "מספר התווים בתקן ASCII.")
        ),
        CSFundamentalItem(
            key: "cs_pow_8", token: "2⁸", topic: .powersOfTwo, levels: [.beginner, .easy],
            answers: csLoc("256", "256", "256", "256", "256", "256"),
            notes: csLoc("Number of distinct values in 1 byte (0–255).", "Liczba wartości w jednym bajcie (0–255).", "Mögliche Werte in 1 Byte.", "Valores posibles en 1 byte.", "Valeurs possibles d’un octet.", "מספר הערכים בבית אחד.")
        ),
        CSFundamentalItem(
            key: "cs_pow_9", token: "2⁹", topic: .powersOfTwo, levels: [.easy],
            answers: csLoc("512", "512", "512", "512", "512", "512"),
            notes: csLoc("Classic disk sector size (512 bytes).", "Klasyczny rozmiar sektora dysku.", "Klassische Sektorgröße.", "Tamaño clásico de sector.", "Taille classique de secteur.", "גודל סקטור קלאסי בדיסק.")
        ),
        CSFundamentalItem(
            key: "cs_pow_10", token: "2¹⁰", topic: .powersOfTwo, levels: [.beginner, .easy],
            answers: csLoc("1,024", "1 024", "1.024", "1.024", "1 024", "1,024"),
            notes: csLoc("Exact size of 1 KiB (close to 1,000).", "Dokładny rozmiar 1 KiB.", "Exakte Größe von 1 KiB.", "Tamaño exacto de 1 KiB.", "Taille exacte de 1 Kio.", "גודל מדויק של 1 KiB.")
        ),
        CSFundamentalItem(
            key: "cs_pow_11", token: "2¹¹", topic: .powersOfTwo, levels: [.medium],
            answers: csLoc("2,048", "2 048", "2.048", "2.048", "2 048", "2,048"),
            notes: csLoc("Famous tile game & RSA key-size milestone.", "Popularna gra i długość kluczy RSA.", "Bekannte Spielzahl & RSA-Größe.", "Número clásico y tamaño RSA.", "Taille courante de clé RSA.", "אבן דרך בגודל מפתחות RSA.")
        ),
        CSFundamentalItem(
            key: "cs_pow_12", token: "2¹²", topic: .powersOfTwo, levels: [.medium, .hard],
            answers: csLoc("4,096", "4 096", "4.096", "4.096", "4 096", "4,096"),
            notes: csLoc("Standard OS virtual memory page size (4 KiB).", "Standardowa strona pamięci w systemach OS.", "Standard-Speicherseite (4 KiB).", "Tamaño estándar de página (4 KiB).", "Taille standard de page (4 Kio).", "גודל עמוד זיכרון תקני (4 KiB).")
        ),
        CSFundamentalItem(
            key: "cs_pow_16", token: "2¹⁶", topic: .powersOfTwo, levels: [.medium],
            answers: csLoc("65,536", "65 536", "65.536", "65.536", "65 536", "65,536"),
            notes: csLoc("Total TCP/UDP port numbers (0–65,535).", "Łączna liczba portów TCP/UDP.", "Anzahl der TCP/UDP-Ports.", "Total de puertos TCP/UDP.", "Total des ports TCP/UDP.", "מספר הפורטים הכולל ב-TCP/UDP.")
        ),
        CSFundamentalItem(
            key: "cs_pow_20", token: "2²⁰", topic: .powersOfTwo, levels: [.hard],
            answers: csLoc("1,048,576 (1 MiB)", "1 048 576 (1 MiB)", "1.048.576 (1 MiB)", "1.048.576 (1 MiB)", "1 048 576 (1 Mio)", "1,048,576 (1 MiB)"),
            notes: csLoc("1,024 × 1,024 = 1 mebibyte.", "1 024 × 1 024 = 1 mebibajt.", "1.024 × 1.024 = 1 Mebibyte.", "1.024 × 1.024 = 1 mebibyte.", "1 024 × 1 024 = 1 mébioctet.", "1,024 × 1,024 = 1 מבי-בייט.")
        ),
        CSFundamentalItem(
            key: "cs_pow_24", token: "2²⁴", topic: .powersOfTwo, levels: [.hard, .godlike],
            answers: csLoc("~16.7 million (RGB)", "~16,7 mln (RGB)", "~16,7 Mio. (RGB)", "~16,7 millones (RGB)", "~16,7 millions (RGB)", "~16.7 מיליון (RGB)"),
            notes: csLoc("24-bit true color: 256 × 256 × 256 colors.", "24-bitowy kolor True Color RGB.", "24-Bit-Echtfarben (True Color).", "Color real de 24 bits.", "Couleur vraie 24 bits.", "צבע אמיתי של 24 סיביות.")
        ),
        CSFundamentalItem(
            key: "cs_pow_32", token: "2³²", topic: .powersOfTwo, levels: [.ultimate, .godlike],
            answers: csLoc("~4.29 billion (IPv4)", "~4,29 mld (IPv4)", "~4,29 Mrd. (IPv4)", "~4,29 mil millones (IPv4)", "~4,29 milliards (IPv4)", "~4.29 מיליארד (IPv4)"),
            notes: csLoc("Total IPv4 addresses and 32-bit addressable bytes (4 GiB).", "Liczba adresów IPv4 oraz limit 4 GiB RAM.", "IPv4-Adressraum & 4-GiB-Grenze.", "Direcciones IPv4 totales.", "Adresses IPv4 totales.", "סה״כ כתובות IPv4 אפשריות.")
        ),
        CSFundamentalItem(
            key: "cs_lim_u8", token: "uint8 max", topic: .powersOfTwo, levels: [.easy],
            answers: csLoc("255", "255", "255", "255", "255", "255"),
            notes: csLoc("2⁸ − 1: maximum value of an unsigned 8-bit byte.", "2⁸ − 1: maksimum bajtu bez znaku.", "2⁸ − 1: Max eines 8-Bit-Bytes.", "2⁸ − 1: máximo de 8 bits sin signo.", "2⁸ − 1 : max octet non signé.", "2⁸ − 1: הערך המרבי בבית ללא סימן.")
        ),
        CSFundamentalItem(
            key: "cs_lim_i8", token: "int8 max", topic: .powersOfTwo, levels: [.hard, .ultimate],
            answers: csLoc("127", "127", "127", "127", "127", "127"),
            notes: csLoc("2⁷ − 1: signed 8-bit range is −128 to +127.", "2⁷ − 1: zakres od −128 do +127.", "2⁷ − 1: Bereich −128 bis +127.", "2⁷ − 1: rango −128 a +127.", "2⁷ − 1 : plage −128 à +127.", "2⁷ − 1: טווח מ--128 עד +127.")
        ),
        CSFundamentalItem(
            key: "cs_lim_i32", token: "int32 max", topic: .powersOfTwo, levels: [.ultimate, .godlike],
            answers: csLoc("2,147,483,647", "2 147 483 647", "2.147.483.647", "2.147.483.647", "2 147 483 647", "2,147,483,647"),
            notes: csLoc("2³¹ − 1: famous maximum of a signed 32-bit integer.", "2³¹ − 1: maksimum 32-bitowego int.", "2³¹ − 1: Max eines 32-Bit-Integer.", "2³¹ − 1: máximo de entero 32 bits.", "2³¹ − 1 : max entier 32 bits.", "2³¹ − 1: מקסימום של שלם 32 ביט.")
        ),

        // ── 3. File Extensions & Formats (22) ────────────────────────────────
        CSFundamentalItem(
            key: "cs_ext_txt", token: ".txt", topic: .fileExtensions, levels: [.beginner],
            answers: csLoc("Plain Text", "Zwykły tekst", "Reintext", "Texto plano", "Texte brut", "טקסט פשוט"),
            notes: csLoc("Unformatted human-readable characters.", "Niesformatowany tekst bez stylów.", "Unformatierter Text.", "Texto sin formato.", "Texte sans mise en forme.", "טקסט ללא עיצוב.")
        ),
        CSFundamentalItem(
            key: "cs_ext_pdf", token: ".pdf", topic: .fileExtensions, levels: [.beginner],
            answers: csLoc("Portable Document", "Dokument PDF", "Portables Dokument", "Documento portátil", "Document portable", "מסמך PDF"),
            notes: csLoc("Fixed-layout document preserving fonts and printing.", "Dokument o stałym układzie stron.", "Festes Seitenlayout.", "Diseño fijo para imprimir.", "Mise en page fixe.", "מסמך עם פריסה קבועה.")
        ),
        CSFundamentalItem(
            key: "cs_ext_jpg", token: ".jpg", topic: .fileExtensions, levels: [.beginner],
            answers: csLoc("Lossy Photo Image", "Zdjęcie (kompresja stratna)", "Foto (verlustbehaftet)", "Foto (con pérdida)", "Photo (compression)", "תמונה (דחיסה מאבדת)"),
            notes: csLoc("Great for photographs; does not support transparency.", "Idealne do zdjęć; brak przezroczystości.", "Ideal für Fotos, keine Transparenz.", "Ideal para fotos, sin transparencia.", "Idéal pour photos, sans transparence.", "מצוין לתמונות, ללא שקיפות.")
        ),
        CSFundamentalItem(
            key: "cs_ext_png", token: ".png", topic: .fileExtensions, levels: [.beginner, .easy],
            answers: csLoc("Lossless Image + Alpha", "Obraz bezstratny z przezroczystością", "Verlustfreies Bild + Transparenz", "Imagen sin pérdida + alfa", "Image sans perte + alpha", "תמונה ללא איבוד + שקיפות"),
            notes: csLoc("Crisp graphics, screenshots, and transparent backgrounds.", "Ostre grafiki, zrzuty ekranu i tło przezroczyste.", "Grafiken und Screenshots.", "Gráficos nítidos y transparencia.", "Graphismes nets et transparence.", "גרפיקה חדה ורקע שקוף.")
        ),
        CSFundamentalItem(
            key: "cs_ext_mp3", token: ".mp3", topic: .fileExtensions, levels: [.beginner],
            answers: csLoc("Compressed Audio", "Skompresowany dźwięk", "Komprimiertes Audio", "Audio comprimido", "Audio compressé", "שמע דחוס"),
            notes: csLoc("Popular lossy music and podcast format.", "Popularny format stratny dla muzyki.", "Verlustbehaftetes Musikformat.", "Formato musical con pérdida.", "Format musical populaire.", "פורמט מוזיקה פופולרי.")
        ),
        CSFundamentalItem(
            key: "cs_ext_mp4", token: ".mp4", topic: .fileExtensions, levels: [.beginner],
            answers: csLoc("Video Container", "Kontener wideo", "Videocontainer", "Contenedor de vídeo", "Conteneur vidéo", "מכולת וידאו"),
            notes: csLoc("Stores video, audio, and subtitles together.", "Łączy obraz, dźwięk i napisy.", "Enthält Video, Ton und Untertitel.", "Agrupa vídeo, audio y subtítulos.", "Stocke vidéo, audio et sous-titres.", "מכיל וידאו, שמע וכתוביות.")
        ),
        CSFundamentalItem(
            key: "cs_ext_zip", token: ".zip", topic: .fileExtensions, levels: [.beginner],
            answers: csLoc("Compressed Archive", "Skompresowane archiwum", "Komprimiertes Archiv", "Archivo comprimido", "Archive compressée", "ארכיון דחוס"),
            notes: csLoc("Bundles multiple files and reduces total size losslessly.", "Łączy i zmniejsza wiele plików bez utraty danych.", "Fasst Dateien verlustfrei zusammen.", "Agrupa y comprime archivos.", "Regroupe et compresse des fichiers.", "מאגד ודוחס קבצים ללא איבוד.")
        ),
        CSFundamentalItem(
            key: "cs_ext_csv", token: ".csv", topic: .fileExtensions, levels: [.easy],
            answers: csLoc("Comma-Separated Table", "Tabela rozdzielana przecinkami", "Tabellendaten (Komma)", "Tabla separada por comas", "Tableau séparé par virgules", "טבלה מופרדת בפסיקים"),
            notes: csLoc("Lightweight spreadsheet/database exchange text file.", "Lekki plik wymiany danych tabelarycznych.", "Einfaches Tabellenaustauschformat.", "Intercambio simple de tablas.", "Échange simple de tableaux.", "קובץ טקסט פשוט לנתוני טבלה.")
        ),
        CSFundamentalItem(
            key: "cs_ext_html", token: ".html", topic: .fileExtensions, levels: [.easy],
            answers: csLoc("Web Page Structure", "Struktura strony WWW", "Webseiten-Struktur", "Estructura de página web", "Structure de page web", "מבנה דף אינטרנט"),
            notes: csLoc("HyperText Markup Language defines page elements.", "Język znaczników opisujący strukturę strony.", "Auszeichnungssprache fürs Web.", "Lenguaje de marcado web.", "Langage de balisage web.", "שפת סימון למבנה אתרים.")
        ),
        CSFundamentalItem(
            key: "cs_ext_css", token: ".css", topic: .fileExtensions, levels: [.easy],
            answers: csLoc("Web Page Styling", "Style strony WWW", "Webseiten-Design", "Estilos de página web", "Styles de page web", "עיצוב דפי אינטרנט"),
            notes: csLoc("Cascading Style Sheets control colors, layout, fonts.", "Odpowiada za kolory, układ i typografię.", "Steuert Farben und Layout.", "Define colores y diseño.", "Contrôle couleurs et mise en page.", "שולט בצבעים, גופנים ופריסה.")
        ),
        CSFundamentalItem(
            key: "cs_ext_js", token: ".js", topic: .fileExtensions, levels: [.easy],
            answers: csLoc("JavaScript Code", "Kod JavaScript", "JavaScript-Code", "Código JavaScript", "Code JavaScript", "קוד JavaScript"),
            notes: csLoc("Adds interactivity to web pages and runs on Node.js.", "Nadaje interaktywność stronom WWW.", "Interaktivität im Browser.", "Añade interactividad web.", "Interactivité des pages web.", "מוסיף אינטראקטיביות לאתרים.")
        ),
        CSFundamentalItem(
            key: "cs_ext_json", token: ".json", topic: .fileExtensions, levels: [.medium],
            answers: csLoc("Structured API Data", "Dane strukturalne (API)", "Strukturierte API-Daten", "Datos estructurados (API)", "Données structurées (API)", "נתונים מובנים (API)"),
            notes: csLoc("JavaScript Object Notation — dominant web API format.", "Najpopularniejszy format wymiany danych w API.", "Standardformat für Web-APIs.", "Formato estándar de APIs web.", "Format standard des API web.", "פורמט נפוץ במיוחד ל-API.")
        ),
        CSFundamentalItem(
            key: "cs_ext_xml", token: ".xml", topic: .fileExtensions, levels: [.medium],
            answers: csLoc("Tag-Based Markup Data", "Dane znacznikowe (tagi)", "Tag-basierte Daten", "Datos con etiquetas", "Données à balises", "נתונים מבוססי תגיות"),
            notes: csLoc("Extensible Markup Language using opening/closing tags.", "Format oparty na tagach otwierających i zamykających.", "Auszeichnungssprache mit Tags.", "Lenguaje extensible con etiquetas.", "Langage à balises structurées.", "שפת סימון עם תגיות פותחות וסוגרות.")
        ),
        CSFundamentalItem(
            key: "cs_ext_svg", token: ".svg", topic: .fileExtensions, levels: [.easy, .medium],
            answers: csLoc("Scalable Vector Graphic", "Grafika wektorowa", "Skalierbare Vektorgrafik", "Gráfico vectorial", "Image vectorielle", "גרפיקה וקטורית"),
            notes: csLoc("Scales infinitely without pixelation (XML-based).", "Skaluje się idealnie bez pikselozy.", "Verlustfrei skalierbar.", "Escala sin pixelarse.", "Redimensionnable sans perte.", "נמתח בלי לאבד חדות.")
        ),
        CSFundamentalItem(
            key: "cs_ext_md", token: ".md", topic: .fileExtensions, levels: [.medium],
            answers: csLoc("Markdown Document", "Dokument Markdown", "Markdown-Dokument", "Documento Markdown", "Document Markdown", "מסמך Markdown"),
            notes: csLoc("Lightweight plain-text formatting used in READMEs.", "Lekkie formatowanie tekstu (np. README).", "Einfache Textauszeichnung.", "Formato ligero para README.", "Formatage léger pour README.", "פורמט טקסט קל ל-README.")
        ),
        CSFundamentalItem(
            key: "cs_ext_sql", token: ".sql", topic: .fileExtensions, levels: [.medium],
            answers: csLoc("Database Queries", "Zapytania do bazy danych", "Datenbank-Abfragen", "Consultas de base de datos", "Requêtes base de données", "שאילתות מסד נתונים"),
            notes: csLoc("Structured Query Language script for relational DBs.", "Skrypt języka zapytań SQL.", "Skript für relationale Datenbanken.", "Script para bases relacionales.", "Script pour bases relationnelles.", "סקריפט למסדי נתונים טבלאיים.")
        ),
        CSFundamentalItem(
            key: "cs_ext_yaml", token: ".yaml", topic: .fileExtensions, levels: [.hard],
            answers: csLoc("Indented Config File", "Plik konfiguracji (wcięcia)", "Eingerückte Konfiguration", "Configuración con sangría", "Configuration indentée", "קובץ הגדרות מבוסס הזחה"),
            notes: csLoc("Common for Docker, CI/CD, and Kubernetes configs.", "Często używany w Docker, CI/CD i Kubernetes.", "Üblich für Docker und CI/CD.", "Común en Docker y CI/CD.", "Courant pour Docker et CI/CD.", "נפוץ ב-Docker וב-CI/CD.")
        ),
        CSFundamentalItem(
            key: "cs_ext_gif", token: ".gif", topic: .fileExtensions, levels: [.easy],
            answers: csLoc("Animated 256-Color Image", "Animowany obraz (256 kolorów)", "Animiertes 256-Farben-Bild", "Imagen animada (256 col.)", "Image animée (256 coul.)", "תמונה מונפשת (256 צבעים)"),
            notes: csLoc("Supports short looping animations with limited palette.", "Obsługuje krótkie pętle animacji.", "Unterstützt kurze Animationen.", "Animaciones cortas en bucle.", "Animations courtes en boucle.", "תומך בהנפשות קצרות בלולאה.")
        ),
        CSFundamentalItem(
            key: "cs_ext_flac", token: ".flac", topic: .fileExtensions, levels: [.medium, .hard],
            answers: csLoc("Lossless Audio", "Dźwięk bezstratny", "Verlustfreies Audio", "Audio sin pérdida", "Audio sans perte", "שמע ללא איבוד איכות"),
            notes: csLoc("Free Lossless Audio Codec — CD-quality compression.", "Kompresja audio bez utraty jakości.", "CD-Qualität ohne Verlust.", "Compresión de audio fiel.", "Compression audio fidèle.", "דחיסת שמע באיכות מקור.")
        ),
        CSFundamentalItem(
            key: "cs_ext_webp", token: ".webp", topic: .fileExtensions, levels: [.hard],
            answers: csLoc("Modern Web Image", "Nowoczesny obraz WWW", "Modernes Webbild", "Imagen web moderna", "Image web moderne", "תמונת ווב מודרנית"),
            notes: csLoc("Supports lossy/lossless, alpha, and smaller sizes than JPEG/PNG.", "Mniejszy rozmiar niż JPEG/PNG z obsługą przezroczystości.", "Kleiner als JPEG/PNG.", "Más ligera que JPEG/PNG.", "Plus légère que JPEG/PNG.", "קובץ קטן יותר מ-JPEG/PNG.")
        ),
        CSFundamentalItem(
            key: "cs_ext_targz", token: ".tar.gz", topic: .fileExtensions, levels: [.hard, .godlike],
            answers: csLoc("Gzipped Unix Tape Archive", "Archiwum TAR + Gzip", "Gzip-TAR-Archiv", "Archivo TAR con Gzip", "Archive TAR + Gzip", "ארכיון TAR דחוס ב-Gzip"),
            notes: csLoc("Tar bundles files; gzip compresses the bundle.", "Tar pakuje pliki, gzip je kompresuje.", "Tar bündelt, gzip komprimiert.", "Tar agrupa y gzip comprime.", "Tar regroupe, gzip compresse.", "tar מאגד ו-gzip דוחס.")
        ),
        CSFundamentalItem(
            key: "cs_ext_iso", token: ".iso", topic: .fileExtensions, levels: [.hard],
            answers: csLoc("Optical Disc Image", "Obraz płyty / dysku", "Abbild einer Disc", "Imagen de disco óptico", "Image de disque optique", "דמות דיסק אופטי"),
            notes: csLoc("Exact sector-by-sector copy of a CD, DVD, or OS installer.", "Dokładna kopia płyty lub instalatora systemu.", "Exakte Kopie einer Disc.", "Copia exacta de CD/DVD/SO.", "Copie exacte d’un disque.", "עותק מדויק של תקליטור או מערכת.")
        ),

        // ── 4. HTTP Status Codes (19) ────────────────────────────────────────
        CSFundamentalItem(
            key: "cs_http_101", token: "HTTP 101", topic: .httpStatus, levels: [.ultimate, .godlike],
            answers: csLoc("Switching Protocols", "Zmiana protokołu", "Protokollwechsel", "Cambiando protocolos", "Changement de protocole", "החלפת פרוטוקול"),
            notes: csLoc("Used when upgrading HTTP to WebSockets.", "Stosowany przy przejściu na WebSockets.", "Upgrade z. B. auf WebSockets.", "Upgrade a WebSockets.", "Passage vers WebSockets.", "שדרוג ל-WebSockets.")
        ),
        CSFundamentalItem(
            key: "cs_http_200", token: "HTTP 200", topic: .httpStatus, levels: [.beginner],
            answers: csLoc("OK (Success)", "OK (sukces)", "OK (Erfolg)", "OK (éxito)", "OK (succès)", "OK (הצלחה)"),
            notes: csLoc("Standard response for successful HTTP requests.", "Standardowa odpowiedź poprawnego żądania.", "Standard-Erfolgsantwort.", "Respuesta exitosa estándar.", "Réponse standard de réussite.", "תגובת הצלחה תקנית.")
        ),
        CSFundamentalItem(
            key: "cs_http_201", token: "HTTP 201", topic: .httpStatus, levels: [.medium],
            answers: csLoc("Created", "Utworzono", "Erstellt", "Creado", "Créé", "נוצר בהצלחה"),
            notes: csLoc("Returned after POST creates a new server resource.", "Zwracany po utworzeniu nowego zasobu (POST).", "Neue Ressource wurde angelegt.", "Nuevo recurso creado.", "Nouvelle ressource créée.", "משאב חדש נוצר בשרת.")
        ),
        CSFundamentalItem(
            key: "cs_http_204", token: "HTTP 204", topic: .httpStatus, levels: [.hard],
            answers: csLoc("No Content", "Brak treści", "Kein Inhalt", "Sin contenido", "Aucun contenu", "אין תוכן"),
            notes: csLoc("Success, but response body is intentionally empty.", "Sukces, lecz odpowiedź nie zawiera treści.", "Erfolg ohne Antwortkörper.", "Éxito con cuerpo vacío.", "Succès sans corps de réponse.", "הצלחה ללא גוף תגובה.")
        ),
        CSFundamentalItem(
            key: "cs_http_301", token: "HTTP 301", topic: .httpStatus, levels: [.medium, .ultimate],
            answers: csLoc("Moved Permanently", "Przeniesiono na stałe", "Dauerhaft verschoben", "Movido permanentemente", "Déplacé définitivement", "הועבר לצמיתות"),
            notes: csLoc("Permanent redirect — browsers & search engines update URL.", "Stałe przekierowanie URL.", "Permanente Weiterleitung.", "Redirección permanente.", "Redirection permanente.", "הפניה קבועה.")
        ),
        CSFundamentalItem(
            key: "cs_http_302", token: "HTTP 302", topic: .httpStatus, levels: [.medium, .ultimate],
            answers: csLoc("Found (Temp Redirect)", "Znaleziono (tymcz. przekier.)", "Vorübergehend verschoben", "Encontrado (redirec. temp.)", "Trouvé (redir. temp.)", "הפניה זמנית"),
            notes: csLoc("Temporary redirect; keep using the original URL.", "Tymczasowe przekierowanie zasobu.", "Temporäre Weiterleitung.", "Redirección temporal.", "Redirection temporaire.", "הפניה זמנית בלבד.")
        ),
        CSFundamentalItem(
            key: "cs_http_304", token: "HTTP 304", topic: .httpStatus, levels: [.hard, .ultimate],
            answers: csLoc("Not Modified (Cached)", "Nie zmodyfikowano (cache)", "Nicht geändert (Cache)", "No modificado (caché)", "Non modifié (cache)", "לא השתנה (מטמון)"),
            notes: csLoc("Client can reuse its cached copy safely.", "Można użyć zapisanej wersji z cache.", "Gecachte Version noch gültig.", "Usar copia en caché.", "Réutiliser la copie en cache.", "אפשר להשתמש בעותק מהמטמון.")
        ),
        CSFundamentalItem(
            key: "cs_http_400", token: "HTTP 400", topic: .httpStatus, levels: [.medium],
            answers: csLoc("Bad Request", "Nieprawidłowe żądanie", "Ungültige Anfrage", "Solicitud incorrecta", "Requête incorrecte", "בקשה שגויה"),
            notes: csLoc("Malformed syntax or invalid parameters from client.", "Błędna składnia lub parametry żądania.", "Fehlerhafte Syntax vom Client.", "Sintaxis o datos inválidos.", "Syntaxe invalide du client.", "תחביר או פרמטרים שגויים.")
        ),
        CSFundamentalItem(
            key: "cs_http_401", token: "HTTP 401", topic: .httpStatus, levels: [.easy, .ultimate, .godlike],
            answers: csLoc("Unauthorized (Need Login)", "Brak autoryzacji (zaloguj)", "Nicht authentifiziert", "No autorizado (iniciar sesión)", "Non authentifié", "לא מאומת (נדרשת התחברות)"),
            notes: csLoc("Missing or invalid credentials — authentication required.", "Brak logowania lub błędny token.", "Anmeldung erforderlich.", "Faltan credenciales válidas.", "Authentification requise.", "חסרים פרטי התחברות תקפים.")
        ),
        CSFundamentalItem(
            key: "cs_http_403", token: "HTTP 403", topic: .httpStatus, levels: [.easy, .ultimate, .godlike],
            answers: csLoc("Forbidden (No Permission)", "Zabroniono (brak uprawnień)", "Verboten (keine Rechte)", "Prohibido (sin permiso)", "Interdit (sans droit)", "אסור (אין הרשאה)"),
            notes: csLoc("Server knows who you are, but denies access.", "Serwer zna użytkownika, ale odmawia dostępu.", "Zugang trotz Login verweigert.", "Acceso denegado por permisos.", "Accès refusé malgré identité.", "השרת מזהה אך מסרב גישה.")
        ),
        CSFundamentalItem(
            key: "cs_http_404", token: "HTTP 404", topic: .httpStatus, levels: [.beginner],
            answers: csLoc("Not Found", "Nie znaleziono", "Nicht gefunden", "No encontrado", "Non trouvé", "לא נמצא"),
            notes: csLoc("Requested URL or resource does not exist on the server.", "Żądany adres lub zasób nie istnieje.", "Ressource existiert nicht.", "El recurso no existe.", "Ressource introuvable.", "המשאב המבוקש לא קיים.")
        ),
        CSFundamentalItem(
            key: "cs_http_405", token: "HTTP 405", topic: .httpStatus, levels: [.hard],
            answers: csLoc("Method Not Allowed", "Metoda niedozwolona", "Methode nicht erlaubt", "Método no permitido", "Méthode non autorisée", "שיטה לא מורשית"),
            notes: csLoc("Example: sending DELETE to a GET-only endpoint.", "Np. wysłanie DELETE na adres tylko do GET.", "Z. B. POST statt GET.", "Ej.: DELETE en ruta GET.", "Ex. : POST sur route GET.", "למשל DELETE לכתובת GET בלבד.")
        ),
        CSFundamentalItem(
            key: "cs_http_409", token: "HTTP 409", topic: .httpStatus, levels: [.ultimate],
            answers: csLoc("Conflict", "Konflikt", "Konflikt", "Conflicto", "Conflit", "התנגשות"),
            notes: csLoc("Request clashes with current state (e.g., duplicate email).", "Np. rejestracja istniejącego adresu e-mail.", "Kollision mit bestehendem Zustand.", "Choque con estado actual.", "Conflit d’état serveur.", "סותר את המצב הקיים.")
        ),
        CSFundamentalItem(
            key: "cs_http_418", token: "HTTP 418", topic: .httpStatus, levels: [.ultimate, .godlike],
            answers: csLoc("I'm a Teapot", "Jestem czajniczkiem", "Ich bin eine Teekanne", "Soy una tetera", "Je suis une théière", "אני קומקום תה"),
            notes: csLoc("Famous April Fools' RFC 2324 Easter egg status code.", "Słynny żartobliwy kod z RFC 2324.", "Berühmter Aprilscherz-Code (RFC 2324).", "Código broma famoso (RFC 2324).", "Code blague célèbre (RFC 2324).", "קוד בדיחה מפורסם (RFC 2324).")
        ),
        CSFundamentalItem(
            key: "cs_http_429", token: "HTTP 429", topic: .httpStatus, levels: [.medium],
            answers: csLoc("Too Many Requests", "Za dużo żądań", "Zu viele Anfragen", "Demasiadas solicitudes", "Trop de requêtes", "יותר מדי בקשות"),
            notes: csLoc("Rate limit hit — slow down and retry later.", "Przekroczony limit zapytań (rate limit).", "Ratenlimit erreicht.", "Límite de peticiones superado.", "Limite de requêtes atteinte.", "חרגת ממגבלת הבקשות.")
        ),
        CSFundamentalItem(
            key: "cs_http_500", token: "HTTP 500", topic: .httpStatus, levels: [.beginner, .easy],
            answers: csLoc("Internal Server Error", "Wewnętrzny błąd serwera", "Interner Serverfehler", "Error interno del servidor", "Erreur interne du serveur", "שגיאת שרת פנימית"),
            notes: csLoc("Unexpected crash or bug on the server side.", "Nieoczekiwany błąd po stronie serwera.", "Unerwarteter Serverfehler.", "Fallo inesperado en servidor.", "Erreur inattendue côté serveur.", "תקלה בלתי צפויה בשרת.")
        ),
        CSFundamentalItem(
            key: "cs_http_502", token: "HTTP 502", topic: .httpStatus, levels: [.medium, .ultimate],
            answers: csLoc("Bad Gateway", "Błędna brama", "Schlechtes Gateway", "Puerta de enlace errónea", "Passerelle incorrecte", "שער שגוי"),
            notes: csLoc("Proxy got an invalid response from upstream server.", "Proxy otrzymało błędną odpowiedź od serwera.", "Ungültige Antwort vom Upstream-Server.", "Respuesta inválida del servidor origen.", "Réponse invalide du serveur amont.", "תגובה שגויה משרת פנימי.")
        ),
        CSFundamentalItem(
            key: "cs_http_503", token: "HTTP 503", topic: .httpStatus, levels: [.easy, .ultimate],
            answers: csLoc("Service Unavailable", "Usługa niedostępna", "Dienst nicht verfügbar", "Servicio no disponible", "Service indisponible", "השירות אינו זמין"),
            notes: csLoc("Server temporarily overloaded or under maintenance.", "Serwer przeciążony lub w trakcie konserwacji.", "Überlastet oder Wartung.", "Sobrecarga o mantenimiento.", "Surchargé ou en maintenance.", "עומס יתר או תחזוקה.")
        ),
        CSFundamentalItem(
            key: "cs_http_504", token: "HTTP 504", topic: .httpStatus, levels: [.hard, .ultimate],
            answers: csLoc("Gateway Timeout", "Przekroczono czas bramy", "Gateway-Zeitüberschreitung", "Tiempo de espera agotado", "Délai passerelle dépassé", "פסק זמן בשער"),
            notes: csLoc("Proxy waited too long for upstream server to reply.", "Proxy nie doczekało się odpowiedzi serwera.", "Upstream-Server antwortete zu spät.", "El servidor origen tardó demasiado.", "Le serveur amont n’a pas répondu à temps.", "השרת הפנימי לא הגיב בזמן.")
        ),

        // ── 5. Network Ports & Protocols (16) ────────────────────────────────
        CSFundamentalItem(
            key: "cs_net_ssh", token: "Port 22", topic: .networking, levels: [.easy],
            answers: csLoc("SSH (Secure Shell)", "SSH (bezpieczna powłoka)", "SSH (Sichere Shell)", "SSH (acceso seguro)", "SSH (terminal sécurisé)", "SSH (שליטה מרחוק מאובטחת)"),
            notes: csLoc("Encrypted remote command-line access.", "Szyfrowany zdalny dostęp do konsoli.", "Verschlüsselter Fernzugriff.", "Acceso remoto cifrado.", "Accès distant chiffré.", "גישה מוצפנת מרחוק לשורת פקודה.")
        ),
        CSFundamentalItem(
            key: "cs_net_smtp", token: "Port 25", topic: .networking, levels: [.medium],
            answers: csLoc("SMTP (Send Email)", "SMTP (wysyłanie poczty)", "SMTP (E-Mail-Versand)", "SMTP (envío de correo)", "SMTP (envoi d’e-mails)", "SMTP (שליחת דוא״ל)"),
            notes: csLoc("Simple Mail Transfer Protocol between mail servers.", "Protokół przesyłania poczty między serwerami.", "Mailversand zwischen Servern.", "Transferencia de correo.", "Transfert d’e-mails.", "פרוטוקול העברת דואר בין שרתים.")
        ),
        CSFundamentalItem(
            key: "cs_net_dns_port", token: "Port 53", topic: .networking, levels: [.medium],
            answers: csLoc("DNS Lookups", "Zapytania DNS", "DNS-Anfragen", "Consultas DNS", "Requêtes DNS", "שאילתות DNS"),
            notes: csLoc("Uses UDP (fast lookups) and TCP (zone transfers).", "Używa UDP oraz TCP.", "Nutzt UDP und TCP.", "Usa UDP y TCP.", "Utilise UDP et TCP.", "משתמש ב-UDP וב-TCP.")
        ),
        CSFundamentalItem(
            key: "cs_net_http", token: "Port 80", topic: .networking, levels: [.beginner],
            answers: csLoc("HTTP (Unencrypted Web)", "HTTP (nieszyfrowane WWW)", "HTTP (unverschlüsselt)", "HTTP (web sin cifrar)", "HTTP (web non chiffré)", "HTTP (ווב לא מוצפן)"),
            notes: csLoc("Default port for plain HTTP web traffic.", "Domyślny port zwykłego ruchu WWW.", "Standardport für HTTP.", "Puerto web sin cifrado.", "Port par défaut HTTP.", "פורט ברירת המחדל ל-HTTP.")
        ),
        CSFundamentalItem(
            key: "cs_net_https", token: "Port 443", topic: .networking, levels: [.beginner],
            answers: csLoc("HTTPS (Encrypted Web)", "HTTPS (szyfrowane WWW)", "HTTPS (verschlüsselt)", "HTTPS (web cifrada)", "HTTPS (web chiffré)", "HTTPS (ווב מוצפן)"),
            notes: csLoc("HTTP protected by TLS encryption.", "Ruch WWW chroniony szyfrowaniem TLS.", "HTTP mit TLS-Verschlüsselung.", "HTTP con cifrado TLS.", "HTTP sécurisé par TLS.", "HTTP מאובטח בהצפנת TLS.")
        ),
        CSFundamentalItem(
            key: "cs_net_mysql", token: "Port 3306", topic: .networking, levels: [.ultimate, .godlike],
            answers: csLoc("MySQL Database", "Baza danych MySQL", "MySQL-Datenbank", "Base de datos MySQL", "Base MySQL", "מסד נתונים MySQL"),
            notes: csLoc("Default TCP port for MySQL & MariaDB.", "Domyślny port MySQL i MariaDB.", "Standardport für MySQL.", "Puerto por defecto MySQL.", "Port par défaut MySQL.", "פורט ברירת מחדל ל-MySQL.")
        ),
        CSFundamentalItem(
            key: "cs_net_pg", token: "Port 5432", topic: .networking, levels: [.ultimate, .godlike],
            answers: csLoc("PostgreSQL Database", "Baza danych PostgreSQL", "PostgreSQL-Datenbank", "Base de datos PostgreSQL", "Base PostgreSQL", "מסד נתונים PostgreSQL"),
            notes: csLoc("Default TCP port for PostgreSQL servers.", "Domyślny port serwera PostgreSQL.", "Standardport für PostgreSQL.", "Puerto por defecto PostgreSQL.", "Port par défaut PostgreSQL.", "פורט ברירת מחדל ל-PostgreSQL.")
        ),
        CSFundamentalItem(
            key: "cs_net_dns", token: "DNS", topic: .networking, levels: [.easy],
            answers: csLoc("Domain Name → IP", "Nazwa domeny → adres IP", "Domainname → IP-Adresse", "Dominio → dirección IP", "Nom de domaine → IP", "שם דומיין → כתובת IP"),
            notes: csLoc("The phonebook of the internet.", "Książka telefoniczna internetu.", "Das Telefonbuch des Internets.", "La guía telefónica de internet.", "L’annuaire d’internet.", "ספר הטלפונים של האינטרנט.")
        ),
        CSFundamentalItem(
            key: "cs_net_dhcp", token: "DHCP", topic: .networking, levels: [.hard],
            answers: csLoc("Auto-Assigns IP Addresses", "Automatycznie przydziela IP", "Vergibt IP-Adressen automatisch", "Asigna IPs automáticamente", "Attribue les IP automatiquement", "מקצה כתובות IP אוטומטית"),
            notes: csLoc("Gives devices IP, subnet mask, gateway, and DNS.", "Konfiguruje adres sieciowy nowego urządzenia.", "Konfiguriert Netzwerkeinstellungen.", "Configura la red del equipo.", "Configure le réseau d’un appareil.", "מגדיר רשת למכשיר חדש.")
        ),
        CSFundamentalItem(
            key: "cs_net_ipv4", token: "IPv4", topic: .networking, levels: [.easy],
            answers: csLoc("32-bit Address", "Adres 32-bitowy", "32-Bit-Adresse", "Dirección de 32 bits", "Adresse 32 bits", "כתובת 32 סיביות"),
            notes: csLoc("Four decimal octets like 192.168.1.1 (~4.3B total).", "Cztery liczby np. 192.168.1.1.", "Vier Oktette z. B. 192.168.1.1.", "Cuatro octetos (ej. 192.168.1.1).", "Quatre octets (ex. 192.168.1.1).", "ארבעה בתים לדוגמה 192.168.1.1.")
        ),
        CSFundamentalItem(
            key: "cs_net_ipv6", token: "IPv6", topic: .networking, levels: [.hard],
            answers: csLoc("128-bit Address", "Adres 128-bitowy", "128-Bit-Adresse", "Dirección de 128 bits", "Adresse 128 bits", "כתובת 128 סיביות"),
            notes: csLoc("Hexadecimal groups — practically inexhaustible addresses.", "Zapis szesnastkowy o ogromnej puli adresów.", "Hexadezimale Adresse mit riesigem Raum.", "Direcciones hexadecimales enormes.", "Adresses hexadécimales géantes.", "כתובת הקסדצימלית כמעט בלתי מוגבלת.")
        ),
        CSFundamentalItem(
            key: "cs_net_localhost", token: "127.0.0.1", topic: .networking, levels: [.easy],
            answers: csLoc("Localhost (Loopback)", "Localhost (ten komputer)", "Localhost (dieser Rechner)", "Localhost (este equipo)", "Localhost (cet ordinateur)", "Localhost (המחשב המקומי)"),
            notes: csLoc("Always points back to the same device.", "Zawsze wskazuje na własne urządzenie.", "Zeigt immer auf das eigene Gerät.", "Apunta siempre al propio equipo.", "Renvoie toujours à la machine locale.", "מצביע תמיד אל המכשיר עצמו.")
        ),
        CSFundamentalItem(
            key: "cs_net_tcp", token: "TCP", topic: .networking, levels: [.medium, .ultimate, .godlike],
            answers: csLoc("Reliable Ordered Delivery", "Niezawodny, uporządkowany", "Zuverlässig & geordnet", "Fiable y ordenado", "Fiable et ordonné", "אמין ומסודר"),
            notes: csLoc("Uses handshakes and retransmits lost packets.", "Potwierdza odbiór i ponawia zgubione pakiety.", "Nutzt Handshake und Fehlerkorrektur.", "Reenvía paquetes perdidos.", "Garantit l’ordre et la réception.", "מאשר קבלה ושולח שוב חבילות שאבדו.")
        ),
        CSFundamentalItem(
            key: "cs_net_udp", token: "UDP", topic: .networking, levels: [.medium, .ultimate, .godlike],
            answers: csLoc("Fast Connectionless Packets", "Szybki, bez połączenia", "Schnell & verbindungslos", "Rápido sin conexión", "Rapide sans connexion", "מהיר ללא חיבור"),
            notes: csLoc("Ideal for gaming, voice calls, and live streaming.", "Świetny do gier, rozmów i transmisji na żywo.", "Ideal für Gaming & Streaming.", "Ideal para juegos y streaming.", "Idéal pour jeux et streaming.", "אידיאלי למשחקים וסטרימינג.")
        ),
        CSFundamentalItem(
            key: "cs_net_tls", token: "TLS / SSL", topic: .networking, levels: [.hard],
            answers: csLoc("Transport Encryption", "Szyfrowanie połączenia", "Transportverschlüsselung", "Cifrado de transporte", "Chiffrement de transport", "הצפנת תעבורה"),
            notes: csLoc("Secures HTTPS, email, and VPN channels.", "Zabezpiecza HTTPS i inne połączenia.", "Sichert HTTPS-Verbindungen.", "Protege tráfico HTTPS.", "Sécurise le trafic HTTPS.", "מאבטח חיבורי HTTPS.")
        ),
        CSFundamentalItem(
            key: "cs_net_get_post", token: "GET vs POST", topic: .networking, levels: [.hard, .godlike],
            answers: csLoc("Read vs Send/Create", "Pobierz vs Wyślij/Utwórz", "Abrufen vs Senden/Erstellen", "Leer vs Enviar/Crear", "Lire vs Envoyer/Créer", "קריאה מול שליחה/יצירה"),
            notes: csLoc("GET reads data idempotently; POST submits data to create.", "GET pobiera dane, POST wysyła nowe dane.", "GET liest, POST sendet Daten.", "GET consulta; POST envía datos.", "GET lit ; POST envoie des données.", "GET קורא, POST שולח נתונים חדשים.")
        ),

        // ── 6. Data Structures & Big-O (13) ──────────────────────────────────
        CSFundamentalItem(
            key: "cs_ds_stack", token: "Stack", topic: .algorithmsDS, levels: [.easy],
            answers: csLoc("LIFO (Last In, First Out)", "LIFO (ostatni wszedł, pierwszy wyszedł)", "LIFO (zuletzt rein, zuerst raus)", "LIFO (último en entrar)", "LIFO (dernier entré)", "LIFO (אחרון נכנס, ראשון יוצא)"),
            notes: csLoc("Works like a stack of plates or browser Back button.", "Jak stos talerzy lub funkcja Cofnij.", "Wie ein Tellerstapel / Undo.", "Como una pila de platos.", "Comme une pile d’assiettes.", "כמו ערימת צלחות או Undo.")
        ),
        CSFundamentalItem(
            key: "cs_ds_queue", token: "Queue", topic: .algorithmsDS, levels: [.easy],
            answers: csLoc("FIFO (First In, First Out)", "FIFO (pierwszy wszedł, pierwszy wyszedł)", "FIFO (zuerst rein, zuerst raus)", "FIFO (primero en entrar)", "FIFO (premier entré)", "FIFO (ראשון נכנס, ראשון יוצא)"),
            notes: csLoc("Works like a checkout line or print spooler.", "Jak kolejka w sklepie lub do drukarki.", "Wie eine Warteschlange.", "Como una fila de espera.", "Comme une file d’attente.", "כמו תור בחנות או למדפסת.")
        ),
        CSFundamentalItem(
            key: "cs_ds_hash", token: "Hash Table", topic: .algorithmsDS, levels: [.medium],
            answers: csLoc("Avg O(1) Key–Value Lookup", "Słownik klucz–wartość O(1)", "Schlüssel-Wert O(1)", "Clave–valor O(1)", "Clé–valeur O(1)", "מיפוי מפתח–ערך O(1)"),
            notes: csLoc("Powers dictionaries, maps, and caches.", "Podstawa słowników i cache.", "Basis von Dictionaries und Maps.", "Base de diccionarios y cachés.", "Base des dictionnaires.", "בסיס למילונים ומטמון.")
        ),
        CSFundamentalItem(
            key: "cs_ds_bst", token: "BST", topic: .algorithmsDS, levels: [.hard],
            answers: csLoc("Binary Search Tree", "Binarne drzewo wyszukiwań", "Binärer Suchbaum", "Árbol binario de búsqueda", "Arbre binaire de recherche", "עץ חיפוש בינארי"),
            notes: csLoc("Left child < node < right child; O(log n) if balanced.", "Lewe dziecko < węzeł < prawe dziecko.", "Links kleiner, rechts größer.", "Izquierda menor, derecha mayor.", "Gauche < nœud < droite.", "שמאל קטן, ימין גדול.")
        ),
        CSFundamentalItem(
            key: "cs_ds_ll", token: "Linked List", topic: .algorithmsDS, levels: [.hard],
            answers: csLoc("Nodes Linked by Pointers", "Węzły łączone wskaźnikami", "Zeigerverkettete Knoten", "Nodos unidos por punteros", "Nœuds liés par pointeurs", "צמתים מקושרים במצביעים"),
            notes: csLoc("Fast inserts/removes at head; slow random indexing.", "Szybkie wstawianie na początku, brak szybkiego indeksu.", "Schnelles Einfügen am Anfang.", "Inserción rápida al inicio.", "Insertion rapide en tête.", "הוספה מהירה בראש הרשימה.")
        ),
        CSFundamentalItem(
            key: "cs_bigo_1", token: "O(1)", topic: .algorithmsDS, levels: [.medium],
            answers: csLoc("Constant Time", "Czas stały", "Konstante Zeit", "Tiempo constante", "Temps constant", "זמן קבוע"),
            notes: csLoc("Runtime stays identical regardless of input size.", "Czas niezależny od rozmiaru danych.", "Unabhängig von der Eingabegröße.", "Igual sin importar el tamaño.", "Indépendant de la taille.", "זמן זהה לכל גודל קלט.")
        ),
        CSFundamentalItem(
            key: "cs_bigo_logn", token: "O(log n)", topic: .algorithmsDS, levels: [.hard],
            answers: csLoc("Logarithmic (Binary Search)", "Logarytmiczny (wyszuk. binarne)", "Logarithmisch (Binärsuche)", "Logarítmico (búsqueda bin.)", "Logarithmique (dichotomie)", "לוגריתמי (חיפוש בינארי)"),
            notes: csLoc("Halves the remaining search space on every step.", "Dzieli obszar szukania na pół w każdym kroku.", "Halbiert den Suchraum pro Schritt.", "Divide a la mitad en cada paso.", "Divise par deux à chaque étape.", "חוצה את מרחב החיפוש בכל צעד.")
        ),
        CSFundamentalItem(
            key: "cs_bigo_n", token: "O(n)", topic: .algorithmsDS, levels: [.medium],
            answers: csLoc("Linear Time", "Czas liniowy", "Lineare Zeit", "Tiempo lineal", "Temps linéaire", "זמן לינארי"),
            notes: csLoc("Single pass over all n items.", "Jedno przejście po wszystkich elementach.", "Ein Durchlauf aller Elemente.", "Un recorrido por los datos.", "Un parcours de tous les éléments.", "מעבר יחיד על כל האיברים.")
        ),
        CSFundamentalItem(
            key: "cs_bigo_nlogn", token: "O(n log n)", topic: .algorithmsDS, levels: [.ultimate, .godlike],
            answers: csLoc("Linearithmic (Merge Sort)", "Liniowo-logarytmiczny (sortowanie)", "Quasilinear (Mergesort)", "Linealítmico (Merge Sort)", "Quasi-linéaire (tri fusion)", "מיון יעיל (Merge Sort)"),
            notes: csLoc("Optimal average speed for comparison-based sorting.", "Optymalna złożoność szybkich algorytmów sortowania.", "Optimal für Vergleichssortierung.", "Óptimo para ordenar comparando.", "Optimal pour les tris.", "יעילות מיטבית למיון השוואתי.")
        ),
        CSFundamentalItem(
            key: "cs_bigo_n2", token: "O(n²)", topic: .algorithmsDS, levels: [.hard],
            answers: csLoc("Quadratic (Nested Loops)", "Kwadratowy (zagnieżdżone pętle)", "Quadratisch (verschachtelt)", "Cuadrático (bucles anidados)", "Quadratique (boucles imbriquées)", "ריבועי (לולאות מקוננות)"),
            notes: csLoc("Example: bubble sort or checking every pair of items.", "Np. sortowanie bąbelkowe lub sprawdzanie każdej pary.", "Z. B. Bubblesort.", "Ej.: ordenamiento burbuja.", "Ex. : tri à bulles.", "למשל מיון בועות.")
        ),
        CSFundamentalItem(
            key: "cs_bigo_2n", token: "O(2ⁿ)", topic: .algorithmsDS, levels: [.ultimate, .godlike],
            answers: csLoc("Exponential Time", "Czas wykładniczy", "Exponentielle Zeit", "Tiempo exponencial", "Temps exponentiel", "זמן מעריכי"),
            notes: csLoc("Doubles work for each extra input element.", "Podwaja czas pracy dla każdego kolejnego elementu.", "Verdoppelt Aufwand pro Element.", "Duplica el trabajo por elemento.", "Double le travail par élément.", "מכפיל את העבודה בכל קלט נוסף.")
        ),
        CSFundamentalItem(
            key: "cs_ds_ram", token: "RAM", topic: .algorithmsDS, levels: [.beginner],
            answers: csLoc("Fast Volatile Memory", "Szybka pamięć ulotna", "Schneller flüchtiger Speicher", "Memoria volátil rápida", "Mémoire vive volatile", "זיכרון נדיף מהיר"),
            notes: csLoc("Clears when power turns off; holds active apps.", "Czyści się po wyłączeniu zasilania.", "Leert sich beim Ausschalten.", "Se borra al apagar.", "S’efface à l’extinction.", "נמחק בעת כיבוי.")
        ),
        CSFundamentalItem(
            key: "cs_ds_compiler", token: "Compiler", topic: .algorithmsDS, levels: [.hard],
            answers: csLoc("Translates Source → Binary", "Tłumaczy kod źródłowy → binarny", "Übersetzt Quellcode → Binär", "Traduce código → binario", "Traduit source → binaire", "מתרגם קוד מקור → בינארי"),
            notes: csLoc("Checks types and builds executable before running.", "Sprawdza typy i tworzy plik wykonywalny przed uruchomieniem.", "Erstellt Programm vor dem Start.", "Genera ejecutable antes de correr.", "Crée l’exécutable avant exécution.", "בונה קובץ הרצה לפני הפעלה.")
        )
    ]

    var allCSFundamentalItems: [CSFundamentalItem] {
        Self.csCatalog
    }

    func csFundamentalsPool(for level: GameLevel) -> [CSFundamentalItem] {
        Self.csCatalog.filter { $0.levels.contains(level) }
    }

    private func csMaxTime(for level: GameLevel) -> Double {
        switch level {
        case .beginner: return 12
        case .easy: return 14
        case .medium: return 16
        case .hard: return 18
        case .ultimate: return 20
        case .godlike: return 22
        }
    }

    func generateCSFundamentals(level: GameLevel, maxTime: Double) -> Question {
        let pool = csFundamentalsPool(for: level)
        guard let item = pool.randomElement() ?? Self.csCatalog.first else {
            return Question(text: "1 byte", options: ["8 bits", "4 bits", "16 bits", "2 bits"], correctIndex: 0, maxTime: maxTime)
        }
        return makeCSFundamentalQuestion(from: item, level: level, maxTime: csMaxTime(for: level))
    }

    func makeCSFundamentalQuestion(from item: CSFundamentalItem, level: GameLevel, maxTime: Double) -> Question {
        let timeLimit = csMaxTime(for: level)

        // Godlike: ~28% multi-select by CS topic
        if level == .godlike && Int.random(in: 0..<100) < 28 {
            return makeCSMultiSelectQuestion(seedItem: item, maxTime: timeLimit)
        }

        let useReverse = (level.rawValue >= GameLevel.hard.rawValue) && (Int.random(in: 0..<100) < 35)
        let chosen = pickCSOptions(for: item, level: level, useReverse: useReverse)
        let correctIndex = chosen.firstIndex(where: { $0.key == item.key }) ?? 0

        if useReverse {
            return Question(
                itemKey: item.key,
                text: localizedCSAnswer(for: item),
                subtext: csLocalized("cs_subtext_pick_token", fallback: "Which unit, code, or term matches?"),
                options: chosen.map(\.token),
                correctIndex: correctIndex,
                maxTime: timeLimit
            )
        } else {
            return Question(
                itemKey: item.key,
                text: item.token,
                subtext: csLocalized("cs_subtext_meaning", fallback: "What does this represent or equal?"),
                options: chosen.map { localizedCSAnswer(for: $0) },
                correctIndex: correctIndex,
                maxTime: timeLimit
            )
        }
    }

    private func pickCSOptions(for target: CSFundamentalItem, level: GameLevel, useReverse: Bool) -> [CSFundamentalItem] {
        let targetText = useReverse ? target.token : localizedCSAnswer(for: target)
        var usedTexts: Set<String> = [targetText]
        var picked: [CSFundamentalItem] = [target]

        let sameTopic = Self.csCatalog.filter { $0.topic == target.topic && $0.key != target.key }.shuffled()
        let otherTopic = Self.csCatalog.filter { $0.topic != target.topic && $0.key != target.key }.shuffled()

        let candidates: [CSFundamentalItem]
        switch level {
        case .beginner, .easy:
            candidates = Array(sameTopic.prefix(2)) + Array(otherTopic.prefix(8)) + sameTopic.dropFirst(2)
        case .medium, .hard, .ultimate, .godlike:
            candidates = sameTopic + otherTopic
        }

        for cand in candidates {
            let label = useReverse ? cand.token : localizedCSAnswer(for: cand)
            if !usedTexts.contains(label) {
                usedTexts.insert(label)
                picked.append(cand)
                if picked.count == 4 { break }
            }
        }
        picked.shuffle()
        return picked
    }

    private func makeCSMultiSelectQuestion(seedItem: CSFundamentalItem, maxTime: Double) -> Question {
        let targetTopic = seedItem.topic
        let sameItems = Self.csCatalog.filter { $0.topic == targetTopic }.shuffled()
        let otherItems = Self.csCatalog.filter { $0.topic != targetTopic }.shuffled()
        let correctCount = Int.random(in: 1...3)

        var chosen = Array(sameItems.prefix(correctCount)) + Array(otherItems.prefix(4 - correctCount))
        chosen.shuffle()

        var correctIndices = Set<Int>()
        for (idx, it) in chosen.enumerated() {
            if it.topic == targetTopic {
                correctIndices.insert(idx)
            }
        }

        let topicTitle = localizedCSTopic(targetTopic)
        return Question(
            itemKey: seedItem.key,
            text: topicTitle,
            subtext: csFormat("cs_subtext_multiselect_format", fallback: "Select all: %@", topicTitle),
            options: chosen.map(\.token),
            correctIndex: correctIndices.min() ?? 0,
            maxTime: maxTime,
            interactionMode: .multiSelect(correctIndices: correctIndices)
        )
    }
}
