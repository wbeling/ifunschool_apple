import Foundation

// MARK: - Languages: Greek & Latin Word Roots (57)

enum RootOrigin: String, CaseIterable {
    case greek
    case latin
    case both

    var names: [String: String] {
        switch self {
        case .greek: return ["en": "Greek", "pl": "Grecki", "de": "Griechisch", "es": "Griego", "fr": "Grec", "he": "יווני"]
        case .latin: return ["en": "Latin", "pl": "Łaciński", "de": "Lateinisch", "es": "Latín", "fr": "Latin", "he": "לטיני"]
        case .both: return ["en": "Greek & Latin", "pl": "Grecki i łaciński", "de": "Griechisch & Latein", "es": "Griego y latín", "fr": "Grec et latin", "he": "יווני ולטיני"]
        }
    }

    var pluralChallengeTitles: [String: String] {
        switch self {
        case .greek: return ["en": "Greek Roots", "pl": "Rdzenie greckie", "de": "Griechische Wurzeln", "es": "Raíces griegas", "fr": "Racines grecques", "he": "שורשים יווניים"]
        case .latin: return ["en": "Latin Roots", "pl": "Rdzenie łacińskie", "de": "Lateinische Wurzeln", "es": "Raíces latinas", "fr": "Racines latines", "he": "שורשים לטיניים"]
        case .both: return ["en": "Greek & Latin Roots", "pl": "Rdzenie greckie i łacińskie", "de": "Griechische & lateinische Wurzeln", "es": "Raíces griegas y latinas", "fr": "Racines grecques et latines", "he": "שורשים יווניים ולטיניים"]
        }
    }
}

enum RootDomain: String, CaseIterable {
    case lifeBody
    case natureSpace
    case timeMeasure
    case mindLanguage
    case actionMotion
    case numberQuantity
    case societyPower
}

struct WordRootItem {
    let key: String
    let rootDisplay: String
    let origin: RootOrigin
    let domain: RootDomain
    let conceptGroup: String
    let meanings: [String: String]
    let examples: [String]
    let stems: [String]
    let levels: Set<GameLevel>

    static func extractStems(from display: String) -> [String] {
        display
            .split(separator: "/")
            .map { part in
                part.trimmingCharacters(in: .whitespacesAndNewlines)
                    .replacingOccurrences(of: "-", with: "")
                    .lowercased()
            }
            .filter { !$0.isEmpty }
    }
}

extension QuestionGenerator {

    var allWordRootItems: [WordRootItem] {
        Self.wordRootStorage
    }

    func wordRootByKey(_ key: String) -> WordRootItem? {
        Self.wordRootStorage.first { $0.key == key }
    }

    func wordRootsPool(for level: GameLevel) -> [WordRootItem] {
        Self.wordRootStorage.filter { $0.levels.contains(level) }
    }

    func localizedRootMeaning(for item: WordRootItem) -> String {
        let lang = currentPreferredLanguageCode()
        return item.meanings[lang] ?? item.meanings["en"] ?? item.key
    }

    func localizedRootOrigin(for origin: RootOrigin) -> String {
        let lang = currentPreferredLanguageCode()
        return origin.names[lang] ?? origin.names["en"] ?? origin.rawValue.capitalized
    }

    func localizedRootOriginChallenge(for origin: RootOrigin) -> String {
        let lang = currentPreferredLanguageCode()
        return origin.pluralChallengeTitles[lang] ?? origin.pluralChallengeTitles["en"] ?? origin.rawValue.capitalized
    }

    func localizedRootDetails(for item: WordRootItem) -> [String] {
        let originFmt = NSLocalizedString("root_detail_origin", comment: "Origin: %@")
        let examplesFmt = NSLocalizedString("root_detail_examples", comment: "Examples: %@")
        return [
            String(format: originFmt, localizedRootOrigin(for: item.origin)),
            String(format: examplesFmt, item.examples.joined(separator: ", "))
        ]
    }

    func wordMatchesRoot(_ word: String, root: WordRootItem) -> Bool {
        let lower = word.lowercased()
        if root.examples.contains(where: { $0.lowercased() == lower }) {
            return true
        }
        for stem in root.stems {
            if stem.count >= 3 {
                if lower.contains(stem) { return true }
            } else if stem.count == 2 {
                if lower.hasPrefix(stem) || lower.hasSuffix(stem) { return true }
            }
        }
        return false
    }

    private static func rLoc(_ en: String, _ pl: String, _ de: String, _ es: String, _ fr: String, _ he: String) -> [String: String] {
        ["en": en, "pl": pl, "de": de, "es": es, "fr": fr, "he": he]
    }

    private static func root(
        _ slug: String,
        _ display: String,
        _ origin: RootOrigin,
        _ domain: RootDomain,
        _ concept: String,
        _ levels: Set<GameLevel>,
        _ meanings: [String: String],
        _ examples: [String]
    ) -> WordRootItem {
        WordRootItem(
            key: "root_\(slug)",
            rootDisplay: display,
            origin: origin,
            domain: domain,
            conceptGroup: concept,
            meanings: meanings,
            examples: examples,
            stems: WordRootItem.extractStems(from: display),
            levels: levels
        )
    }

