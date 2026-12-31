import Foundation

// MARK: - Languages & History: Inventions & Scientific Discoveries (59)

enum InventionEra: String, CaseIterable {
    case ancient
    case medieval
    case renaissance
    case industrial
    case modern
    case digital

    var names: [String: String] {
        switch self {
        case .ancient: return ["en": "Ancient World (<500 CE)", "pl": "Starożytność (<500 n.e.)", "de": "Antike (<500 n. Chr.)", "es": "Antigüedad (<500 d. C.)", "fr": "Antiquité (<500 ap. J.-C.)", "he": "העת העתיקה (<500 לספ׳)"]
        case .medieval: return ["en": "Medieval Era (500–1400)", "pl": "Średniowiecze (500–1400)", "de": "Mittelalter (500–1400)", "es": "Edad Media (500–1400)", "fr": "Moyen Âge (500–1400)", "he": "ימי הביניים (500–1400)"]
        case .renaissance: return ["en": "Renaissance & Sci. Rev. (1400–1750)", "pl": "Renesans i rewolucja nauk. (1400–1750)", "de": "Renaissance (1400–1750)", "es": "Renacimiento (1400–1750)", "fr": "Renaissance (1400–1750)", "he": "רנסאנס (1400–1750)"]
        case .industrial: return ["en": "Industrial Age (1750–1900)", "pl": "Epoka przemysłowa (1750–1900)", "de": "Industriezeitalter (1750–1900)", "es": "Era Industrial (1750–1900)", "fr": "Ère industrielle (1750–1900)", "he": "העידן התעשייתי (1750–1900)"]
        case .modern: return ["en": "Modern Era (1900–1970)", "pl": "Epoka nowoczesna (1900–1970)", "de": "Moderne (1900–1970)", "es": "Era Moderna (1900–1970)", "fr": "Ère moderne (1900–1970)", "he": "העת המודרנית (1900–1970)"]
        case .digital: return ["en": "Digital Age (1970–Present)", "pl": "Era cyfrowa (1970–dziś)", "de": "Digitalzeitalter (1970–heute)", "es": "Era Digital (1970–hoy)", "fr": "Ère numérique (1970–auj.)", "he": "העידן הדיגיטלי (1970–היום)"]
        }
    }
}

enum InventionField: String, CaseIterable {
    case medicineBiology
    case physicsAstronomy
    case chemistryMaterials
    case computingComms
    case transportEnergy
    case engineeringEveryday

    var names: [String: String] {
        switch self {
        case .medicineBiology: return ["en": "Medicine & Biology", "pl": "Medycyna i biologia", "de": "Medizin & Biologie", "es": "Medicina y biología", "fr": "Médecine & biologie", "he": "רפואה וביולוגיה"]
        case .physicsAstronomy: return ["en": "Physics & Astronomy", "pl": "Fizyka i astronomia", "de": "Physik & Astronomie", "es": "Física y astronomía", "fr": "Physique & astronomie", "he": "פיזיקה ואסטרונומיה"]
        case .chemistryMaterials: return ["en": "Chemistry & Materials", "pl": "Chemia i materiały", "de": "Chemie & Werkstoffe", "es": "Química y materiales", "fr": "Chimie & matériaux", "he": "כימיה וחומרים"]
        case .computingComms: return ["en": "Computing & Communication", "pl": "Informatyka i łączność", "de": "Computer & Kommunikation", "es": "Informática y comunicación", "fr": "Informatique & télécoms", "he": "מחשוב ותקשורת"]
        case .transportEnergy: return ["en": "Transport & Energy", "pl": "Transport i energia", "de": "Verkehr & Energie", "es": "Transporte y energía", "fr": "Transport & énergie", "he": "תחבורה ואנרגיה"]
        case .engineeringEveryday: return ["en": "Engineering & Everyday Life", "pl": "Inżynieria i codzienność", "de": "Technik & Alltag", "es": "Ingeniería y vida diaria", "fr": "Ingénierie & quotidien", "he": "הנדסה וחיי יום-יום"]
        }
    }
}

enum InventionChallenge: Equatable {
    case byEra(InventionEra)
    case byField(InventionField)

    var titles: [String: String] {
        switch self {
        case .byEra(let era): return era.names
        case .byField(let field): return field.names
        }
    }

    func matches(_ item: InventionItem) -> Bool {
        switch self {
        case .byEra(let era): return item.era == era
        case .byField(let field): return item.field == field
        }
    }
}

struct InventionItem {
    let key: String
    let names: [String: String]
    let inventors: [String: String]
    let hasNamedInventor: Bool
    let yearLabel: String
    let era: InventionEra
    let field: InventionField
    let summary: [String: String]
    let levels: Set<GameLevel>
}

extension QuestionGenerator {

    var allInventionItems: [InventionItem] {
        Self.inventionStorage
    }

    func inventionByKey(_ key: String) -> InventionItem? {
        Self.inventionStorage.first { $0.key == key }
    }

    func inventionsPool(for level: GameLevel) -> [InventionItem] {
        Self.inventionStorage.filter { $0.levels.contains(level) }
    }

    func localizedInventionName(for item: InventionItem) -> String {
        let lang = currentPreferredLanguageCode()
        return item.names[lang] ?? item.names["en"] ?? item.key
    }

    func localizedInventionInventor(for item: InventionItem) -> String {
        let lang = currentPreferredLanguageCode()
        return item.inventors[lang] ?? item.inventors["en"] ?? ""
    }

    func localizedInventionEra(for era: InventionEra) -> String {
        let lang = currentPreferredLanguageCode()
        return era.names[lang] ?? era.names["en"] ?? era.rawValue.capitalized
    }

    func localizedInventionField(for field: InventionField) -> String {
        let lang = currentPreferredLanguageCode()
        return field.names[lang] ?? field.names["en"] ?? field.rawValue.capitalized
    }

    func localizedInventionSummary(for item: InventionItem) -> String {
        let lang = currentPreferredLanguageCode()
        return item.summary[lang] ?? item.summary["en"] ?? ""
    }

    func localizedInventionChallenge(for challenge: InventionChallenge) -> String {
        let lang = currentPreferredLanguageCode()
        return challenge.titles[lang] ?? challenge.titles["en"] ?? ""
    }

    func localizedInventionDetails(for item: InventionItem) -> [String] {
        let invFmt = NSLocalizedString("inv_detail_inventor", comment: "Inventor / Origin: %@")
        let eraFmt = NSLocalizedString("inv_detail_era", comment: "Era: %@")
        let noteFmt = NSLocalizedString("inv_detail_note", comment: "Impact: %@")
        let eraText = "\(localizedInventionEra(for: item.era)) • \(item.yearLabel)"
        return [
            String(format: invFmt, localizedInventionInventor(for: item)),
            String(format: eraFmt, eraText),
            String(format: noteFmt, localizedInventionSummary(for: item))
        ]
    }

    func inventionChallenge(matchingLocalizedTitle title: String) -> InventionChallenge? {
        let all: [InventionChallenge] =
            InventionEra.allCases.map { .byEra($0) } +
            InventionField.allCases.map { .byField($0) }
        let lower = title.lowercased()
        return all.first { localizedInventionChallenge(for: $0).lowercased() == lower }
    }

    private static func iLoc(_ en: String, _ pl: String, _ de: String, _ es: String, _ fr: String, _ he: String) -> [String: String] {
        ["en": en, "pl": pl, "de": de, "es": es, "fr": fr, "he": he]
    }

    private static func iAll(_ value: String) -> [String: String] {
        ["en": value, "pl": value, "de": value, "es": value, "fr": value, "he": value]
    }

    private static func inv(
        _ slug: String,
        _ levels: Set<GameLevel>,
        _ era: InventionEra,
        _ field: InventionField,
        _ year: String,
        named: Bool = true,
        names: [String: String],
        by: [String: String],
        note: [String: String]
    ) -> InventionItem {
        InventionItem(
            key: "inv_\(slug)",
            names: names,
            inventors: by,
            hasNamedInventor: named,
            yearLabel: year,
            era: era,
            field: field,
            summary: note,
            levels: levels
        )
    }