    static let wordRootStorage: [WordRootItem] = [
        // MARK: - Beginner (30 new, 16 overlap +Easy)
        root("bio", "bio-", .greek, .lifeBody, "life", [.beginner, .easy],
             rLoc("life", "życie", "Leben", "vida", "vie", "חיים"),
             ["biology", "biography", "antibiotic"]),
        root("geo", "geo-", .greek, .natureSpace, "earth", [.beginner, .easy],
             rLoc("earth", "ziemia", "Erde", "tierra", "terre", "אדמה / כדור הארץ"),
             ["geography", "geology", "geometry"]),
        root("aqua", "aqua-", .latin, .natureSpace, "water", [.beginner, .easy],
             rLoc("water", "woda", "Wasser", "agua", "eau", "מים"),
             ["aquarium", "aquatic", "aqueduct"]),
        root("hydro", "hydro-", .greek, .natureSpace, "water", [.beginner, .easy],
             rLoc("water", "woda", "Wasser", "agua", "eau", "מים"),
             ["hydrate", "hydroelectric", "hydrogen"]),
        root("therm", "therm-", .greek, .natureSpace, "heat", [.beginner, .easy],
             rLoc("heat", "ciepło", "Wärme", "calor", "chaleur", "חום"),
             ["thermometer", "thermal", "thermos"]),
        root("chron", "chron-", .greek, .timeMeasure, "time", [.beginner, .easy],
             rLoc("time", "czas", "Zeit", "tiempo", "temps", "זמן"),
             ["chronicle", "chronological", "synchronize"]),
        root("photo", "photo-", .greek, .natureSpace, "light", [.beginner, .easy],
             rLoc("light", "światło", "Licht", "luz", "lumière", "אור"),
             ["photograph", "photosynthesis", "photon"]),
        root("phon", "phon-", .greek, .mindLanguage, "sound", [.beginner, .easy],
             rLoc("sound", "dźwięk", "Klang / Ton", "sonido", "son", "צליל / קול"),
             ["telephone", "symphony", "phonics"]),
        root("tele", "tele-", .greek, .timeMeasure, "far", [.beginner, .easy],
             rLoc("far, distant", "daleko", "fern", "lejos", "loin", "רחוק"),
             ["telescope", "television", "telegram"]),
        root("micro", "micro-", .greek, .numberQuantity, "small", [.beginner, .easy],
             rLoc("small", "mały", "klein", "pequeño", "petit", "קטן"),
             ["microscope", "microchip", "microbe"]),
        root("macro", "macro-", .greek, .numberQuantity, "large", [.beginner, .easy],
             rLoc("large", "duży, wielki", "groß", "grande", "grand", "גדול"),
             ["macroscopic", "macroeconomics", "macronutrient"]),
        root("auto", "auto-", .greek, .mindLanguage, "self", [.beginner, .easy],
             rLoc("self", "sam, własny", "selbst", "propio / mismo", "soi-même", "עצמי"),
             ["autograph", "automatic", "autobiography"]),
        root("uni", "uni-", .latin, .numberQuantity, "one", [.beginner],
             rLoc("one", "jeden", "eins", "uno", "un", "אחד"),
             ["unicorn", "uniform", "unite"]),
        root("bi", "bi-", .latin, .numberQuantity, "two", [.beginner],
             rLoc("two", "dwa", "zwei", "dos", "deux", "שניים"),
             ["bicycle", "bilingual", "binoculars"]),
        root("tri", "tri-", .both, .numberQuantity, "three", [.beginner],
             rLoc("three", "trzy", "drei", "tres", "trois", "שלוש"),
             ["triangle", "tricycle", "trio"]),
        root("multi", "multi-", .latin, .numberQuantity, "many", [.beginner],
             rLoc("many", "wiele", "viel", "muchos", "plusieurs", "הרבה / רב"),
             ["multiply", "multicolor", "multimedia"]),
        root("semi", "semi-", .latin, .numberQuantity, "half", [.beginner],
             rLoc("half", "pół", "halb", "medio", "demi", "חצי"),
             ["semicircle", "semifinal", "semicolon"]),
        root("pre", "pre-", .latin, .timeMeasure, "before", [.beginner],
             rLoc("before", "przed", "vor", "antes", "avant", "לפני"),
             ["preview", "predict", "prehistoric"]),
        root("post", "post-", .latin, .timeMeasure, "after", [.beginner],
             rLoc("after", "po", "nach", "después", "après", "אחרי"),
             ["postwar", "postpone", "postscript"]),
        root("sub", "sub-", .latin, .actionMotion, "under", [.beginner],
             rLoc("under", "pod", "unter", "debajo", "sous", "מתחת"),
             ["submarine", "subway", "submerge"]),
        root("super", "super-", .latin, .actionMotion, "over", [.beginner],
             rLoc("above, over", "nad, ponad", "über", "sobre", "au-dessus", "מעל"),
             ["superhero", "supersonic", "superior"]),
        root("trans", "trans-", .latin, .actionMotion, "across", [.beginner],
             rLoc("across", "przez, na drugą stronę", "hinüber / durch", "a través", "à travers", "מעבר ל"),
             ["transport", "translate", "transatlantic"]),
        root("inter", "inter-", .latin, .societyPower, "between", [.beginner],
             rLoc("between", "między", "zwischen", "entre", "entre", "בין"),
             ["international", "internet", "interact"]),
        root("anti", "anti-", .greek, .societyPower, "against", [.beginner, .easy],
             rLoc("against", "przeciw", "gegen", "contra", "contre", "נגד"),
             ["antivirus", "antibiotic", "antidote"]),
        root("logy", "-logy", .greek, .mindLanguage, "study", [.beginner, .easy],
             rLoc("study of", "nauka o", "Lehre / Kunde", "estudio de", "étude de", "חקר / מדע"),
             ["biology", "geology", "ecology"]),
        root("phobia", "-phobia", .greek, .mindLanguage, "fear", [.beginner, .easy],
             rLoc("fear of", "lęk przed", "Angst vor", "miedo a", "peur de", "פחד מ"),
             ["claustrophobia", "arachnophobia", "acrophobia"]),
        root("graph", "-graph", .greek, .mindLanguage, "write", [.beginner, .easy],
             rLoc("write, draw", "pisać, rysować", "schreiben / zeichnen", "escribir / trazar", "écrire / dessiner", "לכתוב / לצייר"),
             ["autograph", "telegraph", "paragraph"]),
        root("scope", "-scope", .greek, .timeMeasure, "watch", [.beginner],
             rLoc("look, watch", "patrzeć, obserwować", "schauen / betrachten", "mirar / observar", "regarder / observer", "להסתכל / לבחון"),
             ["microscope", "telescope", "periscope"]),
        root("meter", "-meter", .greek, .timeMeasure, "measure", [.beginner],
             rLoc("measure", "mierzyć", "messen", "medir", "mesurer", "למדוד"),
             ["thermometer", "kilometer", "barometer"]),
        root("port", "port-", .latin, .actionMotion, "carry", [.beginner],
             rLoc("carry", "nosić, przewozić", "tragen", "llevar", "porter", "לשאת"),
             ["portable", "transport", "export"]),

        // MARK: - Easy (30 new, 15 overlap +Medium)
        root("aud", "aud-", .latin, .mindLanguage, "hear", [.easy, .medium],
             rLoc("hear", "słyszeć", "hören", "oír", "entendre", "לשמוע"),
             ["audio", "audience", "auditorium"]),
        root("vis", "vis- / vid-", .latin, .mindLanguage, "see", [.easy, .medium],
             rLoc("see", "widzieć", "sehen", "ver", "voir", "לראות"),
             ["vision", "video", "invisible"]),
        root("spect", "spect-", .latin, .mindLanguage, "see", [.easy, .medium],
             rLoc("look, watch", "patrzeć, oglądać", "schauen / blicken", "mirar", "regarder", "להביט"),
             ["spectator", "inspect", "spectacle"]),
        root("dict", "dict-", .latin, .mindLanguage, "speak", [.easy, .medium],
             rLoc("say, speak", "mówić", "sagen / sprechen", "decir", "dire", "לומר / לדבר"),
             ["dictionary", "predict", "dictate"]),
        root("scrib", "scrib- / script-", .latin, .mindLanguage, "write", [.easy, .medium],
             rLoc("write", "pisać", "schreiben", "escribir", "écrire", "לכתוב"),
             ["describe", "manuscript", "prescription"]),
        root("rupt", "rupt-", .latin, .actionMotion, "break", [.easy, .medium],
             rLoc("break", "łamać, przerywać", "brechen", "romper", "rompre", "לשבור"),
             ["erupt", "interrupt", "bankrupt"]),
        root("struct", "struct-", .latin, .actionMotion, "build", [.easy, .medium],
             rLoc("build", "budować", "bauen", "construir", "construire", "לבנות"),
             ["structure", "construct", "instruct"]),
        root("tract", "tract-", .latin, .actionMotion, "pull", [.easy, .medium],
             rLoc("pull, drag", "ciągnąć", "ziehen", "tirar / arrastrar", "tirer", "למשוך"),
             ["tractor", "attract", "extract"]),
        root("ject", "ject-", .latin, .actionMotion, "throw", [.easy, .medium],
             rLoc("throw", "rzucać", "werfen", "lanzar", "jeter", "לזרוק"),
             ["eject", "project", "inject"]),
        root("ped", "ped- / pod-", .both, .lifeBody, "foot", [.easy, .medium],
             rLoc("foot", "stopa", "Fuß", "pie", "pied", "רגל"),
             ["pedal", "pedestrian", "tripod"]),
        root("man", "man- / manu-", .latin, .lifeBody, "hand", [.easy, .medium],
             rLoc("hand", "ręka, dłoń", "Hand", "mano", "main", "יד"),
             ["manual", "manuscript", "manufacture"]),
        root("cent", "cent-", .latin, .numberQuantity, "hundred", [.easy],
             rLoc("hundred", "sto", "hundert", "cien", "cent", "מאה"),
             ["century", "centimeter", "percent"]),
        root("milli", "milli-", .latin, .numberQuantity, "thousand", [.easy],
             rLoc("thousandth / thousand", "tysiąc / tysięczna", "Tausend / Tausendstel", "mil / milésima", "mille / millième", "אלף / אלפית"),
             ["millimeter", "millennium", "milligram"]),
        root("kilo", "kilo-", .greek, .numberQuantity, "thousand", [.easy],
             rLoc("thousand", "tysiąc", "tausend", "mil", "mille", "אלף"),
             ["kilometer", "kilogram", "kilowatt"]),
        root("quad", "quad-", .latin, .numberQuantity, "four", [.easy],
             rLoc("four", "cztery", "vier", "cuatro", "quatre", "ארבע"),
             ["quadrilateral", "quadruped", "quarter"]),
        root("pent", "pent-", .greek, .numberQuantity, "five", [.easy],
             rLoc("five", "pięć", "fünf", "cinco", "cinq", "חמש"),
             ["pentagon", "pentathlon", "pentagram"]),
        root("hex", "hex-", .greek, .numberQuantity, "six", [.easy],
             rLoc("six", "sześć", "sechs", "seis", "six", "שש"),
             ["hexagon", "hexapod", "hexadecimal"]),
        root("oct", "oct-", .both, .numberQuantity, "eight", [.easy],
             rLoc("eight", "osiem", "acht", "ocho", "huit", "שמונה"),
             ["octopus", "octagon", "octave"]),
        root("dec", "dec-", .both, .numberQuantity, "ten", [.easy],
             rLoc("ten", "dziesięć", "zehn", "diez", "dix", "עשר"),
             ["decade", "decimal", "decathlon"]),
        root("poly", "poly-", .greek, .numberQuantity, "many", [.easy, .medium],
             rLoc("many", "wiele, liczny", "viel / mehrfach", "muchos", "plusieurs", "רב / מרובה"),
             ["polygon", "polyglot", "polymer"]),
        root("mono", "mono-", .greek, .numberQuantity, "one", [.easy, .medium],
             rLoc("single, one", "jeden, pojedynczy", "einzeln / eins", "uno / único", "un / seul", "אחד / יחיד"),
             ["monologue", "monopoly", "monochrome"]),
        root("astro", "astro-", .greek, .natureSpace, "star", [.easy],
             rLoc("star", "gwiazda", "Stern", "estrella", "étoile", "כוכב"),
             ["astronomy", "astronaut", "asteroid"]),
        root("luna", "luna-", .latin, .natureSpace, "moon", [.easy],
             rLoc("moon", "księżyc", "Mond", "luna", "lune", "ירח"),
             ["lunar", "lunacy", "lunette"]),
        root("sol", "sol-", .latin, .natureSpace, "sun", [.easy],
             rLoc("sun", "słońce", "Sonne", "sol", "soleil", "שמש"),
             ["solar", "solstice", "parasol"]),
        root("terra", "terra-", .latin, .natureSpace, "earth", [.easy],
             rLoc("land, earth", "ziemia, ląd", "Land / Erde", "tierra", "terre", "ארץ / יבשה"),
             ["terrain", "territory", "Mediterranean"]),
        root("mar", "mar-", .latin, .natureSpace, "sea", [.easy],
             rLoc("sea", "morze", "Meer", "mar", "mer", "ים"),
             ["marine", "submarine", "maritime"]),
        root("dent", "dent-", .latin, .lifeBody, "tooth", [.easy],
             rLoc("tooth", "ząb", "Zahn", "diente", "dent", "שן"),
             ["dentist", "dental", "trident"]),
        root("cardio", "cardio-", .greek, .lifeBody, "heart", [.easy, .medium],
             rLoc("heart", "serce", "Herz", "corazón", "cœur", "לב"),
             ["cardiology", "cardiac", "electrocardiogram"]),
        root("derm", "derm-", .greek, .lifeBody, "skin", [.easy, .medium],
             rLoc("skin", "skóra", "Haut", "piel", "peau", "עור"),
             ["dermatology", "epidermis", "pachyderm"]),
        root("zoo", "zoo-", .greek, .lifeBody, "animal", [.easy],
             rLoc("animal", "zwierzę", "Tier", "animal", "animal", "חיה"),
             ["zoology", "protozoa", "zodiac"]),

        // MARK: - Medium (30 new, 17 overlap +Hard)
        root("bene", "bene-", .latin, .societyPower, "good", [.medium, .hard],
             rLoc("good, well", "dobry, dobrze", "gut / wohl", "bien / bueno", "bien / bon", "טוב"),
             ["benefit", "benevolent", "benediction"]),
        root("mal", "mal-", .latin, .societyPower, "bad", [.medium, .hard],
             rLoc("bad, ill", "zły, źle", "schlecht / übel", "malo", "mal", "רע"),
             ["malfunction", "malice", "malnutrition"]),
        root("cred", "cred-", .latin, .mindLanguage, "believe", [.medium, .hard],
             rLoc("believe", "wierzyć", "glauben", "creer", "croire", "להאמין"),
             ["credit", "credible", "incredible"]),
        root("duc", "duc- / duct-", .latin, .actionMotion, "lead", [.medium, .hard],
             rLoc("lead", "prowadzić", "führen", "guiar / conducir", "conduire", "להוביל"),
             ["conduct", "educate", "aqueduct"]),
        root("fer", "fer-", .latin, .actionMotion, "carry", [.medium, .hard],
             rLoc("bear, carry", "nieść, przenosić", "tragen / bringen", "llevar", "porter", "לשאת"),
             ["transfer", "conifer", "ferry"]),
        root("flect", "flect- / flex-", .latin, .actionMotion, "bend", [.medium, .hard],
             rLoc("bend", "zginać", "biegen", "doblar", "plier", "לכופף"),
             ["flexible", "reflect", "deflect"]),
        root("form", "form-", .latin, .natureSpace, "shape", [.medium],
             rLoc("shape", "kształt", "Form / Gestalt", "forma", "forme", "צורה"),
             ["transform", "uniform", "reform"]),
        root("grad", "grad- / gress-", .latin, .actionMotion, "step", [.medium, .hard],
             rLoc("step, go", "krok, iść", "Schritt / gehen", "paso / avanzar", "pas / marcher", "צעד / ללכת"),
             ["graduate", "progress", "digress"]),
        root("mit", "mit- / miss-", .latin, .actionMotion, "send", [.medium, .hard],
             rLoc("send", "wysyłać", "senden / schicken", "enviar", "envoyer", "לשלוח"),
             ["transmit", "mission", "dismiss"]),
        root("mob", "mob- / mot-", .latin, .actionMotion, "move", [.medium],
             rLoc("move", "ruszać się", "bewegen", "mover", "mouvoir", "לנוע"),
             ["mobile", "motion", "locomotive"]),
        root("pel", "pel- / puls-", .latin, .actionMotion, "push", [.medium, .hard],
             rLoc("drive, push", "pchać, napędzać", "treiben / stoßen", "impulsar", "pousser", "לדחוף"),
             ["propel", "repel", "impulse"]),
        root("pend", "pend- / pens-", .latin, .actionMotion, "hang", [.medium, .hard],
             rLoc("hang, weigh", "wisieć, ważyć", "hängen / wiegen", "colgar / pesar", "pendre / peser", "לתלות / לשקול"),
             ["pendulum", "suspend", "depend"]),
        root("pos", "pos- / pon-", .latin, .actionMotion, "place", [.medium],
             rLoc("place, put", "kłaść, umieszczać", "stellen / legen", "poner / colocar", "poser / placer", "להניח / לשים"),
             ["compose", "deposit", "opponent"]),
        root("vert", "vert- / vers-", .latin, .actionMotion, "turn", [.medium, .hard],
             rLoc("turn", "obracać, zwracać", "drehen / wenden", "girar / volver", "tourner", "להסתובב / להפוך"),
             ["reverse", "convert", "introvert"]),
        root("voc", "voc- / vok-", .latin, .mindLanguage, "speak", [.medium, .hard],
             rLoc("voice, call", "głos, wołać", "Stimme / rufen", "voz / llamar", "voix / appeler", "קול / לקרוא"),
             ["vocal", "vocabulary", "evoke"]),
        root("viv", "viv- / vit-", .latin, .lifeBody, "life", [.medium],
             rLoc("live, life", "żyć, życie", "leben", "vivir / vida", "vivre / vie", "לחיות / חיים"),
             ["vivid", "survive", "vitamin"]),
        root("mort", "mort-", .latin, .lifeBody, "death", [.medium, .hard],
             rLoc("death", "śmierć", "Tod", "muerte", "mort", "מוות"),
             ["mortal", "immortal", "mortuary"]),
        root("corp", "corp-", .latin, .lifeBody, "body", [.medium],
             rLoc("body", "ciało", "Körper", "cuerpo", "corps", "גוף"),
             ["corpse", "corporation", "incorporate"]),
        root("cap", "cap- / capit-", .latin, .lifeBody, "head", [.medium],
             rLoc("head", "głowa", "Kopf", "cabeza", "tête", "ראש"),
             ["capital", "captain", "decapitate"]),
        root("temp", "temp-", .latin, .timeMeasure, "time", [.medium],
             rLoc("time", "czas", "Zeit", "tiempo", "temps", "זמן"),
             ["temporary", "tempo", "contemporary"]),
        root("loc", "loc-", .latin, .natureSpace, "place", [.medium],
             rLoc("place", "miejsce", "Ort", "lugar", "lieu", "מקום"),
             ["local", "locate", "locomotive"]),
        root("lum", "lum- / luc-", .latin, .natureSpace, "light", [.medium],
             rLoc("light", "światło", "Licht", "luz", "lumière", "אור"),
             ["luminous", "illuminate", "translucent"]),
        root("psych", "psych-", .greek, .mindLanguage, "mind", [.medium, .hard],
             rLoc("mind, soul", "umysł, dusza", "Geist / Seele", "mente / alma", "esprit / âme", "נפש / מוח"),
             ["psychology", "psychic", "psychiatry"]),
        root("path", "path-", .greek, .mindLanguage, "feel", [.medium, .hard],
             rLoc("feeling, disease", "uczucie, choroba", "Gefühl / Leiden", "sentimiento / mal", "émotion / mal", "רגש / סבל"),
             ["empathy", "sympathy", "pathology"]),
        root("phil", "phil-", .greek, .mindLanguage, "love", [.medium, .hard],
             rLoc("love", "miłość", "Liebe", "amor", "amour", "אהבה"),
             ["philosophy", "philanthropist", "bibliophile"]),
        root("biblio", "biblio-", .greek, .mindLanguage, "book", [.medium],
             rLoc("book", "książka", "Buch", "libro", "livre", "ספר"),
             ["bibliography", "bibliophile", "Bible"]),
        root("demo", "demo-", .greek, .societyPower, "people", [.medium, .hard],
             rLoc("people", "lud, ludzie", "Volk", "pueblo", "peuple", "עם / אנשים"),
             ["democracy", "demographics", "epidemic"]),
        root("cracy", "-cracy / -crat", .greek, .societyPower, "rule", [.medium],
             rLoc("rule, power", "władza, rządy", "Herrschaft / Macht", "gobierno / poder", "pouvoir / règle", "שלטון / כוח"),
             ["democracy", "aristocrat", "bureaucracy"]),
        root("arch", "arch-", .greek, .societyPower, "chief", [.medium],
             rLoc("chief, ancient", "główny, dawny", "oberst / alt", "jefe / antiguo", "chef / ancien", "ראשי / קדום"),
             ["monarch", "architect", "archaeology"]),
        root("omni", "omni-", .latin, .numberQuantity, "all", [.medium],
             rLoc("all, every", "wszystko, każdy", "alle / gesamt", "todo", "tout", "הכל / כל"),
             ["omnivore", "omnipresent", "omniscient"]),

        // MARK: - Hard (30 new, 14 overlap +Ultimate)
        root("anthrop", "anthrop-", .greek, .lifeBody, "human", [.hard, .ultimate],
             rLoc("human", "człowiek", "Mensch", "humano", "humain", "אדם"),
             ["anthropology", "philanthropist", "misanthrope"]),
        root("morph", "morph-", .greek, .natureSpace, "shape", [.hard, .ultimate],
             rLoc("form, shape", "forma, kształt", "Form / Gestalt", "forma", "forme", "צורה"),
             ["metamorphosis", "amorphous", "morphology"]),
        root("nym", "nym- / onym-", .greek, .mindLanguage, "name", [.hard, .ultimate],
             rLoc("name", "imię, nazwa", "Name", "nombre", "nom", "שם"),
             ["synonym", "antonym", "anonymous"]),
        root("ortho", "ortho-", .greek, .societyPower, "straight", [.hard, .ultimate],
             rLoc("straight, right", "prosty, poprawny", "gerade / richtig", "recto / correcto", "droit / correct", "ישר / נכון"),
             ["orthodontist", "orthodox", "orthography"]),
        root("pan", "pan-", .greek, .numberQuantity, "all", [.hard],
             rLoc("all, everywhere", "wszystko, wszędzie", "all / gesamt", "todo", "tout", "הכל"),
             ["pandemic", "panorama", "pantheon"]),
        root("peri", "peri-", .greek, .natureSpace, "around", [.hard],
             rLoc("around", "wokół", "um ... herum", "alrededor", "autour", "מסביב"),
             ["perimeter", "periscope", "peripheral"]),
        root("syn", "syn- / sym-", .greek, .societyPower, "together", [.hard, .ultimate],
             rLoc("together, with", "razem, z", "zusammen / mit", "junto / con", "ensemble / avec", "יחד / עם"),
             ["synchronize", "symphony", "symbiosis"]),
        root("hyper", "hyper-", .greek, .actionMotion, "over", [.hard],
             rLoc("over, excessive", "nad, nadmierny", "über / übermäßig", "sobre / excesivo", "au-delà / excessif", "מעל / מוגזם"),
             ["hyperactive", "hyperbole", "hypertension"]),
        root("hypo", "hypo-", .greek, .actionMotion, "under", [.hard],
             rLoc("under, below", "pod, poniżej", "unter / zu wenig", "bajo / debajo", "sous / en dessous", "מתחת"),
             ["hypothermia", "hypothesis", "hypodermic"]),
        root("eu", "eu-", .greek, .societyPower, "good", [.hard, .ultimate],
             rLoc("good, pleasant", "dobry, miły", "gut / wohl", "bueno / grato", "bon / agréable", "טוב / נעים"),
             ["euphoria", "eulogy", "euphemism"]),
        root("dys", "dys-", .greek, .societyPower, "bad", [.hard, .ultimate],
             rLoc("bad, difficult", "zły, trudny", "schlecht / gestört", "malo / difícil", "mauvais / difficile", "רע / לקוי"),
             ["dysfunction", "dystopia", "dyslexia"]),
        root("neo", "neo-", .greek, .timeMeasure, "new", [.hard],
             rLoc("new", "nowy", "neu", "nuevo", "nouveau", "חדש"),
             ["Neolithic", "neonate", "neologism"]),
        root("paleo", "paleo-", .greek, .timeMeasure, "ancient", [.hard],
             rLoc("ancient, old", "dawny, starożytny", "uralt / alt", "antiguo", "ancien", "קדום / עתיק"),
             ["paleontology", "Paleolithic", "paleography"]),
        root("pyro", "pyro-", .greek, .natureSpace, "fire", [.hard],
             rLoc("fire", "ogień", "Feuer", "fuego", "feu", "אש"),
             ["pyrotechnics", "pyromania", "pyroclastic"]),
        root("lith", "lith-", .greek, .natureSpace, "stone", [.hard, .ultimate],
             rLoc("stone", "kamień", "Stein", "piedra", "pierre", "אבן"),
             ["monolith", "Neolithic", "lithosphere"]),
        root("helio", "helio-", .greek, .natureSpace, "sun", [.hard],
             rLoc("sun", "słońce", "Sonne", "sol", "soleil", "שמש"),
             ["heliocentric", "helium", "heliotrope"]),
        root("cosmo", "cosmo-", .greek, .natureSpace, "universe", [.hard],
             rLoc("universe, order", "wszechświat, porządek", "Weltall / Ordnung", "universo / orden", "univers / ordre", "יקום / סדר"),
             ["cosmos", "cosmopolitan", "microcosm"]),
        root("kine", "kine- / cine-", .greek, .actionMotion, "move", [.hard, .ultimate],
             rLoc("movement", "ruch", "Bewegung", "movimiento", "mouvement", "תנועה"),
             ["kinetic", "cinema", "telekinesis"]),
        root("hemi", "hemi-", .greek, .numberQuantity, "half", [.hard],
             rLoc("half", "pół, połowa", "halb", "mitad", "moitié / demi", "חצי"),
             ["hemisphere", "hemicycle", "hemiplegia"]),
        root("pseudo", "pseudo-", .greek, .mindLanguage, "false", [.hard, .ultimate],
             rLoc("false", "fałszywy", "falsch / scheinbar", "falso", "faux", "כוזב / מזויף"),
             ["pseudonym", "pseudoscience", "pseudopod"]),
        root("crypt", "crypt-", .greek, .mindLanguage, "hidden", [.hard, .ultimate],
             rLoc("hidden", "ukryty", "verborgen", "oculto", "caché", "נסתר / מוצפן"),
             ["cryptography", "encrypt", "cryptic"]),
        root("equi", "equi-", .latin, .numberQuantity, "equal", [.hard],
             rLoc("equal", "równy", "gleich", "igual", "égal", "שווה"),
             ["equivalent", "equinox", "equilibrium"]),
        root("magn", "magn-", .latin, .numberQuantity, "large", [.hard],
             rLoc("great, large", "wielki", "groß", "grande", "grand", "גדול / רב"),
             ["magnify", "magnificent", "magnanimous"]),
        root("brev", "brev-", .latin, .timeMeasure, "short", [.hard],
             rLoc("short", "krótki", "kurz", "corto / breve", "court / bref", "קצר"),
             ["abbreviate", "brevity", "brief"]),
        root("nov", "nov-", .latin, .timeMeasure, "new", [.hard],
             rLoc("new", "nowy", "neu", "nuevo", "nouveau", "חדש"),
             ["novel", "innovate", "renovate"]),
        root("ver", "ver-", .latin, .mindLanguage, "true", [.hard, .ultimate],
             rLoc("true", "prawdziwy", "wahr", "verdadero", "vrai", "אמת"),
             ["verify", "verdict", "veracity"]),
        root("fid", "fid-", .latin, .societyPower, "trust", [.hard, .ultimate],
             rLoc("trust, faith", "zaufanie, wiara", "Vertrauen / Treue", "fe / confianza", "foi / confiance", "אמון / אמונה"),
             ["confident", "fidelity", "perfidy"]),
        root("leg", "leg- / lex-", .latin, .societyPower, "law", [.hard],
             rLoc("law", "prawo", "Gesetz", "ley", "loi", "חוק"),
             ["legal", "legislature", "privilege"]),
        root("pac", "pac-", .latin, .societyPower, "peace", [.hard],
             rLoc("peace", "pokój", "Frieden", "paz", "paix", "שלום"),
             ["pacify", "Pacific", "pact"]),
        root("bell", "bell-", .latin, .societyPower, "war", [.hard, .ultimate],
             rLoc("war", "wojna", "Krieg", "guerra", "guerre", "מלחמה"),
             ["belligerent", "rebellion", "antebellum"]),

        // MARK: - Ultimate (30 new, 12 overlap +Godlike)
        root("amb", "amb- / ambi-", .latin, .numberQuantity, "both", [.ultimate, .godlike],
             rLoc("both, around", "oba, wokół", "beide / um", "ambos", "les deux", "שניהם"),
             ["ambidextrous", "ambiguous", "ambient"]),
        root("anim", "anim-", .latin, .lifeBody, "spirit", [.ultimate],
             rLoc("spirit, breath", "duch, oddech", "Geist / Atem", "espíritu / ánimo", "esprit / souffle", "רוח / נשימה"),
             ["animate", "unanimous", "magnanimous"]),
        root("carn", "carn-", .latin, .lifeBody, "flesh", [.ultimate],
             rLoc("flesh", "mięso, ciało", "Fleisch", "carne", "chair", "בשר"),
             ["carnivore", "incarnate", "carnival"]),
        root("cid", "cid- / cis-", .latin, .actionMotion, "cut", [.ultimate, .godlike],
             rLoc("cut, kill", "ciąć, zabijać", "schneiden / töten", "cortar / matar", "couper / tuer", "לחתוך"),
             ["incision", "concise", "pesticide"]),
        root("clam", "clam- / claim-", .latin, .mindLanguage, "shout", [.ultimate],
             rLoc("shout, cry", "wołać, krzyczeć", "rufen / schreien", "clamar / gritar", "crier / proclamer", "לצעוק"),
             ["exclaim", "proclaim", "clamor"]),
        root("clud", "clud- / clus-", .latin, .actionMotion, "close", [.ultimate, .godlike],
             rLoc("close, shut", "zamykać", "schließen", "cerrar", "fermer", "לסגור"),
             ["include", "exclude", "recluse"]),
        root("cogn", "cogn- / gnos-", .both, .mindLanguage, "know", [.ultimate, .godlike],
             rLoc("know", "wiedzieć, znać", "wissen / erkennen", "saber / conocer", "connaître", "לדעת / להכיר"),
             ["recognize", "cognition", "diagnosis"]),
        root("curr", "curr- / curs-", .latin, .actionMotion, "run", [.ultimate],
             rLoc("run", "biec, płynąć", "laufen", "correr", "courir", "לרוץ"),
             ["current", "excursion", "precursor"]),
        root("err", "err-", .latin, .actionMotion, "wander", [.ultimate, .godlike],
             rLoc("wander, stray", "błądzić", "irren / umherziehen", "errar / vagar", "errer", "לתעות / לטעות"),
             ["error", "erratic", "aberration"]),
        root("fac", "fac- / fic-", .latin, .actionMotion, "make", [.ultimate],
             rLoc("make, do", "robić, tworzyć", "machen / tun", "hacer", "faire", "לעשות / ליצור"),
             ["factory", "artifact", "beneficial"]),
        root("frag", "frag- / fract-", .latin, .actionMotion, "break", [.ultimate],
             rLoc("break", "łamać, kruszyć", "brechen", "romper / quebrar", "briser", "לשבור"),
             ["fragile", "fracture", "refraction"]),
        root("gen", "gen-", .both, .lifeBody, "birth", [.ultimate],
             rLoc("birth, kind", "narodziny, rodzaj", "Geburt / Art", "nacimiento / tipo", "naissance / genre", "לידה / סוג"),
             ["genetics", "generate", "indigenous"]),
        root("greg", "greg-", .latin, .societyPower, "flock", [.ultimate, .godlike],
             rLoc("flock, herd", "stado, gromada", "Herde / Schar", "rebaño / grupo", "troupeau", "עדר / קבוצה"),
             ["gregarious", "congregate", "segregate"]),
        root("jur", "jur- / jus-", .latin, .societyPower, "law", [.ultimate],
             rLoc("law, swear", "prawo, przysięga", "Recht / schwören", "ley / jurar", "droit / jurer", "חוק / להישבע"),
             ["jury", "perjury", "justice"]),
        root("loqu", "loqu- / locut-", .latin, .mindLanguage, "speak", [.ultimate, .godlike],
             rLoc("speak", "mówić", "sprechen", "hablar", "parler", "לדבר"),
             ["eloquent", "loquacious", "soliloquy"]),
        root("mut", "mut-", .latin, .actionMotion, "change", [.ultimate],
             rLoc("change", "zmieniać", "ändern", "cambiar", "changer", "להשתנות"),
             ["mutate", "immutable", "commute"]),
        root("nat", "nat-", .latin, .lifeBody, "birth", [.ultimate],
             rLoc("born", "urodzony", "geboren", "nacido", "né", "נולד"),
             ["native", "prenatal", "innate"]),
        root("noc", "noc- / nox-", .latin, .lifeBody, "harm", [.ultimate, .godlike],
             rLoc("harm", "szkodzić", "schaden", "dañar", "nuire", "להזיק"),
             ["innocent", "noxious", "innocuous"]),
        root("plac", "plac-", .latin, .mindLanguage, "calm", [.ultimate, .godlike],
             rLoc("please, calm", "łagodzić, uspokajać", "besänftigen", "calmar / agradar", "apaiser", "לרצות / להרגיע"),
             ["placate", "placid", "implacable"]),
        root("pugn", "pugn-", .latin, .societyPower, "fight", [.ultimate, .godlike],
             rLoc("fight", "walczyć", "kämpfen", "luchar", "combattre", "להילחם"),
             ["pugnacious", "repugnant", "impugn"]),
        root("quer", "quer- / quis-", .latin, .mindLanguage, "ask", [.ultimate],
             rLoc("ask, seek", "pytać, szukać", "fragen / suchen", "preguntar / buscar", "demander / chercher", "לשאול / לחפש"),
             ["inquire", "exquisite", "inquisitive"]),
        root("sanct", "sanct-", .latin, .societyPower, "holy", [.ultimate],
             rLoc("holy", "święty", "heilig", "santo / sagrado", "sacré", "קדוש"),
             ["sanctuary", "sanctify", "sacrosanct"]),
        root("sed", "sed- / sess-", .latin, .actionMotion, "sit", [.ultimate],
             rLoc("sit, settle", "siedzieć", "sitzen", "sentarse", "asseoir", "לשבת"),
             ["sedentary", "session", "sediment"]),
        root("sent", "sent- / sens-", .latin, .mindLanguage, "feel", [.ultimate],
             rLoc("feel", "czuć", "fühlen", "sentir", "sentir", "להרגיש"),
             ["sentiment", "sensitive", "consensus"]),
        root("sequ", "sequ- / secut-", .latin, .timeMeasure, "follow", [.ultimate],
             rLoc("follow", "iść za, następować", "folgen", "seguir", "suivre", "לעקוב / לבוא אחרי"),
             ["sequence", "consequence", "consecutive"]),
        root("somn", "somn-", .latin, .lifeBody, "sleep", [.ultimate, .godlike],
             rLoc("sleep", "sen", "Schlaf", "sueño", "sommeil", "שינה"),
             ["insomnia", "somnambulist", "somnolent"]),
        root("ten", "ten- / tain-", .latin, .actionMotion, "hold", [.ultimate],
             rLoc("hold", "trzymać", "halten", "sostener / tener", "tenir", "להחזיק"),
             ["tenacious", "retain", "sustain"]),
        root("vac", "vac-", .latin, .natureSpace, "empty", [.ultimate],
             rLoc("empty", "pusty", "leer", "vacío", "vide", "ריק"),
             ["vacuum", "vacant", "evacuate"]),
        root("vor", "vor-", .latin, .lifeBody, "eat", [.ultimate],
             rLoc("eat, devour", "jeść, pożerać", "fressen / essen", "devorar / comer", "dévorer", "לאכול / לטרוף"),
             ["carnivore", "omnivore", "voracious"]),
        root("xeno", "xeno-", .greek, .societyPower, "foreign", [.ultimate, .godlike],
             rLoc("foreign, stranger", "obcy", "fremd", "extranjero / extraño", "étranger", "זר"),
             ["xenophobia", "xenon", "xenolith"]),

        // MARK: - Godlike (30 new + 12 overlap = 42)
        root("acer", "acer- / acri-", .latin, .natureSpace, "sharp", [.godlike],
             rLoc("sharp, bitter", "ostry, gorzki", "scharf / bitter", "agrio / acre", "âcre / amer", "חד / מר"),
             ["acrid", "acrimony", "exacerbate"]),
        root("aesthet", "aesthet-", .greek, .mindLanguage, "beauty", [.godlike],
             rLoc("perception, beauty", "piękno, odczucie", "Wahrnehmung / Schönheit", "estética / percepción", "beauté / perception", "אסתטיקה / תחושה"),
             ["aesthetic", "anesthesia", "synesthesia"]),
        root("agog", "agog-", .greek, .actionMotion, "lead", [.godlike],
             rLoc("lead, guide", "prowadzić", "führen / leiten", "guiar / conducir", "guider", "להדריך / להוביל"),
             ["pedagogue", "demagogue", "synagogue"]),
        root("ambul", "ambul-", .latin, .actionMotion, "foot", [.godlike],
             rLoc("walk", "chodzić", "gehen / wandeln", "caminar", "marcher", "ללכת"),
             ["ambulance", "somnambulist", "preamble"]),
        root("amphi", "amphi-", .greek, .numberQuantity, "both", [.godlike],
             rLoc("both sides", "po obu stronach", "beidseitig", "ambos lados", "des deux côtés", "שני הצדדים"),
             ["amphibian", "amphitheater", "amphibious"]),
        root("caco", "caco-", .greek, .societyPower, "bad", [.godlike],
             rLoc("harsh, bad", "zły, szorstki", "schlecht / rau", "malo / áspero", "mauvais / rude", "צורם / רע"),
             ["cacophony", "cacography", "cachexia"]),
        root("calli", "calli-", .greek, .mindLanguage, "fair", [.godlike],
             rLoc("beautiful", "piękny", "schön", "hermoso", "beau", "יפה"),
             ["calligraphy", "calisthenics", "Calliope"]),
        root("carp", "carp-", .greek, .natureSpace, "fruit", [.godlike],
             rLoc("fruit", "owoc", "Frucht", "fruto", "fruit", "פרי"),
             ["pericarp", "endocarp", "polycarpic"]),
        root("cephal", "cephal-", .greek, .lifeBody, "head", [.godlike],
             rLoc("head", "głowa", "Kopf", "cabeza", "tête", "ראש"),
             ["cephalopod", "encephalitis", "hydrocephalus"]),
        root("chrom", "chrom-", .greek, .natureSpace, "color", [.godlike],
             rLoc("color", "kolor, barwa", "Farbe", "color", "couleur", "צבע"),
             ["chromosome", "monochrome", "chromatic"]),
        root("dendr", "dendr-", .greek, .natureSpace, "tree", [.godlike],
             rLoc("tree", "drzewo", "Baum", "árbol", "arbre", "עץ"),
             ["dendrite", "rhododendron", "dendrochronology"]),
        root("dox", "dox-", .greek, .mindLanguage, "opinion", [.godlike],
             rLoc("opinion, belief", "pogląd, wiara", "Meinung / Glaube", "opinión / creencia", "opinion / croyance", "דעה / אמונה"),
             ["orthodox", "paradox", "heterodox"]),
        root("erg", "erg- / urg-", .greek, .actionMotion, "work", [.godlike],
             rLoc("work", "praca", "Arbeit / Kraft", "trabajo", "travail", "עבודה"),
             ["energy", "synergy", "metallurgy"]),
        root("gam", "gam-", .greek, .societyPower, "marriage", [.godlike],
             rLoc("marriage, union", "małżeństwo, związek", "Ehe / Verbindung", "matrimonio / unión", "mariage / union", "נישואין / איחוד"),
             ["monogamy", "gamete", "amalgam"]),
        root("gloss", "gloss- / glot-", .greek, .mindLanguage, "tongue", [.godlike],
             rLoc("tongue, language", "język", "Zunge / Sprache", "lengua / idioma", "langue", "לשון / שפה"),
             ["glossary", "polyglot", "epiglottis"]),
        root("hemo", "hemo- / hemat-", .greek, .lifeBody, "blood", [.godlike],
             rLoc("blood", "krew", "Blut", "sangre", "sang", "דם"),
             ["hemoglobin", "hemorrhage", "hematology"]),
        root("hippo", "hippo-", .greek, .lifeBody, "horse", [.godlike],
             rLoc("horse", "koń", "Pferd", "caballo", "cheval", "סוס"),
             ["hippopotamus", "hippodrome", "hippocampus"]),
        root("ichthy", "ichthy-", .greek, .lifeBody, "fish", [.godlike],
             rLoc("fish", "ryba", "Fisch", "pez", "poisson", "דג"),
             ["ichthyology", "ichthyosaur", "ichthyoid"]),
        root("ideo", "ideo-", .greek, .mindLanguage, "idea", [.godlike],
             rLoc("idea, thought", "idea, myśl", "Idee / Gedanke", "idea", "idée", "רעיון"),
             ["ideology", "ideogram", "idiosyncrasy"]),
        root("iso", "iso-", .greek, .numberQuantity, "equal", [.godlike],
             rLoc("equal, same", "równy, taki sam", "gleich", "igual / mismo", "égal / même", "שווה / זהה"),
             ["isobar", "isotope", "isosceles"]),
        root("leuko", "leuko-", .greek, .natureSpace, "white", [.godlike],
             rLoc("white", "biały", "weiß", "blanco", "blanc", "לבן"),
             ["leukocyte", "leukemia", "leukoplakia"]),
        root("mega", "mega- / megalo-", .greek, .numberQuantity, "large", [.godlike],
             rLoc("great, huge", "wielki, ogromny", "riesig / groß", "enorme / grande", "grand / énorme", "ענק / גדול"),
             ["megaphone", "megalith", "megalomania"]),
        root("melan", "melan-", .greek, .natureSpace, "black", [.godlike],
             rLoc("black, dark", "czarny, ciemny", "schwarz / dunkel", "negro / oscuro", "noir / sombre", "שחור / כהה"),
             ["melanin", "melancholy", "melanoma"]),
        root("mnem", "mnem-", .greek, .mindLanguage, "memory", [.godlike],
             rLoc("memory", "pamięć", "Gedächtnis", "memoria", "mémoire", "זיכרון"),
             ["mnemonic", "amnesia", "amnesty"]),
        root("necro", "necro-", .greek, .lifeBody, "death", [.godlike],
             rLoc("dead", "martwy", "tot", "muerto", "mort", "מת"),
             ["necropolis", "necrosis", "necromancer"]),
        root("odont", "odont-", .greek, .lifeBody, "tooth", [.godlike],
             rLoc("tooth", "ząb", "Zahn", "diente", "dent", "שן"),
             ["orthodontist", "periodontal", "mastodon"]),
        root("ornith", "ornith-", .greek, .lifeBody, "bird", [.godlike],
             rLoc("bird", "ptak", "Vogel", "ave", "oiseau", "ציפור"),
             ["ornithology", "ornithopter", "ornithopod"]),
        root("oste", "oste-", .greek, .lifeBody, "bone", [.godlike],
             rLoc("bone", "kość", "Knochen", "hueso", "os", "עצם"),
             ["osteoporosis", "osteology", "osteoarthritis"]),
        root("phag", "phag-", .greek, .lifeBody, "eat", [.godlike],
             rLoc("eat, swallow", "jeść, połykać", "fressen / essen", "comer / tragar", "manger / avaler", "לאכול / לבלוע"),
             ["phagocyte", "esophagus", "bacteriophage"]),
        root("taut", "taut-", .greek, .numberQuantity, "equal", [.godlike],
             rLoc("same, identical", "taki sam", "gleich / identisch", "igual / idéntico", "même / identique", "זהה / אותו דבר"),
             ["tautology", "tautomer", "tautochrone"])
    ]

    // MARK: - 57. Greek & Latin Word Roots Generator

    func generateWordRoots(level: GameLevel, maxTime: Double) -> Question {
        let pool = wordRootsPool(for: level)
        let item = pool.randomElement() ?? Self.wordRootStorage[0]
        return makeWordRootQuestion(from: item, level: level, maxTime: maxTime)
    }

    func makeWordRootQuestion(from item: WordRootItem, level: GameLevel, maxTime: Double) -> Question {
        let roll = Int.random(in: 0..<100)

        switch level {
        case .beginner:
            return makeRootToMeaningQuestion(for: item, level: level, maxTime: maxTime)
        case .easy:
            if roll < 55 {
                return makeRootToMeaningQuestion(for: item, level: level, maxTime: maxTime)
            } else {
                return makeMeaningToRootQuestion(for: item, level: level, maxTime: maxTime)
            }
        case .medium, .hard:
            if roll < 28 {
                return makeRootToMeaningQuestion(for: item, level: level, maxTime: maxTime)
            } else if roll < 52 {
                return makeMeaningToRootQuestion(for: item, level: level, maxTime: maxTime)
            } else if roll < 76 {
                return makeExamplesToMeaningQuestion(for: item, level: level, maxTime: maxTime)
            } else {
                return makeDerivativeMultiSelectQuestion(for: item, level: level, maxTime: maxTime)
            }
        case .ultimate, .godlike:
            if roll < 22 {
                return makeRootToMeaningQuestion(for: item, level: level, maxTime: maxTime)
            } else if roll < 42 {
                return makeMeaningToRootQuestion(for: item, level: level, maxTime: maxTime)
            } else if roll < 64 {
                return makeExamplesToMeaningQuestion(for: item, level: level, maxTime: maxTime)
            } else if roll < 84 || item.origin == .both {
                return makeDerivativeMultiSelectQuestion(for: item, level: level, maxTime: maxTime)
            } else {
                return makeOriginMultiSelectQuestion(for: item, maxTime: maxTime)
            }
        }
    }