    static let inventionStorage: [InventionItem] = [
        // MARK: - Beginner (20 new; b17..b20 overlap +Easy)
        inv("wheel", [.beginner], .ancient, .engineeringEveryday, "c. 3500 BCE", named: false,
            names: iLoc("Wheel", "Koło", "Rad", "Rueda", "Roue", "גלגל"),
            by: iLoc("Ancient Mesopotamia", "Starożytna Mezopotamia", "Altes Mesopotamien", "Antigua Mesopotamia", "Mésopotamie antique", "מסופוטמיה העתיקה"),
            note: iLoc("Transformed pottery, carts, and mechanical engineering.", "Zrewolucjonizowało garncarstwo i transport.", "Revolutionierte Töpferei und Verkehr.", "Transformó el transporte y la alfarería.", "Révolutionna le transport et la poterie.", "שינה את התחבורה והקדרות.")),
        inv("paper", [.beginner], .ancient, .computingComms, "c. 105 CE", named: false,
            names: iLoc("Paper", "Papier", "Papier", "Papel", "Papier", "נייר"),
            by: iLoc("Cai Lun / Han China", "Cai Lun / Chiny", "Cai Lun / Han-China", "Cai Lun / China Han", "Cai Lun / Chine Han", "צאי לון / סין"),
            note: iLoc("Lightweight writing surface spreading literacy globally.", "Lekki materiał piśmienny, który upowszechnił wiedzę.", "Verbreitete Wissen auf aller Welt.", "Difundió el conocimiento por todo el mundo.", "Diffusa le savoir dans le monde entier.", "הפך את הכתיבה והידע לנגישים בעולם.")),
        inv("compass", [.beginner], .ancient, .transportEnergy, "c. 200 BCE", named: false,
            names: iLoc("Magnetic Compass", "Kompas magnetyczny", "Magnetkompass", "Brújula magnética", "Boussole magnétique", "מצפן מגנטי"),
            by: iLoc("Ancient China", "Starożytne Chiny", "Altes China", "Antigua China", "Chine antique", "סין העתיקה"),
            note: iLoc("Enabled reliable open-ocean navigation far from coastlines.", "Umożliwił pewną żeglugę po otwartych oceanach.", "Ermöglichte sichere Hochseeschifffahrt.", "Permitió navegar en mar abierto.", "Permit la navigation en haute mer.", "אפשר ניווט בטוח בלב ים.")),
        inv("printing_press", [.beginner], .renaissance, .computingComms, "c. 1440",
            names: iLoc("Printing Press", "Prasa drukarska", "Buchdruckpresse", "Imprenta", "Imprimerie", "מכבש הדפוס"),
            by: iAll("Johannes Gutenberg"),
            note: iLoc("Metal movable type made books affordable across Europe.", "Ruchoma czcionka upowszechniła książki w Europie.", "Bewegliche Lettern machten Bücher erschwinglich.", "Los tipos móviles abarataron los libros.", "Les caractères mobiles démocratisèrent les livres.", "האותיות הניידות הפכו ספרים לזמינים וזולים.")),
        inv("telescope", [.beginner], .renaissance, .physicsAstronomy, "1609",
            names: iLoc("Astronomical Telescope", "Teleskop astronomiczny", "Astronomisches Fernrohr", "Telescopio astronómico", "Lunette astronomique", "טלסקופ אסטרונומי"),
            by: iAll("Galileo Galilei"),
            note: iLoc("Revealed Jupiter's moons and craters on Earth's Moon.", "Odkrył księżyce Jowisza i kratery na Księżycu.", "Entdeckte Jupitermonde und Mondkrater.", "Reveló lunas de Júpiter y cráteres lunares.", "Révéla les lunes de Jupiter et les cratères lunaires.", "חשף את ירחי צדק ומכתשי הירח.")),
        inv("gravity", [.beginner], .renaissance, .physicsAstronomy, "1687",
            names: iLoc("Universal Gravitation", "Prawo powszechnego ciążenia", "Gravitationsgesetz", "Gravitación universal", "Gravitation universelle", "חוק הכבידה העולמי"),
            by: iAll("Isaac Newton"),
            note: iLoc("Unified falling apples and orbiting planets under one law.", "Połączyło spadek ciał i ruch planet jednym prawem.", "Vereinte Fallgesetze und Planetenbahnen.", "Unió la caída libre y las órbitas planetarias.", "Unifia chute des corps et orbites planétaires.", "איחד נפילת גופים ומסלולי כוכבי לכת בחוק אחד.")),
        inv("steam_engine", [.beginner], .industrial, .transportEnergy, "1769",
            names: iLoc("Improved Steam Engine", "Maszyna parowa", "Dampfmaschine", "Máquina de vapor", "Machine à vapeur", "מנוע הקיטור"),
            by: iAll("James Watt"),
            note: iLoc("Separate condenser powered factories, trains, and steamships.", "Napędziła fabryki, pociągi i parowce.", "Trieb Fabriken, Züge und Schiffe an.", "Impulsó fábricas, trenes y barcos.", "Propulsa usines, trains et navires.", "הניע מפעלים, רכבות ואוניות קיטור.")),
        inv("light_bulb", [.beginner], .industrial, .engineeringEveryday, "1879",
            names: iLoc("Practical Light Bulb", "Żarówka elektryczna", "Glühlampe", "Bombilla práctica", "Ampoule électrique", "נורת ליבון מעשית"),
            by: iAll("Thomas Edison"),
            note: iLoc("Long-lasting filament extended productive hours past sunset.", "Trwałe włókno rozświetliło noce w miastach i domach.", "Brachte zuverlässiges Licht in Haushalte.", "Iluminó hogares y ciudades de noche.", "Illumina foyers et villes après le coucher du soleil.", "האירה בתים וערים לאחר השקיעה.")),
        inv("telephone", [.beginner], .industrial, .computingComms, "1876",
            names: iLoc("Telephone", "Telefon", "Telefon", "Teléfono", "Téléphone", "טלפון"),
            by: iAll("Alexander Graham Bell"),
            note: iLoc("Carried live human voice across long copper wires.", "Przekazał ludzki głos na odległość przewodami.", "Übertrug Sprache live über Leitungen.", "Transmitió voz en vivo por cable.", "Transmit la voix humaine en direct.", "העביר קול אנושי חי לאורך מרחקים.")),
        inv("automobile", [.beginner], .industrial, .transportEnergy, "1886",
            names: iLoc("Gasoline Automobile", "Samochód spalinowy", "Benzinautomobil", "Automóvil de gasolina", "Automobile à essence", "מכונית בנזין"),
            by: iAll("Karl Benz"),
            note: iLoc("Patent-Motorwagen launched personal road transport.", "Zapoczątkował erę nowoczesnej motoryzacji.", "Startete das Zeitalter des Autos.", "Inició el transporte personal por carretera.", "Lança le transport routier individuel.", "השיק את עידן הרכב הפרטי.")),
        inv("airplane", [.beginner], .modern, .transportEnergy, "1903",
            names: iLoc("Powered Airplane", "Samolot silnikowy", "Motorflugzeug", "Avión motorizado", "Avion motorisé", "מטוס ממונע"),
            by: iLoc("Wright Brothers", "Bracia Wright", "Gebrüder Wright", "Hermanos Wright", "Frères Wright", "האחים רייט"),
            note: iLoc("First sustained controlled powered flight at Kitty Hawk.", "Pierwszy kontrolowany lot silnikowy w Kitty Hawk.", "Erster gesteuerter Motorflug in Kitty Hawk.", "Primer vuelo controlado con motor.", "Premier vol motorisé contrôlé.", "הטיסה הממונעת המבוקרת הראשונה.")),
        inv("radio", [.beginner], .modern, .computingComms, "1901",
            names: iLoc("Long-Distance Radio", "Radio dalekiego zasięgu", "Langstreckenfunk", "Radio de larga distancia", "Radio longue distance", "רדיו לטווח ארוך"),
            by: iAll("Guglielmo Marconi"),
            note: iLoc("Sent wireless signals across the Atlantic Ocean.", "Wysłał bezprzewodowy sygnał przez Atlantyk.", "Funkte drahtlos über den Atlantik.", "Envió señales inalámbricas por el Atlántico.", "Transmit des ondes à travers l'Atlantique.", "שידר אותות אלחוטיים מעבר לאוקיינוס האטלנטי.")),
        inv("penicillin", [.beginner], .modern, .medicineBiology, "1928",
            names: iLoc("Penicillin", "Penicylina", "Penicillin", "Penicilina", "Pénicilline", "פניצילין"),
            by: iAll("Alexander Fleming"),
            note: iLoc("First true antibiotic saved millions from bacterial infections.", "Pierwszy antybiotyk uratował miliony istnień.", "Erstes echtes Antibiotikum gegen Infektionen.", "Primer antibiótico que salvó millones de vidas.", "Premier antibiotique contre les infections.", "האנטיביוטיקה הראשונה שהצילה מיליונים.")),
        inv("television", [.beginner], .modern, .computingComms, "1927",
            names: iLoc("Electronic Television", "Telewizja elektroniczna", "Elektronisches Fernsehen", "Televisión electrónica", "Télévision électronique", "טלוויזיה אלקטרונית"),
            by: iAll("Philo Farnsworth"),
            note: iLoc("Transmitted moving pictures directly into living rooms.", "Przekazała ruchomy obraz wprost do domów.", "Brachte bewegte Bilder ins Wohnzimmer.", "Llevó imágenes en movimiento a los hogares.", "Diffusa l'image animée dans les foyers.", "שידרה תמונות נעות אל תוך הבתים.")),
        inv("turing_machine", [.beginner], .modern, .computingComms, "1936",
            names: iLoc("Turing Machine", "Maszyna Turinga", "Turingmaschine", "Máquina de Turing", "Machine de Turing", "מכונת טיורינג"),
            by: iAll("Alan Turing"),
            note: iLoc("Mathematical blueprint underlying all modern computers.", "Matematyczny fundament wszystkich współczesnych komputerów.", "Mathematische Grundlage moderner Computer.", "Base matemática de la computación moderna.", "Fondement théorique des ordinateurs modernes.", "היסוד המתמטי לכל המחשבים המודרניים.")),
        inv("www", [.beginner], .digital, .computingComms, "1989",
            names: iLoc("World Wide Web", "Sieć WWW", "World Wide Web", "World Wide Web", "World Wide Web", "רשת ה-WWW"),
            by: iAll("Tim Berners-Lee"),
            note: iLoc("Linked hypertext pages into today's global web.", "Połączyła strony hipertekstowe w globalną sieć.", "Vernetzte Seiten zum globalen Web.", "Enlazó páginas en la web global.", "Relia des pages en un web mondial.", "קישרה דפים לרשת האינטרנט העולמית.")),
        // Overlap b17..b20 into Easy
        inv("smartphone", [.beginner, .easy], .digital, .computingComms, "2007",
            names: iLoc("Modern Smartphone", "Nowoczesny smartfon", "Modernes Smartphone", "Smartphone moderno", "Smartphone moderne", "סמארטפון מודרני"),
            by: iAll("Steve Jobs / Apple"),
            note: iLoc("Merged phone, camera, GPS, and web in one touchscreen.", "Połączył telefon, aparat, GPS i internet.", "Vereinte Telefon, Kamera und Web per Touch.", "Unió teléfono, cámara y web en pantalla táctil.", "Fusionna téléphone, photo et web tactile.", "שילב טלפון, מצלמה ואינטרנט במסך מגע.")),
        inv("xrays", [.beginner, .easy], .industrial, .physicsAstronomy, "1895",
            names: iLoc("X-Rays", "Promienie rentgenowskie", "Röntgenstrahlen", "Rayos X", "Rayons X", "קרני רנטגן"),
            by: iAll("Wilhelm Röntgen"),
            note: iLoc("Let doctors see bones inside living patients painlessly.", "Pozwoliły zajrzeć do wnętrza ciała bez operacji.", "Ermöglichten Durchleuchtung ohne Operation.", "Permitió ver huesos sin cirugía.", "Permit de voir les os sans chirurgie.", "אפשרו צילום עצמות ללא ניתוח.")),
        inv("vaccine", [.beginner, .easy], .industrial, .medicineBiology, "1796",
            names: iLoc("Smallpox Vaccination", "Szczepionka przeciw ospie", "Pockenimpfung", "Vacuna contra la viruela", "Vaccin antivariolique", "חיסון נגד אבעבועות שחורות"),
            by: iAll("Edward Jenner"),
            note: iLoc("Eventually led to complete global eradication of smallpox.", "Doprowadziła do całkowitego wyeliminowania ospy.", "Führte zur Ausrottung der Pocken.", "Logró erradicar la viruela.", "Conduisit à l'éradication de la variole.", "הוביל להכחדת מחלת האבעבועות השחורות.")),
        inv("radium", [.beginner, .easy], .industrial, .chemistryMaterials, "1898",
            names: iLoc("Polonium & Radium", "Polon i rad", "Polonium & Radium", "Polonio y radio", "Polonium & radium", "פולוניום ורדיום"),
            by: iLoc("Marie & Pierre Curie", "Maria i Piotr Curie", "Marie & Pierre Curie", "Marie y Pierre Curie", "Marie & Pierre Curie", "מארי ופייר קירי"),
            note: iLoc("Pioneered radioactivity research and cancer radiotherapy.", "Zapoczątkowały badania promieniotwórczości i radioterapię.", "Grundlage der Radioaktivitätsforschung.", "Inició la radioterapia moderna.", "Lança la recherche sur la radioactivité.", "הניחו את היסוד לחקר הקרינה והרדיותרפיה.")),

        // MARK: - Easy (16 new; e13..e16 overlap +Medium)
        inv("gunpowder", [.easy], .medieval, .chemistryMaterials, "c. 850", named: false,
            names: iLoc("Gunpowder", "Proch strzelniczy", "Schwarzpulver", "Pólvora", "Poudre noire", "אבק שריפה"),
            by: iLoc("Tang Dynasty China", "Chiny (dynastia Tang)", "Tang-Dynastie China", "China dinastía Tang", "Chine des Tang", "סין (שושלת טאנג)"),
            note: iLoc("Discovered by alchemists searching for an immortality elixir.", "Odkryty przy poszukiwaniu eliksiru nieśmiertelności.", "Von Alchemisten auf der Suche nach Unsterblichkeit gefunden.", "Hallada buscando el elixir de inmortalidad.", "Découverte en cherchant l'élixir d'immortalité.", "התגלה בידי אלכימאים שחיפשו חיי נצח.")),
        inv("eyeglasses", [.easy], .medieval, .engineeringEveryday, "c. 1286", named: false,
            names: iLoc("Eyeglasses", "Okulary", "Brille", "Gafas", "Lunettes", "משקפיים"),
            by: iLoc("Northern Italy", "Północne Włochy", "Norditalien", "Norte de Italia", "Italie du Nord", "צפון איטליה"),
            note: iLoc("Convex glass lenses restored sharp vision for scholars.", "Soczewki poprawiły wzrok i ułatwiły czytanie.", "Linsen verhalfen Gelehrten zu klarer Sicht.", "Lentes que devolvieron vista nítida.", "Lentilles corrigeant la vue.", "עדשות ששיפרו ראייה וקריאה.")),
        inv("mech_clock", [.easy], .medieval, .engineeringEveryday, "c. 1280", named: false,
            names: iLoc("Mechanical Clock", "Zegar mechaniczny", "Mechanische Uhr", "Reloj mecánico", "Horloge mécanique", "שעון מכני"),
            by: iLoc("Medieval Europe", "Średniowieczna Europa", "Mittelalterliches Europa", "Europa medieval", "Europe médiévale", "אירופה של ימי הביניים"),
            note: iLoc("Verge escapement regulated steady timekeeping across towns.", "Wychwyt uregulował odmierzanie czasu w miastach.", "Hemmung sorgte für gleichmäßige Zeitmessung.", "Reguló la hora en ciudades europeas.", "Régula la mesure du temps dans les villes.", "אפשר מדידת זמן קבועה בערים.")),
        inv("thermometer", [.easy], .renaissance, .physicsAstronomy, "1714",
            names: iLoc("Mercury Thermometer", "Termometr rtęciowy", "Quecksilberthermometer", "Termómetro de mercurio", "Thermomètre au mercure", "מדחום כספית"),
            by: iAll("Daniel Fahrenheit"),
            note: iLoc("First precise standardized temperature scale and instrument.", "Pierwszy dokładny standaryzowany termometr.", "Erste genaue Temperaturskala.", "Primer termómetro preciso estandarizado.", "Premier thermomètre précis normalisé.", "מדחום מדויק ותקני ראשון.")),
        inv("lightning_rod", [.easy], .industrial, .physicsAstronomy, "1752",
            names: iLoc("Lightning Rod", "Piorunochron", "Blitzableiter", "Pararrayos", "Paratonnerre", "כליא ברק"),
            by: iAll("Benjamin Franklin"),
            note: iLoc("Safely grounded lightning bolts to prevent wooden fires.", "Bezpiecznie odprowadzał wyładowania do ziemi.", "Leitete Blitze sicher in den Boden.", "Protegió edificios derivando rayos a tierra.", "Protégea les bâtiments de la foudre.", "הגן על מבנים מפני שריפות ברק.")),
        inv("battery", [.easy], .industrial, .chemistryMaterials, "1800",
            names: iLoc("Voltaic Pile (Battery)", "Ogniwo Volty (bateria)", "Voltasche Säule", "Pila voltaica", "Pile voltaïque", "סוללת וולטה"),
            by: iAll("Alessandro Volta"),
            note: iLoc("First continuous source of steady electric current.", "Pierwsze źródło stałego prądu elektrycznego.", "Erste Quelle für kontinuierlichen Strom.", "Primera fuente de corriente continua.", "Première source de courant continu.", "מקור הזרם החשמלי הרציף הראשון.")),
        inv("photography", [.easy], .industrial, .engineeringEveryday, "1826",
            names: iLoc("Photography", "Fotografia", "Fotografie", "Fotografía", "Photographie", "צילום"),
            by: iAll("Nicéphore Niépce"),
            note: iLoc("Captured the earliest surviving permanent camera image.", "Utrwalił najstarsze zachowane zdjęcie.", "Schuf das älteste erhaltene Foto.", "Capturó la primera fotografía permanente.", "Prise de la plus ancienne photo conservée.", "תיעד את התצלום הקבוע הקדום ביותר.")),
        inv("telegraph", [.easy], .industrial, .computingComms, "1837",
            names: iLoc("Telegraph & Morse Code", "Telegraf i kod Morse'a", "Telegraf & Morsecode", "Telégrafo y código Morse", "Télégraphe & code Morse", "טלגרף וקוד מורס"),
            by: iAll("Samuel Morse"),
            note: iLoc("Sent instant text messages across continents by wire.", "Umożliwił błyskawiczne wiadomości na wielką odległość.", "Ermöglichte sekundenschnelle Fernnachrichten.", "Transmitió mensajes instantáneos por cable.", "Permit les messages instantanés à distance.", "אפשר שליחת הודעות מיידיות למרחקים.")),
        inv("dynamite", [.easy], .industrial, .chemistryMaterials, "1867",
            names: iLoc("Dynamite", "Dynamit", "Dynamit", "Dinamita", "Dynamite", "דינמיט"),
            by: iAll("Alfred Nobel"),
            note: iLoc("Stabilized nitroglycerin for mining; funded the Nobel Prizes.", "Stabilizował nitroglicerynę; dochody ufundowały Nagrody Nobla.", "Finanzierte später die Nobelpreise.", "Estabilizó nitroglicerina y financió los Nobel.", "Finança la fondation des prix Nobel.", "הכנסותיו מימנו את פרסי נובל.")),
        inv("periodic_table", [.easy], .industrial, .chemistryMaterials, "1869",
            names: iLoc("Periodic Table", "Układ okresowy pierwiastków", "Periodensystem", "Tabla periódica", "Tableau périodique", "הטבלה המחזורית"),
            by: iAll("Dmitri Mendeleev"),
            note: iLoc("Predicted undiscovered chemical elements by leaving smart gaps.", "Przewidział nieodkryte pierwiastki, zostawiając luki.", "Sagte unentdeckte Elemente präzise voraus.", "Predijo elementos aún no descubiertos.", "Prédit des éléments encore inconnus.", "חזה יסודות כימיים שטרם התגלו.")),
        inv("evolution", [.easy], .industrial, .medicineBiology, "1859",
            names: iLoc("Natural Selection", "Ewolucja przez dobór naturalny", "Natürliche Selektion", "Selección natural", "Sélection naturelle", "ברירה טבעית"),
            by: iAll("Charles Darwin"),
            note: iLoc("Explained biodiversity through heritable adaptation over time.", "Wyjaśniła różnorodność życia na Ziemi.", "Erklärte die Artenvielfalt der Erde.", "Explicó la diversidad de las especies.", "Expliqua la diversité du vivant.", "הסבירה את מגוון המינים בכדור הארץ.")),
        inv("pasteurization", [.easy], .industrial, .medicineBiology, "1864",
            names: iLoc("Pasteurization", "Pasteryzacja", "Pasteurisierung", "Pasteurización", "Pasteurisation", "פסטור"),
            by: iAll("Louis Pasteur"),
            note: iLoc("Gentle heating kills harmful microbes in milk and wine.", "Podgrzewanie niszczy szkodliwe drobnoustroje.", "Erhitzen tötet schädliche Keime ab.", "El calor suave elimina microbios dañinos.", "Le chauffage tue les microbes nocifs.", "חימום עדין המשמיד חיידקים מזיקים.")),
        // Overlap e13..e16 into Medium
        inv("diesel", [.easy, .medium], .industrial, .transportEnergy, "1892",
            names: iLoc("Diesel Engine", "Silnik wysokoprężny", "Dieselmotor", "Motor diésel", "Moteur diesel", "מנוע דיזל"),
            by: iAll("Rudolf Diesel"),
            note: iLoc("Compression ignition powers ships, trucks, and trains.", "Zapłon samoczynny napędza statki i ciężarówki.", "Selbstzündung treibt Schiffe und Lkw an.", "Encendido por compresión para transporte pesado.", "Allumage par compression très efficace.", "הצתה בדחיסה המניעה אוניות ומשאיות.")),
        inv("ac_motor", [.easy, .medium], .industrial, .transportEnergy, "1888",
            names: iLoc("AC Induction Motor", "Silnik indukcyjny AC", "Wechselstrommotor", "Motor de inducción CA", "Moteur asynchrone CA", "מנוע השראה לזרם חילופין"),
            by: iAll("Nikola Tesla"),
            note: iLoc("Anchor of modern alternating-current power grids.", "Podstawa nowoczesnych sieci prądu przemiennego.", "Grundstein moderner Stromnetze.", "Pilar de la red eléctrica alterna.", "Pilier des réseaux électriques alternatifs.", "יסוד רשתות החשמל המודרניות.")),
        inv("elevator_brake", [.easy, .medium], .industrial, .engineeringEveryday, "1853",
            names: iLoc("Elevator Safety Brake", "Hamulec bezpieczeństwa windy", "Aufzugs-Fangvorrichtung", "Freno de seguridad de ascensor", "Frein de sécurité d'ascenseur", "בלם בטיחות למעלית"),
            by: iAll("Elisha Otis"),
            note: iLoc("Prevented free-fall crashes, making skyscrapers practical.", "Umożliwił budowę bezpiecznych wieżowców.", "Machte Wolkenkratzer erst sicher.", "Hizo viables y seguros los rascacielos.", "Rendit possibles les gratte-ciel.", "אפשר הקמת גורדי שחקים בטוחים.")),
        inv("braille", [.easy, .medium], .industrial, .computingComms, "1824",
            names: iLoc("Braille System", "Alfabet Braille'a", "Brailleschrift", "Sistema Braille", "Système Braille", "כתב ברייל"),
            by: iAll("Louis Braille"),
            note: iLoc("Six-dot tactile cells let blind readers read fluently.", "Sześciopunktowy kod dotykowy dla osób niewidomych.", "Sechs-Punkt-Tastschrift für Blinde.", "Código táctil de seis puntos.", "Code tactile à six points.", "כתב מגע של שש נקודות לעיוורים.")),

        // MARK: - Medium (16 new; m13..m16 overlap +Hard)
        inv("heliocentrism", [.medium], .renaissance, .physicsAstronomy, "1543",
            names: iLoc("Heliocentrism", "Teoria heliocentryczna", "Heliozentrisches Weltbild", "Heliocentrismo", "Héliocentrisme", "המודל ההליוצנטרי"),
            by: iAll("Nicolaus Copernicus"),
            note: iLoc("Placed the Sun, not Earth, near the center of the planetary system.", "Umieściła Słońce w centrum układu planetarnego.", "Stellte die Sonne ins Zentrum.", "Colocó al Sol en el centro del sistema.", "Plaça le Soleil au centre du système.", "הציב את השמש במרכז מערכת השמש.")),
        inv("microscope", [.medium], .renaissance, .medicineBiology, "1676",
            names: iLoc("Microbiology & Single-Lens Scope", "Mikrobiologia (mikroskop)", "Mikrobiologie (Mikroskop)", "Microbiología (microscopio)", "Microbiologie (microscope)", "מיקרוביולוגיה (מיקרוסקופ)"),
            by: iAll("Antonie van Leeuwenhoek"),
            note: iLoc("First human to observe bacteria and red blood cells.", "Pierwszy zaobserwował bakterie i krwinki.", "Erster Beobachter von Bakterien.", "Primero en observar bacterias y glóbulos.", "Premier à observer les bactéries.", "הראשון שצפה בחיידקים ובתאי דם.")),
        inv("blood_circ", [.medium], .renaissance, .medicineBiology, "1628",
            names: iLoc("Blood Circulation", "Krążenie krwi", "Blutkreislauf", "Circulación sanguínea", "Circulation sanguine", "מחזור הדם"),
            by: iAll("William Harvey"),
            note: iLoc("Proved the heart pumps blood in a closed continuous loop.", "Udowodnił, że serce pompuje krew w obiegu zamkniętym.", "Bewies den geschlossenen Blutkreislauf.", "Demostró el bombeo continuo del corazón.", "Prouva le circuit sanguin fermé.", "הוכיח שהלב מזרים דם במעגל סגור.")),
        inv("kepler_laws", [.medium], .renaissance, .physicsAstronomy, "1609",
            names: iLoc("Planetary Motion Laws", "Prawa ruchu planet", "Keplersche Gesetze", "Leyes del movimiento planetario", "Lois de Kepler", "חוקי תנועת כוכבי הלכת"),
            by: iAll("Johannes Kepler"),
            note: iLoc("Showed planets orbit the Sun in ellipses, not perfect circles.", "Wykazały, że orbity planet są eliptyczne.", "Zeigte elliptische Planetenbahnen.", "Probó que las órbitas son elípticas.", "Montra des orbites elliptiques.", "הוכיח שהמסלולים הם אליפטיים.")),
        inv("pascaline", [.medium], .renaissance, .computingComms, "1642",
            names: iLoc("Pascaline Calculator", "Maszyna licząca Pascala", "Pascaline-Rechenmaschine", "Calculadora Pascalina", "Pascaline", "מחשבון הפסקלין"),
            by: iAll("Blaise Pascal"),
            note: iLoc("Early geared mechanical adder built by a 19-year-old.", "Wczesny mechaniczny kalkulator zębatkowy.", "Frühe mechanische Rechenmaschine.", "Temprana calculadora mecánica.", "Première machine à calculer mécanique.", "מחשבון גלגלי שיניים מוקדם.")),
        inv("stethoscope", [.medium], .industrial, .medicineBiology, "1816",
            names: iLoc("Stethoscope", "Stetoskop", "Stethoskop", "Estetoscopio", "Stéthoscope", "סטטוסקופ"),
            by: iAll("René Laennec"),
            note: iLoc("Revolutionized diagnosis of heart and lung disorders.", "Ułatwił osłuchiwanie serca i płuc.", "Verbesserte Herz- und Lungendiagnose.", "Mejoró el diagnóstico cardíaco y pulmonar.", "Révolutionna l'auscultation.", "שינה את אבחון הלב והריאות.")),
        inv("anesthesia", [.medium], .industrial, .medicineBiology, "1846",
            names: iLoc("Surgical Anesthesia", "Znieczulenie chirurgiczne", "Chirurgische Narkose", "Anestesia quirúrgica", "Anesthésie chirurgicale", "הרדמה כירורגית"),
            by: iAll("William T. G. Morton"),
            note: iLoc("Public ether demonstration enabled painless modern surgery.", "Umożliwiło bezbolesne operacje chirurgiczne.", "Ermöglichte schmerzfreie Operationen.", "Hizo posibles las cirugías sin dolor.", "Permit des opérations sans douleur.", "אפשרה ניתוחים ללא כאב.")),
        inv("mendel_laws", [.medium], .industrial, .medicineBiology, "1866",
            names: iLoc("Laws of Inheritance", "Prawa dziedziczenia", "Vererbungsregeln", "Leyes de la herencia", "Lois de l'hérédité", "חוקי התורשה"),
            by: iAll("Gregor Mendel"),
            note: iLoc("Pea-plant crosses revealed dominant and recessive traits.", "Krzyżówki grochu ujawniły cechy dominujące i recesywne.", "Erbsenkreuzungen enthüllten Gene.", "Los cruces de guisantes revelaron la genética.", "Les pois révélèrent la génétique.", "הכלאות אפונה חשפו תורשה דומיננטית ורצסיבית.")),
        inv("aspirin", [.medium], .industrial, .chemistryMaterials, "1897",
            names: iLoc("Aspirin", "Aspiryna", "Aspirin", "Aspirina", "Aspirine", "אספירין"),
            by: iAll("Felix Hoffmann"),
            note: iLoc("Synthesized pure acetylsalicylic acid for pain and fever.", "Kwas acetylosalicylowy łagodzący ból i gorączkę.", "Schmerz- und Fiebermittel weltweit.", "Analgésico sintético más usado.", "Antidouleur synthétique mondial.", "משכך כאבים ומוריד חום נפוץ.")),
        inv("em_induction", [.medium], .industrial, .physicsAstronomy, "1831",
            names: iLoc("Electromagnetic Induction", "Indukcja elektromagnetyczna", "Elektromagnetische Induktion", "Inducción electromagnética", "Induction électromagnétique", "השראה אלקטרומגנטית"),
            by: iAll("Michael Faraday"),
            note: iLoc("Moving magnets generate electricity — basis of all generators.", "Poruszający się magnes wytwarza prąd.", "Grundlage aller Stromgeneratoren.", "Base de todos los generadores eléctricos.", "Principe de tous les générateurs.", "הבסיס לכל הגנרטורים החשמליים.")),
        inv("relativity", [.medium], .modern, .physicsAstronomy, "1905",
            names: iLoc("Special Relativity", "Szczególna teoria względności", "Spezielle Relativitätstheorie", "Relatividad especial", "Relativité restreinte", "תורת היחסות הפרטית"),
            by: iAll("Albert Einstein"),
            note: iLoc("Linked space, time, and mass–energy via E = mc².", "Połączyła przestrzeń, czas oraz E = mc².", "Verband Raum, Zeit und E = mc².", "Unió espacio, tiempo y E = mc².", "Relia espace, temps et E = mc².", "חיברה מרחב, זמן ואת E = mc².")),
        inv("insulin", [.medium], .modern, .medicineBiology, "1921",
            names: iLoc("Insulin Isolation", "Wyizolowanie insuliny", "Insulin-Isolierung", "Aislamiento de la insulina", "Isolement de l'insuline", "בידוד האינסולין"),
            by: iLoc("Frederick Banting & Charles Best", "F. Banting i Ch. Best", "Banting & Best", "Banting y Best", "Banting & Best", "באנטינג ובסט"),
            note: iLoc("Turned type 1 diabetes from fatal into manageable.", "Zmieniło cukrzycę typu 1 w chorobę możliwą do leczenia.", "Machte Diabetes behandelbar.", "Transformó la diabetes en tratable.", "Rendit le diabète traitable.", "הפך סוכרת נעורים לניתנת לטיפול.")),
        // Overlap m13..m16 into Hard
        inv("radar", [.medium, .hard], .modern, .computingComms, "1935",
            names: iLoc("Radar", "Radar", "Radar", "Radar", "Radar", "מכ״ם (רדאר)"),
            by: iAll("Robert Watson-Watt"),
            note: iLoc("Used reflected radio echoes to track distant aircraft.", "Wykrywał samoloty za pomocą odbitych fal radiowych.", "Ortete Flugzeuge per Funkwellen.", "Detectó aviones con ondas de radio.", "Détecta les avions par écho radio.", "איתר מטוסים באמצעות גלי רדיו חוזרים.")),
        inv("transistor", [.medium, .hard], .modern, .computingComms, "1947",
            names: iLoc("Transistor", "Tranzystor", "Transistor", "Transistor", "Transistor", "טרנזיסטור"),
            by: iAll("Bardeen, Brattain & Shockley"),
            note: iLoc("Tiny solid-state switch powering every microchip today.", "Podstawowy przełącznik każdego współczesnego chipa.", "Schaltbaustein jedes modernen Mikrochips.", "Interruptor base de todo microchip.", "Composant clé de toute puce moderne.", "המתג הזעיר בבסיס כל שבב מחשב.")),
        inv("dna_helix", [.medium, .hard], .modern, .medicineBiology, "1953",
            names: iLoc("DNA Double Helix", "Podwójna helisa DNA", "DNA-Doppelhelix", "Doble hélice del ADN", "Double hélice d'ADN", "הסליל הכפול של ה-DNA"),
            by: iAll("Franklin, Watson & Crick"),
            note: iLoc("Explained how genetic information is copied and stored.", "Wyjaśniła sposób kopiowania i zapisu informacji genetycznej.", "Erklärte die Speicherung von Erbinformation.", "Explicó cómo se copia el código genético.", "Expliqua la réplication génétique.", "הסבירה כיצד המידע התורשתי נשמר ומשוכפל.")),
        inv("polio_vaccine", [.medium, .hard], .modern, .medicineBiology, "1955",
            names: iLoc("Polio Vaccine", "Szczepionka przeciw polio", "Polio-Impfstoff", "Vacuna contra la polio", "Vaccin antipolio", "חיסון לפוליו"),
            by: iAll("Jonas Salk"),
            note: iLoc("Halted devastating paralysis epidemics worldwide.", "Zatrzymała epidemie paraliżującej choroby.", "Stoppte weltweite Kinderlähmung.", "Frenó epidemias de parálisis infantil.", "Stoppa les épidémies de polio.", "עצר מגפות שיתוק ברחבי העולם.")),

        // MARK: - Hard (16 new; h13..h16 overlap +Ultimate)
        inv("archimedes_screw", [.hard], .ancient, .engineeringEveryday, "c. 250 BCE",
            names: iLoc("Archimedes' Screw", "Śruba Archimedesa", "Archimedische Schraube", "Tornillo de Arquímedes", "Vis d'Archimède", "בורג ארכימדס"),
            by: iAll("Archimedes"),
            note: iLoc("Helical pump raising water for irrigation and drainage.", "Spiralna pompa do podnoszenia wody.", "Förderschnecke zum Wasserpumpen.", "Bomba helicoidal para elevar agua.", "Vis sans fin pour pomper l'eau.", "משאבה סלילית לשאיבת מים.")),
        inv("seismoscope", [.hard], .ancient, .physicsAstronomy, "132 CE",
            names: iLoc("First Seismoscope", "Pierwszy sejsmoskop", "Erstes Seismoskop", "Primer sismoscopio", "Premier sismoscope", "הסייסמוסקופ הראשון"),
            by: iAll("Zhang Heng"),
            note: iLoc("Bronze vessel dropping balls to detect distant quakes.", "Brązowy przyrząd wykrywający kierunek trzęsień ziemi.", "Erkannte die Richtung ferner Beben.", "Detectó la dirección de sismos lejanos.", "Détectait la direction des séismes.", "זיהה כיוון של רעידות אדמה מרוחקות.")),
        inv("algebra", [.hard], .medieval, .computingComms, "c. 820",
            names: iLoc("Systematic Algebra", "Algebra systemowa", "Systematische Algebra", "Álgebra sistemática", "Algèbre systématique", "אלגברה שיטתית"),
            by: iAll("Al-Khwarizmi"),
            note: iLoc("His name also gave the modern computing word 'algorithm'.", "Od jego nazwiska pochodzi słowo „algorytm”.", "Sein Name prägte das Wort „Algorithmus“.", "Su nombre originó el término 'algoritmo'.", "Son nom donna le mot « algorithme ».", "שמו הוליד גם את המילה 'אלגוריתם'.")),
        inv("optics_book", [.hard], .medieval, .physicsAstronomy, "1021",
            names: iLoc("Book of Optics", "Księga optyki", "Buch der Optik", "Libro de Óptica", "Traité d'optique", "ספר האופטיקה"),
            by: iAll("Ibn al-Haytham"),
            note: iLoc("Established camera obscura experiments and scientific method.", "Opisał camera obscura i podstawy metody naukowej.", "Wegbereiter der experimentellen Optik.", "Sentó bases de la óptica experimental.", "Pionnier de la méthode expérimentale.", "ביסס את הניסוי המדעי באופטיקה.")),
        inv("mass_conserv", [.hard], .industrial, .chemistryMaterials, "1789",
            names: iLoc("Conservation of Mass", "Prawo zachowania masy", "Massenerhaltungssatz", "Conservación de la masa", "Conservation de la masse", "חוק שימור המסה"),
            by: iAll("Antoine Lavoisier"),
            note: iLoc("Showed chemical reactions rearrange, never destroy, mass.", "Reakcje chemiczne przekształcają, nie niszczą masy.", "Chemische Reaktionen vernichten keine Masse.", "La materia se transforma, no se destruye.", "Rien ne se perd, rien ne se crée.", "בתגובה כימית מסה משנה צורה אך לא אובדת.")),
        inv("oxygen", [.hard], .industrial, .chemistryMaterials, "1774",
            names: iLoc("Oxygen Gas Isolation", "Odkrycie tlenu", "Sauerstoff-Entdeckung", "Descubrimiento del oxígeno", "Découverte de l'oxygène", "גילוי גז החמצן"),
            by: iAll("Joseph Priestley"),
            note: iLoc("Isolated 'dephlogisticated air' essential for combustion.", "Wyizolował gaz niezbędny do spalania i oddychania.", "Isolierte lebenswichtigen Sauerstoff.", "Aisló el gas vital para la combustión.", "Isola le gaz essentiel à la vie.", "בידד את הגז החיוני לבעירה ולנשימה.")),
        inv("algorithm", [.hard], .industrial, .computingComms, "1843",
            names: iLoc("First Computer Algorithm", "Pierwszy algorytm komputerowy", "Erster Computeralgorithmus", "Primer algoritmo informático", "Premier algorithme informatique", "האלגוריתם הממוחשב הראשון"),
            by: iAll("Ada Lovelace"),
            note: iLoc("Written for Charles Babbage's mechanical Analytical Engine.", "Napisany dla maszyny analitycznej Babbage'a.", "Für Babbages Analytical Engine verfasst.", "Escrito para la máquina de Babbage.", "Conçu pour la machine de Babbage.", "נכתב עבור המנוע האנליטי של באבג'.")),
        inv("maxwell", [.hard], .industrial, .physicsAstronomy, "1865",
            names: iLoc("Electromagnetic Equations", "Równania Maxwella", "Maxwell-Gleichungen", "Ecuaciones de Maxwell", "Équations de Maxwell", "משוואות מקסוול"),
            by: iAll("James Clerk Maxwell"),
            note: iLoc("Proved light itself is an electromagnetic wave.", "Wykazały, że światło jest falą elektromagnetyczną.", "Zeigten, dass Licht eine EM-Welle ist.", "Demostraron que la luz es onda EM.", "Prouvèrent que la lumière est une onde EM.", "הוכיחו שהאור הוא גל אלקטרומגנטי.")),
        inv("electron", [.hard], .industrial, .physicsAstronomy, "1897",
            names: iLoc("Electron Discovery", "Odkrycie elektronu", "Entdeckung des Elektrons", "Descubrimiento del electrón", "Découverte de l'électron", "גילוי האלקטרון"),
            by: iAll("J. J. Thomson"),
            note: iLoc("First subatomic particle found inside the atom.", "Pierwsza odkryta cząstka subatomowa.", "Erstes entdecktes Elementarteilchen.", "Primera partícula subatómica hallada.", "Première particule subatomique.", "החלקיק התת-אטומי הראשון שהתגלה.")),
        inv("quantum", [.hard], .modern, .physicsAstronomy, "1900",
            names: iLoc("Quantum Hypothesis", "Hipoteza kwantów", "Quantenhypothese", "Hipótesis cuántica", "Hypothèse des quanta", "השערת הקוונטים"),
            by: iAll("Max Planck"),
            note: iLoc("Showed energy is emitted in discrete packets called quanta.", "Energia emitowana jest w porcjach — kwantach.", "Energie wird in Quantenpaketen abgegeben.", "La energía se emite en paquetes discretos.", "L'énergie est émise en paquets discrets.", "האנרגיה נפלטת במנות בדידות (קוונטים).")),
        inv("continental_drift", [.hard], .modern, .physicsAstronomy, "1912",
            names: iLoc("Continental Drift", "Dryf kontynentalny", "Kontinentaldrift", "Deriva continental", "Dérive des continents", "נדידת היבשות"),
            by: iAll("Alfred Wegener"),
            note: iLoc("Proposed Pangaea broke apart into today's continents.", "Zaproponował podział superkontynentu Pangea.", "Schlug den Urkontinent Pangäa vor.", "Propuso la ruptura de Pangea.", "Proposa la séparation de la Pangée.", "הציע שפנגיאה התפרקה ליבשות היום.")),
        inv("haber_bosch", [.hard], .modern, .chemistryMaterials, "1909",
            names: iLoc("Haber–Bosch Synthesis", "Synteza Habera–Boscha", "Haber-Bosch-Verfahren", "Síntesis Haber-Bosch", "Procédé Haber-Bosch", "תהליך האבר-בוש"),
            by: iLoc("Fritz Haber & Carl Bosch", "F. Haber i C. Bosch", "Haber & Bosch", "Haber y Bosch", "Haber & Bosch", "האבר ובוש"),
            note: iLoc("Turned atmospheric nitrogen into fertilizer feeding billions.", "Przemieniła azot w nawozy karmiące miliardy ludzi.", "Ermöglichte Kunstdünger für Milliarden.", "Produjo fertilizantes para miles de millones.", "Permis les engrais agricoles modernes.", "הפך חנקן מהאוויר לדשן המזין מיליארדים.")),
        // Overlap h13..h16 into Ultimate
        inv("expanding_universe", [.hard, .ultimate], .modern, .physicsAstronomy, "1929",
            names: iLoc("Expanding Universe", "Rozszerzanie się wszechświata", "Expansion des Universums", "Universo en expansión", "Expansion de l'univers", "התפשטות היקום"),
            by: iAll("Edwin Hubble"),
            note: iLoc("Distant galaxies recede proportionally to their distance.", "Odległe galaktyki oddalają się proporcjonalnie do dystansu.", "Ferne Galaxien entfernen sich gesetzmäßig.", "Las galaxias se alejan según su distancia.", "Les galaxies s'éloignent proportionnellement.", "גלקסיות רחוקות מתרחקות ביחס למרחקן.")),
        inv("nuclear_fission", [.hard, .ultimate], .modern, .physicsAstronomy, "1938",
            names: iLoc("Nuclear Fission", "Rozszczepienie jądra", "Kernspaltung", "Fisión nuclear", "Fission nucléaire", "ביקוע גרעיני"),
            by: iAll("Meitner, Hahn & Strassmann"),
            note: iLoc("Splitting heavy atoms releases vast nuclear energy.", "Rozszczepienie ciężkich jąder uwalnia ogromną energię.", "Setzt enorme Bindungsenergie frei.", "Dividir átomos libera gran energía.", "Libère une immense énergie nucléaire.", "פיצול גרעין אטום משחרר אנרגיה עצומה.")),
        inv("laser", [.hard, .ultimate], .modern, .physicsAstronomy, "1960",
            names: iLoc("First Working Laser", "Pierwszy działający laser", "Erster Laser", "Primer láser funcional", "Premier laser", "הלייזר הפעיל הראשון"),
            by: iAll("Theodore Maiman"),
            note: iLoc("Coherent ruby beam revolutionized surgery, fiber optics, and DVDs.", "Spójna wiązka światła zmieniła chirurgię i optykę.", "Kohärentes Licht für Medizin und Glasfaser.", "Haz coherente clave en cirugía y fibra.", "Faisceau cohérent clé en optique.", "קרן אור קוהרנטית ששינתה רפואה ותקשורת.")),
        inv("microprocessor", [.hard, .ultimate], .digital, .computingComms, "1971",
            names: iLoc("Microprocessor 4004", "Mikroprocesor 4004", "Mikroprozessor 4004", "Microprocesador 4004", "Microprocesseur 4004", "מיקרו-מעבד 4004"),
            by: iAll("Federico Faggin / Intel"),
            note: iLoc("First commercial single-chip CPU launched personal computing.", "Pierwszy komercyjny procesor na jednym chipie.", "Erste kommerzielle Ein-Chip-CPU.", "Primera CPU comercial en un chip.", "Premier CPU commercial sur puce.", "המעבד המסחרי הראשון על שבב אחד.")),

        // MARK: - Ultimate (16 new; u13..u16 overlap +Godlike)
        inv("antikythera", [.ultimate], .ancient, .physicsAstronomy, "c. 100 BCE", named: false,
            names: iLoc("Antikythera Mechanism", "Mechanizm z Antykithiry", "Mechanismus von Antikythera", "Mecanismo de Anticitera", "Machine d'Anticythère", "מנגנון אנטיקיתרה"),
            by: iLoc("Ancient Greece", "Starożytna Grecja", "Altes Griechenland", "Antigua Grecia", "Grèce antique", "יוון העתיקה"),
            note: iLoc("Bronze geared analog computer tracking eclipses and Olympics.", "Analogowy komputer obliczający zaćmienia i igrzyska.", "Antiker Zahnrad-Analogrechner.", "Computadora analógica griega de eclipses.", "Calculateur analogique antique.", "מחשב אנלוגי יווני קדום לחישוב ליקויים.")),
        inv("roman_concrete", [.ultimate], .ancient, .chemistryMaterials, "c. 200 BCE", named: false,
            names: iLoc("Roman Hydraulic Concrete", "Rzymski beton hydrauliczny", "Römischer Beton", "Hormigón romano", "Béton romain", "בטון רומי הידראולי"),
            by: iLoc("Ancient Rome", "Starożytny Rzym", "Altes Rom", "Antigua Roma", "Rome antique", "רומא העתיקה"),
            note: iLoc("Volcanic ash mix hardened underwater and still stands today.", "Twardniał pod wodą; Panteon stoi do dziś.", "Härtete unter Wasser aus.", "Se endurecía bajo el agua.", "Durcissait même sous l'eau.", "התקשה מתחת למים ושורד עד היום.")),
        inv("movable_type", [.ultimate], .medieval, .computingComms, "c. 1040",
            names: iLoc("Ceramic Movable Type", "Ceramiczna ruchoma czcionka", "Keramik-Drucklettern", "Tipos móviles cerámicos", "Caractères mobiles en céramique", "אותיות דפוס קרמיות"),
            by: iAll("Bi Sheng"),
            note: iLoc("Invented four centuries before Gutenberg's metal press.", "Cztery wieki przed metalową prasą Gutenberga.", "Vier Jahrhunderte vor Gutenberg.", "Cuatro siglos antes que Gutenberg.", "Quatre siècles avant Gutenberg.", "הומצא ארבע מאות שנה לפני גוטנברג.")),
        inv("analytic_geom", [.ultimate], .renaissance, .physicsAstronomy, "1637",
            names: iLoc("Analytic Geometry", "Geometria analityczna", "Analytische Geometrie", "Geometría analítica", "Géométrie analytique", "גאומטריה אנליטית"),
            by: iAll("René Descartes"),
            note: iLoc("Joined algebra and shapes via Cartesian x–y coordinates.", "Połączyła algebrę i geometrię układem współrzędnych.", "Verband Algebra mit Koordinaten.", "Unió álgebra y curvas con coordenadas.", "Relia algèbre et coordonnées.", "חיברה אלגברה וגאומטריה בעזרת צירים.")),
        inv("barometer", [.ultimate], .renaissance, .physicsAstronomy, "1643",
            names: iLoc("Mercury Barometer", "Barometr rtęciowy", "Quecksilberbarometer", "Barómetro de mercurio", "Baromètre à mercure", "ברומטר כספית"),
            by: iAll("Evangelista Torricelli"),
            note: iLoc("Measured air pressure and proved Earth's atmosphere has weight.", "Zmierzył ciśnienie i ciężar atmosfery.", "Maß den Luftdruck der Atmosphäre.", "Midió la presión atmosférica.", "Mesura la pression atmosphérique.", "מדד את לחץ ומשקל האטמוספירה.")),
        inv("cells", [.ultimate], .renaissance, .medicineBiology, "1665",
            names: iLoc("Discovery of Biological Cells", "Odkrycie komórek", "Entdeckung der Zelle", "Descubrimiento de la célula", "Découverte de la cellule", "גילוי התא הביולוגי"),
            by: iAll("Robert Hooke"),
            note: iLoc("Named microscopic compartments seen in slices of cork.", "Nazwał mikroskopijne komory obserwowane w korku.", "Benannte die Poren im Kork.", "Nombró las celdillas del corcho.", "Nomma les cavités du liège.", "טבע את המונח 'תא' בצפייה בשעם.")),
        inv("antiseptic", [.ultimate], .industrial, .medicineBiology, "1865",
            names: iLoc("Antiseptic Surgery", "Antyseptyka chirurgiczna", "Antiseptische Chirurgie", "Cirugía antiséptica", "Chirurgie antiseptique", "כירורגיה אנטיספטית"),
            by: iAll("Joseph Lister"),
            note: iLoc("Carbolic acid sterilization slashed deadly hospital infections.", "Sterylizacja drastycznie obniżyła śmiertelność.", "Senkte tödliche Infektionen massiv.", "Redujo drásticamente las infecciones.", "Réduisit fortement les infections.", "הפחיתה דרמטית זיהומים קטלניים.")),
        inv("blood_groups", [.ultimate], .modern, .medicineBiology, "1901",
            names: iLoc("ABO Blood Groups", "Grupy krwi ABO", "ABO-Blutgruppen", "Grupos sanguíneos ABO", "Groupes sanguins ABO", "קבוצות דם ABO"),
            by: iAll("Karl Landsteiner"),
            note: iLoc("Made blood transfusions safe instead of fatal.", "Uczyniło transfuzje krwi bezpiecznymi.", "Machte Bluttransfusionen sicher.", "Hizo seguras las transfusiones.", "Sécurisa les transfusions sanguines.", "הפך עירויי דם לבטוחים.")),
        inv("nucleus", [.ultimate], .modern, .physicsAstronomy, "1911",
            names: iLoc("Atomic Nucleus", "Jądro atomowe", "Atomkern", "Núcleo atómico", "Noyau atomique", "גרעין האטום"),
            by: iAll("Ernest Rutherford"),
            note: iLoc("Gold-foil experiment revealed dense positive atomic cores.", "Eksperyment ze złotą folią odkrył gęste jądro.", "Goldfolienversuch zeigte den Atomkern.", "Experimento de lámina de oro.", "Expérience de la feuille d'or.", "ניסוי עלה הזהב חשף את הגרעין.")),
        inv("superconductivity", [.ultimate], .modern, .physicsAstronomy, "1911",
            names: iLoc("Superconductivity", "Nadprzewodnictwo", "Supraleitung", "Superconductividad", "Supraconductivité", "מוליכות-על"),
            by: iAll("Heike Kamerlingh Onnes"),
            note: iLoc("Zero electrical resistance observed in mercury near 4 K.", "Zerowy opór elektryczny rtęci w 4 K.", "Null elektrischer Widerstand bei 4 K.", "Resistencia cero cerca de 4 K.", "Résistance nulle vers 4 K.", "התנגדות חשמלית אפסית בכספית ב-4 K.")),
        inv("jet_engine", [.ultimate], .modern, .transportEnergy, "1937",
            names: iLoc("Jet Engine", "Silnik odrzutowy", "Strahltriebwerk", "Motor a reacción", "Turboréacteur", "מנוע סילון"),
            by: iAll("Frank Whittle"),
            note: iLoc("Shrank intercontinental air travel from days to hours.", "Skrócił loty międzykontynentalne z dni do godzin.", "Verkürzte Langstreckenflüge drastisch.", "Acortó los vuelos transoceánicos.", "Raccourcit les vols long-courriers.", "קיצר טיסות בין-יבשתיות מימים לשעות.")),
        inv("sputnik", [.ultimate], .modern, .transportEnergy, "1957",
            names: iLoc("Sputnik 1 Satellite", "Sputnik 1", "Sputnik 1", "Sputnik 1", "Spoutnik 1", "ספוטניק 1"),
            by: iAll("Sergei Korolev"),
            note: iLoc("First artificial Earth satellite inaugurated the Space Age.", "Pierwszy sztuczny satelita rozpoczął erę kosmiczną.", "Erster künstlicher Satellit im All.", "Primer satélite artificial terrestre.", "Premier satellite artificiel.", "הלוויין המלאכותי הראשון פתח את עידן החלל.")),
        // Overlap u13..u16 into Godlike
        inv("cmb", [.ultimate, .godlike], .modern, .physicsAstronomy, "1964",
            names: iLoc("Cosmic Microwave Background", "Mikrofalowe promieniowanie tła", "Kosmische Hintergrundstrahlung", "Fondo cósmico de microondas", "Fond diffus cosmologique", "קרינת הרקע הקוסמית"),
            by: iLoc("Penzias & Wilson", "Penzias i Wilson", "Penzias & Wilson", "Penzias y Wilson", "Penzias & Wilson", "פנזיאס ווילסון"),
            note: iLoc("Faint afterglow confirming the Big Bang model.", "Echo Wielkiego Wybuchu potwierdzające teorię.", "Beleg für das Urknallmodell.", "Eco térmico del Big Bang.", "Écho fossile du Big Bang.", "ההד החלוש המאשש את המפץ הגדול.")),
        inv("mri", [.ultimate, .godlike], .digital, .medicineBiology, "1977",
            names: iLoc("MRI Scanner", "Rezonans magnetyczny (MRI)", "MRT-Scanner", "Escáner de resonancia (RM)", "Scanner IRM", "סורק MRI"),
            by: iLoc("Lauterbur & Mansfield", "Lauterbur i Mansfield", "Lauterbur & Mansfield", "Lauterbur y Mansfield", "Lauterbur & Mansfield", "לוטרבור ומנספילד"),
            note: iLoc("Detailed soft-tissue imaging using magnets instead of X-rays.", "Obrazowanie tkanek bez promieniowania jonizującego.", "Weichteilbilder ohne Röntgenstrahlen.", "Imágenes médicas sin rayos X.", "Imagerie sans rayons X.", "הדמיה רפואית מפורטת ללא קרינת רנטגן.")),
        inv("gps", [.ultimate, .godlike], .digital, .transportEnergy, "1978",
            names: iLoc("GPS Satellite Navigation", "Nawigacja satelitarna GPS", "GPS-Navigation", "Navegación satelital GPS", "Navigation GPS", "ניווט לווייני GPS"),
            by: iLoc("Gladys West & Roger Easton", "G. West i R. Easton", "West & Easton", "West y Easton", "West & Easton", "ווסט ואיסטון"),
            note: iLoc("Pinpoints position anywhere on Earth using atomic clocks.", "Wyznacza pozycję na Ziemi dzięki zegarom atomowym.", "Weltweite Ortung per Atomuhren.", "Ubica posiciones mediante relojes atómicos.", "Localisation précise par horloges atomiques.", "מאכן מיקום מדויק בעזרת שעונים אטומיים.")),
        inv("pcr", [.ultimate, .godlike], .digital, .medicineBiology, "1983",
            names: iLoc("PCR DNA Amplification", "Amplifikacja DNA (PCR)", "PCR-DNA-Vervielfältigung", "Amplificación PCR de ADN", "Amplification PCR", "שכפול DNA ב-PCR"),
            by: iAll("Kary Mullis"),
            note: iLoc("Copies tiny DNA samples millions of times in hours.", "Powiela śladowe ilości DNA w miliony kopii.", "Vervielfältigt DNA millionenfach.", "Multiplica ADN millones de veces.", "Amplifie l'ADN des millions de fois.", "משכפל דגימת DNA זעירה למיליוני עותקים.")),

        // MARK: - Godlike (16 new + 4 overlap = 20)
        inv("earth_circ", [.godlike], .ancient, .physicsAstronomy, "c. 240 BCE",
            names: iLoc("Earth's Circumference", "Obwód Ziemi", "Erdumfang", "Circunferencia terrestre", "Circonférence de la Terre", "היקף כדור הארץ"),
            by: iAll("Eratosthenes"),
            note: iLoc("Computed using shadow angles between Syene and Alexandria.", "Obliczony na podstawie cieni w Syenie i Aleksandrii.", "Aus Schattenwinkeln genau berechnet.", "Calculada con ángulos de sombra.", "Calculée avec l'angle des ombres.", "חושב בדיוק רב לפי זוויות צל.")),
        inv("zero", [.godlike], .medieval, .computingComms, "628 CE",
            names: iLoc("Zero as a Number", "Zero jako liczba", "Null als Zahl", "El cero como número", "Le zéro comme nombre", "האפס כמספר"),
            by: iAll("Brahmagupta"),
            note: iLoc("Defined arithmetic rules for computing with zero.", "Zdefiniował działania arytmetyczne z zerem.", "Formulierte Rechenregeln für die Null.", "Definió reglas aritméticas del cero.", "Définit l'arithmétique du zéro.", "הגדיר כללי חישוב עבור המספר אפס.")),
        inv("fibonacci", [.godlike], .medieval, .computingComms, "1202",
            names: iLoc("Fibonacci Sequence in Europe", "Ciąg Fibonacciego w Europie", "Fibonacci-Folge in Europa", "Sucesión de Fibonacci", "Suite de Fibonacci", "סדרת פיבונאצ'י באירופה"),
            by: iAll("Leonardo Fibonacci"),
            note: iLoc("Introduced Hindu-Arabic numerals and rabbit growth series.", "Upowszechnił cyfry arabskie i słynny ciąg.", "Führte indisch-arabische Ziffern ein.", "Introdujo los números indoarábigos.", "Introduisit les chiffres arabes.", "הכניס את הספרות ההודו-ערביות לאירופה.")),
        inv("logarithms", [.godlike], .renaissance, .computingComms, "1614",
            names: iLoc("Logarithms", "Logarytmy", "Logarithmen", "Logaritmos", "Logarithmes", "לוגריתמים"),
            by: iAll("John Napier"),
            note: iLoc("Turned arduous multiplication into simple addition.", "Zamieniły trudne mnożenie w proste dodawanie.", "Vereinfachten Multiplikationen erheblich.", "Transformaron productos en sumas.", "Transformèrent produits en additions.", "הפכו כפל מורכב לחיבור פשוט.")),
        inv("speed_light", [.godlike], .renaissance, .physicsAstronomy, "1676",
            names: iLoc("Finite Speed of Light", "Skończona prędkość światła", "Endliche Lichtgeschwindigkeit", "Velocidad finita de la luz", "Vitesse finie de la lumière", "מהירות האור הסופית"),
            by: iAll("Ole Rømer"),
            note: iLoc("Measured by timing delayed eclipses of Jupiter's moon Io.", "Zmierzona na podstawie zaćmień księżyca Io.", "Aus Verzögerungen von Jupitermond Io.", "Medida con eclipses de la luna Ío.", "Mesurée via les éclipses de Io.", "נמדדה לפי עיכוב ליקויי הירח איו.")),
        inv("electromagnetism", [.godlike], .industrial, .physicsAstronomy, "1820",
            names: iLoc("Electricity–Magnetism Link", "Związek prądu i magnetyzmu", "Elektromagnetismus-Beweis", "Vínculo electricidad-magnetismo", "Lien électricité-magnétisme", "קשר חשמל-מגנטיות"),
            by: iAll("Hans Christian Ørsted"),
            note: iLoc("Saw electric current deflect a nearby compass needle.", "Zaobserwował odchylenie igły kompasu przez prąd.", "Strom lenkte eine Kompassnadel ab.", "La corriente desvió una brújula.", "Le courant dévia une boussole.", "ראה זרם חשמלי מסיט מחט מצפן.")),
        inv("non_euclidean", [.godlike], .industrial, .physicsAstronomy, "1829",
            names: iLoc("Non-Euclidean Geometry", "Geometria nieeuklidesowa", "Nichteuklidische Geometrie", "Geometría no euclidiana", "Géométrie non euclidienne", "גאומטריה לא-אוקלידית"),
            by: iLoc("Lobachevsky & Bolyai", "Łobaczewski i Bolyai", "Lobatschewski & Bolyai", "Lobachevski y Bolyai", "Lobatchevski & Bolyai", "לובצ'בסקי ובולאי"),
            note: iLoc("Freed math from flat space, paving the way for Einstein.", "Otworzyła drogę do ogólnej teorii względności.", "Wegbereiter für Einsteins Raumzeit.", "Clave para la relatividad general.", "Prélude à la relativité générale.", "סללה את הדרך לתורת היחסות הכללית.")),
        inv("entropy", [.godlike], .industrial, .physicsAstronomy, "1865",
            names: iLoc("Concept of Entropy", "Pojęcie entropii", "Entropie-Begriff", "Concepto de entropía", "Concept d'entropie", "מושג האנטרופיה"),
            by: iAll("Rudolf Clausius"),
            note: iLoc("Quantified the Second Law of Thermodynamics.", "Opisało drugą zasadę termodynamiki.", "Prägte den 2. Hauptsatz der Thermodynamik.", "Formalizó la segunda ley termodinámica.", "Formalisa le 2e principe thermodynamique.", "ניסח את החוק השני של התרמודינמיקה.")),
        inv("noether", [.godlike], .modern, .physicsAstronomy, "1915",
            names: iLoc("Noether's Symmetry Theorem", "Twierdzenie Noether", "Noether-Theorem", "Teorema de Noether", "Théorème de Noether", "משפט נתר"),
            by: iAll("Emmy Noether"),
            note: iLoc("Linked every physical symmetry to a conservation law.", "Połączyło symetrię z prawami zachowania.", "Verband Symmetrien mit Erhaltungsgrößen.", "Unió simetrías con leyes de conservación.", "Relia symétries et lois de conservation.", "חיבר כל סימטריה לחוק שימור.")),
        inv("uncertainty", [.godlike], .modern, .physicsAstronomy, "1927",
            names: iLoc("Uncertainty Principle", "Zasada nieoznaczoności", "Unschärferelation", "Principio de incertidumbre", "Principe d'incertitude", "עקרון אי-הוודאות"),
            by: iAll("Werner Heisenberg"),
            note: iLoc("Position and momentum cannot both be exact simultaneously.", "Nie można jednocześnie dokładnie znać położenia i pędu.", "Ort und Impuls nicht zugleich exakt messbar.", "Posición y momento no son exactos a la vez.", "Position et impulsion limitées.", "אי אפשר למדוד יחד מיקום ותנע בדיוק מוחלט.")),
        inv("transposons", [.godlike], .modern, .medicineBiology, "1950",
            names: iLoc("Jumping Genes (Transposons)", "Transpozony (ruchome geny)", "Springende Gene", "Genes saltarines (transposones)", "Transposons", "גנים קופצים"),
            by: iAll("Barbara McClintock"),
            note: iLoc("Showed DNA segments can move within chromosomes.", "Wykazała, że geny potrafią zmieniać miejsce.", "Zeigte bewegliche DNA-Abschnitte.", "Mostró que el ADN se reubica.", "Montra la mobilité des gènes.", "הוכיחה שמקטעי DNA מסוגלים לנדוד.")),
        inv("info_theory", [.godlike], .modern, .computingComms, "1948",
            names: iLoc("Information Theory", "Teoria informacji", "Informationstheorie", "Teoría de la información", "Théorie de l'information", "תורת האינפורמציה"),
            by: iAll("Claude Shannon"),
            note: iLoc("Defined the 'bit' and mathematical limits of compression.", "Zdefiniowała bit i granice kompresji danych.", "Definierte das Bit und Datenkompression.", "Definió el bit y los límites del dato.", "Définit le bit et la compression.", "הגדירה את הביט וגבולות הדחיסה.")),
        inv("rsa", [.godlike], .digital, .computingComms, "1977",
            names: iLoc("RSA Public-Key Crypto", "Kryptografia RSA", "RSA-Verschlüsselung", "Criptografía RSA", "Cryptographie RSA", "הצפנת RSA"),
            by: iAll("Rivest, Shamir & Adleman"),
            note: iLoc("Secured online banking and HTTPS via prime factorization.", "Zabezpieczyła bankowość i HTTPS liczbami pierwszymi.", "Sichert HTTPS über Primzahlen.", "Asegura HTTPS con números primos.", "Sécurise HTTPS grâce aux nombres premiers.", "מאבטחת את האינטרנט בעזרת מספרים ראשוניים.")),
        inv("graphene", [.godlike], .digital, .chemistryMaterials, "2004",
            names: iLoc("Graphene Isolation", "Izolacja grafenu", "Graphen-Isolierung", "Aislamiento del grafeno", "Isolement du graphène", "בידוד הגרפן"),
            by: iLoc("Andre Geim & Konstantin Novoselov", "A. Geim i K. Nowosiołow", "Geim & Novoselov", "Geim y Novoselov", "Geim & Novoselov", "גיים ונובוסלוב"),
            note: iLoc("Single-atom carbon sheet peeled off using sticky tape.", "Jednoatomowa warstwa węgla uzyskana taśmą klejącą.", "Ein-Atom-Schicht aus Graphit mit Klebeband.", "Lámina de un átomo obtenida con cinta.", "Feuille d'un atome extraite au ruban.", "יריעת פחמן בעובי אטום יחיד שהופרדה בסרט דביק.")),
        inv("crispr", [.godlike], .digital, .medicineBiology, "2012",
            names: iLoc("CRISPR-Cas9 Gene Editing", "Edycja genów CRISPR-Cas9", "CRISPR-Cas9-Genschere", "Edición genética CRISPR-Cas9", "Édition génétique CRISPR-Cas9", "עריכת גנים CRISPR-Cas9"),
            by: iLoc("Jennifer Doudna & Emmanuelle Charpentier", "J. Doudna i E. Charpentier", "Doudna & Charpentier", "Doudna y Charpentier", "Doudna & Charpentier", "דאודנה ושרפנטייה"),
            note: iLoc("Programmable RNA-guided scissors revolutionizing biotech.", "Programowalne nożyczki molekularne RNA.", "Programmierbare RNA-Genschere.", "Tijeras moleculares programables.", "Ciseaux moléculaires programmables.", "מספריים מולקולריים ניתנים לתכנות.")),
        inv("mrna_mod", [.godlike], .digital, .medicineBiology, "2005",
            names: iLoc("mRNA Vaccine Modification", "Modyfikacja szczepionek mRNA", "mRNA-Impfstoff-Modifikation", "Modificación de vacunas ARNm", "Modification des vaccins ARNm", "התאמת חיסוני mRNA"),
            by: iLoc("Katalin Karikó & Drew Weissman", "K. Karikó i D. Weissman", "Karikó & Weissman", "Karikó y Weissman", "Karikó & Weissman", "קריקו ווייסמן"),
            note: iLoc("Nucleoside tweaks stopped immune rejection of synthetic mRNA.", "Umożliwiła bezpieczne i skuteczne szczepionki mRNA.", "Machte mRNA-Impfstoffe sicher.", "Evitó el rechazo inmune del ARNm.", "Rendit les vaccins ARNm efficaces.", "אפשרה חיסוני mRNA בטוחים ויעילים."))
    ]