    private func makeRootToMeaningQuestion(for item: WordRootItem, level: GameLevel, maxTime: Double) -> Question {
        let correctText = localizedRootMeaning(for: item)
        let sameDomainLevel = Self.wordRootStorage.filter {
            $0.key != item.key && $0.conceptGroup != item.conceptGroup && $0.domain == item.domain && $0.levels.contains(level)
        }.shuffled()
        let sameDomain = Self.wordRootStorage.filter {
            $0.key != item.key && $0.conceptGroup != item.conceptGroup && $0.domain == item.domain
        }.shuffled()
        let fallback = Self.wordRootStorage.filter {
            $0.key != item.key && $0.conceptGroup != item.conceptGroup
        }.shuffled()

        let distractors = (sameDomainLevel + sameDomain + fallback).map { localizedRootMeaning(for: $0) }
        let options = makeStringOptions(correct: correctText, distractors: distractors)
        let correctIdx = options.firstIndex(of: correctText) ?? 0

        return Question(
            itemKey: item.key,
            text: verbLTR(item.rootDisplay),
            subtext: NSLocalizedString("prompt_root_meaning", comment: "What does this root mean?"),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime
        )
    }

    private func makeMeaningToRootQuestion(for item: WordRootItem, level: GameLevel, maxTime: Double) -> Question {
        let correctRoot = item.rootDisplay
        let sameDomainLevel = Self.wordRootStorage.filter {
            $0.key != item.key && $0.conceptGroup != item.conceptGroup && $0.domain == item.domain && $0.levels.contains(level)
        }.shuffled()
        let sameDomain = Self.wordRootStorage.filter {
            $0.key != item.key && $0.conceptGroup != item.conceptGroup && $0.domain == item.domain
        }.shuffled()
        let fallback = Self.wordRootStorage.filter {
            $0.key != item.key && $0.conceptGroup != item.conceptGroup
        }.shuffled()

        let distractors = (sameDomainLevel + sameDomain + fallback).map { $0.rootDisplay }
        let options = makeStringOptions(correct: correctRoot, distractors: distractors)
        let correctIdx = options.firstIndex(of: correctRoot) ?? 0

        return Question(
            itemKey: item.key,
            text: localizedRootMeaning(for: item),
            subtext: NSLocalizedString("prompt_root_find", comment: "Which root has this meaning?"),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime
        )
    }

    private func makeExamplesToMeaningQuestion(for item: WordRootItem, level: GameLevel, maxTime: Double) -> Question {
        let correctText = localizedRootMeaning(for: item)
        let shownExamples = Array(item.examples.prefix(3))
        let candidates = Self.wordRootStorage.filter { cand in
            guard cand.key != item.key, cand.conceptGroup != item.conceptGroup else { return false }
            return !shownExamples.contains(where: { wordMatchesRoot($0, root: cand) })
        }
        let sameDomain = candidates.filter { $0.domain == item.domain }.shuffled()
        let rest = candidates.filter { $0.domain != item.domain }.shuffled()
        let distractors = (sameDomain + rest).map { localizedRootMeaning(for: $0) }
        let options = makeStringOptions(correct: correctText, distractors: distractors)
        let correctIdx = options.firstIndex(of: correctText) ?? 0

        return Question(
            itemKey: item.key,
            text: verbLTR(shownExamples.joined(separator: " • ")),
            subtext: NSLocalizedString("prompt_root_from_examples", comment: "What does the shared root mean?"),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime * 1.15
        )
    }

    private func makeDerivativeMultiSelectQuestion(for item: WordRootItem, level: GameLevel, maxTime: Double) -> Question {
        let maxCorrect = min(3, item.examples.count)
        let weights: [Int]
        switch maxCorrect {
        case 1: weights = [1]
        case 2: weights = [1, 2]
        default: weights = [1, 2, 2, 3]
        }
        let desiredCorrect = weights.randomElement() ?? 1
        let chosenCorrect = Array(item.examples.shuffled().prefix(desiredCorrect))

        let neededDistractors = 4 - chosenCorrect.count
        let distractorCandidates = Self.wordRootStorage
            .filter { $0.key != item.key && $0.conceptGroup != item.conceptGroup }
            .shuffled()
            .flatMap(\.examples)
            .filter { !wordMatchesRoot($0, root: item) }

        var chosenDistractors: [String] = []
        var usedLower = Set(chosenCorrect.map { $0.lowercased() })
        for word in distractorCandidates {
            if chosenDistractors.count >= neededDistractors { break }
            let lower = word.lowercased()
            if usedLower.insert(lower).inserted {
                chosenDistractors.append(word)
            }
        }

        var combined: [(String, Bool)] = chosenCorrect.map { ($0, true) } + chosenDistractors.map { ($0, false) }
        combined.shuffle()

        let options = combined.map(\.0)
        var correctIndices = Set<Int>()
        for (idx, entry) in combined.enumerated() where entry.1 {
            correctIndices.insert(idx)
        }

        let prompt = "\(verbLTR(item.rootDisplay)) (\(localizedRootMeaning(for: item)))"
        return Question(
            itemKey: item.key,
            text: prompt,
            subtext: NSLocalizedString("prompt_root_select_derivatives", comment: "Select all words built from this root"),
            options: options,
            correctIndex: correctIndices.sorted().first ?? 0,
            maxTime: maxTime * 1.25,
            interactionMode: .multiSelect(correctIndices: correctIndices)
        )
    }