    // MARK: - 59. Inventions & Scientific Discoveries Generator

    private func isUniqueInventor(_ item: InventionItem) -> Bool {
        guard item.hasNamedInventor else { return false }
        let target = item.inventors["en"]?.lowercased() ?? ""
        return Self.inventionStorage.filter { ($0.inventors["en"]?.lowercased() ?? "") == target }.count == 1
    }

    func generateInventions(level: GameLevel, maxTime: Double) -> Question {
        let pool = inventionsPool(for: level)
        let item = pool.randomElement() ?? Self.inventionStorage[0]
        return makeInventionQuestion(from: item, level: level, maxTime: maxTime)
    }

    func makeInventionQuestion(from item: InventionItem, level: GameLevel, maxTime: Double) -> Question {
        let canWho = item.hasNamedInventor
        let canWhat = isUniqueInventor(item)
        let roll = Int.random(in: 0..<100)

        switch level {
        case .beginner:
            if canWho && roll < 60 {
                return makeWhoInventedQuestion(for: item, maxTime: maxTime)
            } else {
                return makeWhichEraQuestion(for: item, maxTime: maxTime)
            }
        case .easy:
            if canWho && roll < 42 {
                return makeWhoInventedQuestion(for: item, maxTime: maxTime)
            } else if canWhat && roll < 72 {
                return makeWhatInventedQuestion(for: item, maxTime: maxTime)
            } else {
                return makeWhichEraQuestion(for: item, maxTime: maxTime)
            }
        default:
            if canWho && roll < 30 {
                return makeWhoInventedQuestion(for: item, maxTime: maxTime)
            } else if canWhat && roll < 54 {
                return makeWhatInventedQuestion(for: item, maxTime: maxTime)
            } else if roll < 76 {
                return makeWhichEraQuestion(for: item, maxTime: maxTime)
            } else {
                let challenge: InventionChallenge = Bool.random() ? .byEra(item.era) : .byField(item.field)
                return makeInventionMultiSelectQuestion(for: item, challenge: challenge, maxTime: maxTime)
            }
        }
    }