    private func makeOriginMultiSelectQuestion(for item: WordRootItem, maxTime: Double) -> Question {
        let targetOrigin = item.origin == .both ? .greek : item.origin
        let oppositeOrigin: RootOrigin = targetOrigin == .greek ? .latin : .greek

        let matchingPool = Self.wordRootStorage
            .filter { $0.key != item.key && $0.origin == targetOrigin }
            .shuffled()
        let distractorPool = Self.wordRootStorage
            .filter { $0.origin == oppositeOrigin }
            .shuffled()

        let desiredCorrect = [1, 2, 2, 3, 3, 4].randomElement() ?? 2
        var chosenCorrect: [WordRootItem] = [item]
        var used = Set<String>([item.rootDisplay.lowercased()])

        for cand in matchingPool {
            if chosenCorrect.count >= desiredCorrect { break }
            let lower = cand.rootDisplay.lowercased()
            if used.insert(lower).inserted {
                chosenCorrect.append(cand)
            }
        }

        let neededDistractors = 4 - chosenCorrect.count
        var chosenDistractors: [WordRootItem] = []
        for cand in distractorPool {
            if chosenDistractors.count >= neededDistractors { break }
            let lower = cand.rootDisplay.lowercased()
            if used.insert(lower).inserted {
                chosenDistractors.append(cand)
            }
        }

        var combined: [(WordRootItem, Bool)] = chosenCorrect.map { ($0, true) } + chosenDistractors.map { ($0, false) }
        combined.shuffle()

        let options = combined.map { $0.0.rootDisplay }
        var correctIndices = Set<Int>()
        for (idx, entry) in combined.enumerated() where entry.1 {
            correctIndices.insert(idx)
        }

        return Question(
            itemKey: item.key,
            text: localizedRootOriginChallenge(for: targetOrigin),
            subtext: NSLocalizedString("prompt_root_select_origin", comment: "Select all roots of this origin"),
            options: options,
            correctIndex: correctIndices.sorted().first ?? 0,
            maxTime: maxTime * 1.25,
            interactionMode: .multiSelect(correctIndices: correctIndices)
        )
    }
}