    private func makeWhoInventedQuestion(for item: InventionItem, maxTime: Double) -> Question {
        let correctInventor = localizedInventionInventor(for: item)
        let sameEraField = Self.inventionStorage.filter { $0.key != item.key && $0.hasNamedInventor && $0.era == item.era && $0.field == item.field }.shuffled()
        let sameEra = Self.inventionStorage.filter { $0.key != item.key && $0.hasNamedInventor && $0.era == item.era }.shuffled()
        let sameField = Self.inventionStorage.filter { $0.key != item.key && $0.hasNamedInventor && $0.field == item.field }.shuffled()
        let fallback = Self.inventionStorage.filter { $0.key != item.key && $0.hasNamedInventor }.shuffled()

        let distractors = (sameEraField + sameEra + sameField + fallback).map { localizedInventionInventor(for: $0) }
        let options = makeStringOptions(correct: correctInventor, distractors: distractors)
        let correctIdx = options.firstIndex(of: correctInventor) ?? 0

        return Question(
            itemKey: item.key,
            text: localizedInventionName(for: item),
            subtext: NSLocalizedString("prompt_inv_who", comment: "Who invented or discovered this?"),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime
        )
    }

    private func makeWhatInventedQuestion(for item: InventionItem, maxTime: Double) -> Question {
        let correctName = localizedInventionName(for: item)
        let sameEraField = Self.inventionStorage.filter { $0.key != item.key && $0.era == item.era && $0.field == item.field }.shuffled()
        let sameEra = Self.inventionStorage.filter { $0.key != item.key && $0.era == item.era }.shuffled()
        let sameField = Self.inventionStorage.filter { $0.key != item.key && $0.field == item.field }.shuffled()
        let fallback = Self.inventionStorage.filter { $0.key != item.key }.shuffled()

        let distractors = (sameEraField + sameEra + sameField + fallback).map { localizedInventionName(for: $0) }
        let options = makeStringOptions(correct: correctName, distractors: distractors)
        let correctIdx = options.firstIndex(of: correctName) ?? 0

        return Question(
            itemKey: item.key,
            text: localizedInventionInventor(for: item),
            subtext: NSLocalizedString("prompt_inv_what", comment: "What breakthrough is credited to them?"),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime
        )
    }

    private func makeWhichEraQuestion(for item: InventionItem, maxTime: Double) -> Question {
        let correctEra = localizedInventionEra(for: item.era)
        let distractors = InventionEra.allCases.filter { $0 != item.era }.shuffled().map { localizedInventionEra(for: $0) }
        let options = makeStringOptions(correct: correctEra, distractors: distractors)
        let correctIdx = options.firstIndex(of: correctEra) ?? 0

        return Question(
            itemKey: item.key,
            text: localizedInventionName(for: item),
            subtext: NSLocalizedString("prompt_inv_era", comment: "Which historical era?"),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime
        )
    }

    private func makeInventionMultiSelectQuestion(
        for item: InventionItem,
        challenge: InventionChallenge,
        maxTime: Double
    ) -> Question {
        let matchingPool = Self.inventionStorage
            .filter { $0.key != item.key && challenge.matches($0) }
            .shuffled()
        let nonMatchingPool = Self.inventionStorage
            .filter { $0.key != item.key && !challenge.matches($0) }
            .shuffled()

        let maxPossibleCorrect = min(4, 1 + matchingPool.count)
        let desiredCorrect = Array(1...max(1, maxPossibleCorrect)).randomElement() ?? 1

        var chosenCorrect: [InventionItem] = [item]
        var usedKeys = Set<String>([item.key])
        var usedLoc = Set<String>([localizedInventionName(for: item).lowercased()])

        for cand in matchingPool {
            if chosenCorrect.count >= desiredCorrect { break }
            let loc = localizedInventionName(for: cand).lowercased()
            if usedKeys.insert(cand.key).inserted && usedLoc.insert(loc).inserted {
                chosenCorrect.append(cand)
            }
        }

        let neededDistractors = 4 - chosenCorrect.count
        var chosenDistractors: [InventionItem] = []
        for cand in nonMatchingPool {
            if chosenDistractors.count >= neededDistractors { break }
            let loc = localizedInventionName(for: cand).lowercased()
            if usedKeys.insert(cand.key).inserted && usedLoc.insert(loc).inserted {
                chosenDistractors.append(cand)
            }
        }

        var combined: [(InventionItem, Bool)] = chosenCorrect.map { ($0, true) } + chosenDistractors.map { ($0, false) }
        combined.shuffle()

        let options = combined.map { localizedInventionName(for: $0.0) }
        var correctIndices = Set<Int>()
        for (idx, entry) in combined.enumerated() where entry.1 {
            correctIndices.insert(idx)
        }

        return Question(
            itemKey: item.key,
            text: localizedInventionChallenge(for: challenge),
            subtext: NSLocalizedString("prompt_inv_select_group", comment: "Select all matching breakthroughs"),
            options: options,
            correctIndex: correctIndices.sorted().first ?? 0,
            maxTime: maxTime * 1.25,
            interactionMode: .multiSelect(correctIndices: correctIndices)
        )
    }
}
