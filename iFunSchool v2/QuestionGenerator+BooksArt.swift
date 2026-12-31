import Foundation

// MARK: - Music & Arts: Classic Books, Authors & Art Movements (62)

enum CultureMedium: String, CaseIterable {
    case literature
    case visualArt
    case classicalMusic

    var names: [String: String] {
        switch self {
        case .literature: return ["en": "Literature", "pl": "Literatura", "de": "Literatur", "es": "Literatura", "fr": "Littérature", "he": "ספרות"]
        case .visualArt: return ["en": "Visual Art", "pl": "Sztuki piękne", "de": "Bildende Kunst", "es": "Artes visuales", "fr": "Beaux-arts", "he": "אמנות חזותית"]
        case .classicalMusic: return ["en": "Classical Music", "pl": "Muzyka klasyczna", "de": "Klassische Musik", "es": "Música clásica", "fr": "Musique classique", "he": "מוזיקה קלאסית"]
        }
    }
}

enum CultureEra: String, CaseIterable {
    case ancientMedieval
    case renaissance
    case baroqueClassical
    case romanticAge
    case impressionistAge
    case modernAge

    var names: [String: String] {
        switch self {
        case .ancientMedieval: return ["en": "Ancient & Medieval (<1400)", "pl": "Starożytność i średniowiecze (<1400)", "de": "Antike & Mittelalter (<1400)", "es": "Antigüedad y Edad Media (<1400)", "fr": "Antiquité & Moyen Âge (<1400)", "he": "העת העתיקה וימי הביניים (<1400)"]
        case .renaissance: return ["en": "Renaissance (1400–1600)", "pl": "Renesans (1400–1600)", "de": "Renaissance (1400–1600)", "es": "Renacimiento (1400–1600)", "fr": "Renaissance (1400–1600)", "he": "רנסאנס (1400–1600)"]
        case .baroqueClassical: return ["en": "Baroque & Classical (1600–1800)", "pl": "Barok i klasycyzm (1600–1800)", "de": "Barock & Klassik (1600–1800)", "es": "Barroco y Clasicismo (1600–1800)", "fr": "Baroque & Classicisme (1600–1800)", "he": "בארוק וקלאסיציזם (1600–1800)"]
        case .romanticAge: return ["en": "Romanticism & Realism (1800–1870)", "pl": "Romantyzm i realizm (1800–1870)", "de": "Romantik & Realismus (1800–1870)", "es": "Romanticismo y Realismo (1800–1870)", "fr": "Romantisme & Réalisme (1800–1870)", "he": "רומנטיקה וריאליזם (1800–1870)"]
        case .impressionistAge: return ["en": "Impressionism & Fin de Siècle (1870–1910)", "pl": "Impresjonizm i przełom wieków (1870–1910)", "de": "Impressionismus (1870–1910)", "es": "Impresionismo y fin de siglo (1870–1910)", "fr": "Impressionnisme (1870–1910)", "he": "אימפרסיוניזם (1870–1910)"]
        case .modernAge: return ["en": "Modernism & 20th Century (1910–1975)", "pl": "Modernizm i XX wiek (1910–1975)", "de": "Moderne & 20. Jh. (1910–1975)", "es": "Modernismo y siglo XX (1910–1975)", "fr": "Modernisme & XXe s. (1910–1975)", "he": "מודרניזם והמאה ה-20 (1910–1975)"]
        }
    }
}

enum ArtMovement: String, CaseIterable {
    case renaissance
    case baroque
    case romanticism
    case impressionism
    case postImpressionism
    case expressionism
    case artNouveau
    case cubism
    case surrealism
    case popArt
    case ukiyoE
    case modernism

    var names: [String: String] {
        switch self {
        case .renaissance: return ["en": "Renaissance", "pl": "Renesans", "de": "Renaissance", "es": "Renacimiento", "fr": "Renaissance", "he": "רנסאנס"]
        case .baroque: return ["en": "Baroque", "pl": "Barok", "de": "Barock", "es": "Barroco", "fr": "Baroque", "he": "בארוק"]
        case .romanticism: return ["en": "Romanticism", "pl": "Romantyzm", "de": "Romantik", "es": "Romanticismo", "fr": "Romantisme", "he": "רומנטיקה"]
        case .impressionism: return ["en": "Impressionism", "pl": "Impresjonizm", "de": "Impressionismus", "es": "Impresionismo", "fr": "Impressionnisme", "he": "אימפרסיוניזם"]
        case .postImpressionism: return ["en": "Post-Impressionism", "pl": "Postimpresjonizm", "de": "Post-Impressionismus", "es": "Posimpresionismo", "fr": "Postimpressionnisme", "he": "פוסט-אימפרסיוניזם"]
        case .expressionism: return ["en": "Expressionism", "pl": "Ekspresjonizm", "de": "Expressionismus", "es": "Expresionismo", "fr": "Expressionnisme", "he": "אקספרסיוניזם"]
        case .artNouveau: return ["en": "Art Nouveau", "pl": "Secesja (Art Nouveau)", "de": "Jugendstil", "es": "Modernismo (Art Nouveau)", "fr": "Art nouveau", "he": "אר נובו"]
        case .cubism: return ["en": "Cubism", "pl": "Kubizm", "de": "Kubismus", "es": "Cubismo", "fr": "Cubisme", "he": "קוביזם"]
        case .surrealism: return ["en": "Surrealism", "pl": "Surrealizm", "de": "Surrealismus", "es": "Surrealismo", "fr": "Surréalisme", "he": "סוריאליזם"]
        case .popArt: return ["en": "Pop Art", "pl": "Pop-art", "de": "Pop-Art", "es": "Arte pop", "fr": "Pop art", "he": "פופ ארט"]
        case .ukiyoE: return ["en": "Ukiyo-e", "pl": "Ukiyo-e", "de": "Ukiyo-e", "es": "Ukiyo-e", "fr": "Ukiyo-e", "he": "אוקיו-אה"]
        case .modernism: return ["en": "Modernism", "pl": "Modernizm", "de": "Moderne", "es": "Modernismo", "fr": "Modernisme", "he": "מודרניזם"]
        }
    }
}

enum CultureChallenge: Equatable {
    case byMedium(CultureMedium)
    case byEra(CultureEra)
    case byMovement(ArtMovement)

    var titles: [String: String] {
        switch self {
        case .byMedium(let medium): return medium.names
        case .byEra(let era): return era.names
        case .byMovement(let movement): return movement.names
        }
    }

    func matches(_ item: CultureItem) -> Bool? {
        switch self {
        case .byMedium(let medium):
            return item.medium == medium
        case .byEra(let era):
            if item.eraAmbiguous { return nil }
            return item.era == era
        case .byMovement(let movement):
            guard item.medium == .visualArt else { return false }
            return item.movement == movement
        }
    }
}

struct CultureItem {
    let key: String
    let titles: [String: String]
    let creator: [String: String]
    let hasNamedCreator: Bool
    let yearLabel: String
    let medium: CultureMedium
    let era: CultureEra
    let eraAmbiguous: Bool
    let movement: ArtMovement?
    let fact: [String: String]
    let levels: Set<GameLevel>
}

extension QuestionGenerator {

    var allCultureItems: [CultureItem] {
        Self.cultureStorage
    }

    func cultureByKey(_ key: String) -> CultureItem? {
        Self.cultureStorage.first { $0.key == key }
    }

    func culturePool(for level: GameLevel) -> [CultureItem] {
        Self.cultureStorage.filter { $0.levels.contains(level) }
    }

    func localizedCultureTitle(for item: CultureItem) -> String {
        let lang = currentPreferredLanguageCode()
        return item.titles[lang] ?? item.titles["en"] ?? item.key
    }

    func localizedCultureCreator(for item: CultureItem) -> String {
        let lang = currentPreferredLanguageCode()
        return item.creator[lang] ?? item.creator["en"] ?? ""
    }

    func localizedCultureMedium(for medium: CultureMedium) -> String {
        let lang = currentPreferredLanguageCode()
        return medium.names[lang] ?? medium.names["en"] ?? medium.rawValue.capitalized
    }

    func localizedCultureEra(for era: CultureEra) -> String {
        let lang = currentPreferredLanguageCode()
        return era.names[lang] ?? era.names["en"] ?? era.rawValue.capitalized
    }

    func localizedArtMovement(for movement: ArtMovement) -> String {
        let lang = currentPreferredLanguageCode()
        return movement.names[lang] ?? movement.names["en"] ?? movement.rawValue.capitalized
    }

    func localizedCultureFact(for item: CultureItem) -> String {
        let lang = currentPreferredLanguageCode()
        return item.fact[lang] ?? item.fact["en"] ?? ""
    }

    func localizedCultureChallenge(for challenge: CultureChallenge) -> String {
        let lang = currentPreferredLanguageCode()
        return challenge.titles[lang] ?? challenge.titles["en"] ?? ""
    }

    func cultureChallenge(matchingLocalizedTitle title: String) -> CultureChallenge? {
        let all: [CultureChallenge] =
            CultureMedium.allCases.map { .byMedium($0) } +
            CultureEra.allCases.map { .byEra($0) } +
            ArtMovement.allCases.map { .byMovement($0) }
        let lower = title.lowercased()
        return all.first { localizedCultureChallenge(for: $0).lowercased() == lower }
    }

    func localizedCultureDetails(for item: CultureItem) -> [String] {
        let creatorFmt = NSLocalizedString("cult_detail_creator", comment: "Creator: %@")
        let eraFmt = NSLocalizedString("cult_detail_era", comment: "Era: %@")
        let factFmt = NSLocalizedString("cult_detail_fact", comment: "Note: %@")
        var details = [
            String(format: creatorFmt, localizedCultureCreator(for: item)),
            String(format: eraFmt, "\(localizedCultureEra(for: item.era)) • \(item.yearLabel)")
        ]
        if let movement = item.movement {
            let mvFmt = NSLocalizedString("cult_detail_movement", comment: "Movement: %@")
            details.append(String(format: mvFmt, localizedArtMovement(for: movement)))
        }
        details.append(String(format: factFmt, localizedCultureFact(for: item)))
        return details
    }

    private static func cLoc(_ en: String, _ pl: String, _ de: String, _ es: String, _ fr: String, _ he: String) -> [String: String] {
        ["en": en, "pl": pl, "de": de, "es": es, "fr": fr, "he": he]
    }

    private static func cAll(_ value: String) -> [String: String] {
        ["en": value, "pl": value, "de": value, "es": value, "fr": value, "he": value]
    }

    private static func cult(
        _ slug: String,
        _ levels: Set<GameLevel>,
        _ medium: CultureMedium,
        _ era: CultureEra,
        _ year: String,
        named: Bool = true,
        eraAmbiguous: Bool = false,
        movement: ArtMovement? = nil,
        titles: [String: String],
        creator: [String: String],
        fact: [String: String]
    ) -> CultureItem {
        CultureItem(
            key: "cult_\(slug)",
            titles: titles,
            creator: creator,
            hasNamedCreator: named,
            yearLabel: year,
            medium: medium,
            era: era,
            eraAmbiguous: eraAmbiguous,
            movement: movement,
            fact: fact,
            levels: levels
        )
    }

    static let cultureStorage: [CultureItem] = [
        // MARK: - Beginner (20 new; b17..b20 overlap +Easy)
        cult("mona_lisa", [.beginner], .visualArt, .renaissance, "1503", movement: .renaissance,
             titles: cLoc("Mona Lisa", "Mona Lisa", "Mona Lisa", "La Gioconda", "La Joconde", "מונה ליזה"),
             creator: cAll("Leonardo da Vinci"),
             fact: cLoc("Painted on poplar wood and famous for her enigmatic smile.", "Namalowana na desce topolowej, słynie z zagadkowego uśmiechu.", "Auf Pappelholz gemalt, berühmt für ihr rätselhaftes Lächeln.", "Pintada sobre madera de álamo, célebre por su enigmática sonrisa.", "Peinte sur bois de peuplier, célèbre pour son sourire énigmatique.", "צוירה על לוח צפצפה ונודעה בחיוכה החידתי.")),
        cult("starry_night", [.beginner], .visualArt, .impressionistAge, "1889", movement: .postImpressionism,
             titles: cLoc("The Starry Night", "Gwiaździsta noc", "Sternennacht", "La noche estrellada", "La Nuit étoilée", "ליל כוכבים"),
             creator: cAll("Vincent van Gogh"),
             fact: cLoc("Painted from memory of the swirling night sky in Saint-Rémy.", "Namalowany w Saint-Rémy z wirującym nocnym niebem.", "In Saint-Rémy mit wirbelndem Nachthimmel gemalt.", "Pintada en Saint-Rémy con un cielo nocturno en espiral.", "Peinte à Saint-Rémy avec un ciel nocturne tourbillonnant.", "צויר בסן-רמי עם שמי לילה מתערבלים.")),
        cult("the_scream", [.beginner], .visualArt, .impressionistAge, "1893", movement: .expressionism,
             titles: cLoc("The Scream", "Krzyk", "Der Schrei", "El grito", "Le Cri", "הצעקה"),
             creator: cAll("Edvard Munch"),
             fact: cLoc("Inspired by a fiery blood-red sunset over Oslo fjord.", "Zainspirowany krwistoczerwonym zachodem słońca nad fiordem Oslo.", "Inspiriert von einem blutroten Sonnenuntergang über Oslo.", "Inspirado en un atardecer rojo intenso sobre Oslo.", "Inspiré par un coucher de soleil rouge sang sur Oslo.", "נוצר בהשראת שקיעה אדומה לוהטת מעל פיורד אוסלו.")),
        cult("last_supper", [.beginner], .visualArt, .renaissance, "1498", movement: .renaissance,
             titles: cLoc("The Last Supper", "Ostatnia Wieczerza", "Das Abendmahl", "La Última Cena", "La Cène", "הסעודה האחרונה"),
             creator: cAll("Leonardo da Vinci"),
             fact: cLoc("Monumental mural painted inside Milan's convent of Santa Maria delle Grazie.", "Monumentalny fresk w mediolańskim klasztorze Santa Maria delle Grazie.", "Monumentales Wandbild im Kloster Santa Maria delle Grazie in Mailand.", "Mural monumental pintado en un convento de Milán.", "Fresque monumentale peinte dans un couvent de Milan.", "ציור קיר מונומנטלי במנזר במילאנו.")),
        cult("david", [.beginner], .visualArt, .renaissance, "1504", movement: .renaissance,
             titles: cLoc("David (Sculpture)", "Dawid (rzeźba)", "David (Skulptur)", "David (escultura)", "David (sculpture)", "דוד (פסל)"),
             creator: cLoc("Michelangelo", "Michał Anioł", "Michelangelo", "Miguel Ángel", "Michel-Ange", "מיכלאנג'לו"),
             fact: cLoc("5.17-meter marble statue carved from a single discarded block.", "5-metrowy posąg wykuty z jednego odrzuconego bloku marmuru.", "5,17 m hohe Marmorstatue aus einem einzigen Block.", "Estatua de mármol de 5,17 m esculpida en un solo bloque.", "Statue en marbre de 5,17 m taillée dans un seul bloc.", "פסל שיש בגובה 5.17 מטר שנחצב מגוש אבן יחיד.")),
        cult("pearl_earring", [.beginner], .visualArt, .baroqueClassical, "1665", movement: .baroque,
             titles: cLoc("Girl with a Pearl Earring", "Dziewczyna z perłą", "Das Mädchen mit dem Perlenohrgehänge", "La joven de la perla", "La Jeune Fille à la perle", "נערה עם עגיל פנינה"),
             creator: cAll("Johannes Vermeer"),
             fact: cLoc("A Dutch Golden Age tronie lit softly against a dark backdrop.", "Arcydzieło złotego wieku malarstwa holenderskiego.", "Meisterwerk des Goldenen Zeitalters der Niederlande.", "Obra maestra del Siglo de Oro neerlandés.", "Chef-d'œuvre de l'âge d'or de la peinture hollandaise.", "יצירת מופת מתור הזהב ההולנדי.")),
        cult("romeo_juliet", [.beginner], .literature, .renaissance, "1597",
             titles: cLoc("Romeo and Juliet", "Romeo i Julia", "Romeo und Julia", "Romeo y Julieta", "Roméo et Juliette", "רומיאו ויוליה"),
             creator: cAll("William Shakespeare"),
             fact: cLoc("Tragic tale of two young lovers from rival families in Verona.", "Tragedia dwojga zakochanych ze zwaśnionych rodów z Werony.", "Tragödie zweier Liebender aus verfeindeten Familien in Verona.", "Tragedia de dos jóvenes de familias rivales en Verona.", "Tragédie de deux jeunes amants de familles rivales à Vérone.", "טרגדיה על שני אוהבים ממשפחות יריבות בוורונה.")),
        cult("hamlet", [.beginner], .literature, .renaissance, "1603",
             titles: cLoc("Hamlet", "Hamlet", "Hamlet", "Hamlet", "Hamlet", "המלט"),
             creator: cAll("William Shakespeare"),
             fact: cLoc("Shakespeare's longest play, featuring the line 'To be, or not to be'.", "Najdłuższy dramat Szekspira ze słynnym pytaniem o sens istnienia.", "Shakespeares längstes Stück mit dem berühmten Monolog.", "La obra más larga de Shakespeare, célebre por su monólogo.", "La plus longue pièce de Shakespeare, célèbre pour son monologue.", "המחזה הארוך של שייקספיר עם המונולוג המפורסם.")),
        cult("don_quixote", [.beginner], .literature, .renaissance, "1605", eraAmbiguous: true,
             titles: cLoc("Don Quixote", "Don Kichot", "Don Quijote", "Don Quijote de la Mancha", "Don Quichotte", "דון קישוט"),
             creator: cAll("Miguel de Cervantes"),
             fact: cLoc("Widely hailed as the first modern European novel.", "Uznawany za pierwszą nowoczesną powieść europejską.", "Gilt als erster moderner Roman der europäischen Literatur.", "Considerada la primera novela europea moderna.", "Considéré comme le premier roman européen moderne.", "נחשב לרומן האירופי המודרני הראשון.")),
        cult("alice_wonderland", [.beginner], .literature, .romanticAge, "1865",
             titles: cLoc("Alice in Wonderland", "Alicja w Krainie Czarów", "Alice im Wunderland", "Alicia en el país de las maravillas", "Alice au pays des merveilles", "הרפתקאות אליס בארץ הפלאות"),
             creator: cAll("Lewis Carroll"),
             fact: cLoc("Whimsical fantasy written by an Oxford mathematics lecturer.", "Baśniowa powieść napisana przez wykładowcę matematyki w Oksfordzie.", "Fantasievolles Werk eines Oxforder Mathematikdozenten.", "Fantasía creada por un profesor de matemáticas de Oxford.", "Récit fantastique écrit par un mathématicien d'Oxford.", "סיפור פנטזיה שנכתב בידי מרצה למתמטיקה מאוקספורד.")),
        cult("frankenstein", [.beginner], .literature, .romanticAge, "1818",
             titles: cLoc("Frankenstein", "Frankenstein", "Frankenstein", "Frankenstein", "Frankenstein", "פרנקנשטיין"),
             creator: cAll("Mary Shelley"),
             fact: cLoc("Born from a ghost-story contest at Lake Geneva when Shelley was 18.", "Powstał podczas konkursu na opowieść grozy nad Jeziorem Genewskim.", "Entstand bei einem Gruselgeschichten-Wettbewerb am Genfersee.", "Nació en un reto de historias de terror en Ginebra.", "Né d'un concours d'histoires de fantômes près de Genève.", "נולד בתחרות סיפורי אימה באגם ז'נבה כששלי הייתה בת 18.")),
        cult("pride_prejudice", [.beginner], .literature, .romanticAge, "1813",
             titles: cLoc("Pride and Prejudice", "Duma i uprzedzenie", "Stolz und Vorurteil", "Orgullo y prejuicio", "Orgueil et Préjugés", "גאווה ודעה קדומה"),
             creator: cAll("Jane Austen"),
             fact: cLoc("Beloved Regency comedy of manners starring Elizabeth Bennet and Mr. Darcy.", "Klasyczna powieść obyczajowa o Elizabeth Bennet i panu Darcym.", "Gesellschaftsroman um Elizabeth Bennet und Mr. Darcy.", "Novela clásica protagonizada por Elizabeth Bennet y Darcy.", "Roman de mœurs mettant en scène Elizabeth Bennet et Darcy.", "רומן אהוב בכיכובם של אליזבת בנט ומר דארסי.")),
        cult("odyssey", [.beginner], .literature, .ancientMedieval, "c. 700 BCE",
             titles: cLoc("The Odyssey", "Odyseja", "Odyssee", "La Odisea", "L'Odyssée", "האודיסיאה"),
             creator: cLoc("Homer", "Homer", "Homer", "Homero", "Homère", "הומרוס"),
             fact: cLoc("Epic poem following Odysseus's ten-year voyage home from Troy.", "Epos opisujący dziesięcioletni powrót Odyseusza spod Troi.", "Epos über die zehnjährige Heimfahrt des Odysseus.", "Poema épico sobre el regreso de Odiseo tras Troya.", "Épopée racontant le retour d'Ulysse après Troie.", "אפוס המתאר את מסעו הארוך של אודיסאוס הביתה מטרויה.")),
        cult("little_prince", [.beginner], .literature, .modernAge, "1943",
             titles: cLoc("The Little Prince", "Mały Książę", "Der kleine Prinz", "El principito", "Le Petit Prince", "הנסיך הקטן"),
             creator: cAll("Antoine de Saint-Exupéry"),
             fact: cLoc("Philosophical novella translated into hundreds of languages worldwide.", "Filozoficzna powiastka przetłumaczona na setki języków świata.", "Philosophische Erzählung, in hunderte Sprachen übersetzt.", "Novela filosófica traducida a cientos de idiomas.", "Conte philosophique traduit dans des centaines de langues.", "סיפור פילוסופי שתורגם למאות שפות ברחבי העולם.")),
        cult("symphony_9", [.beginner], .classicalMusic, .romanticAge, "1824",
             titles: cLoc("Symphony No. 9", "IX Symfonia d-moll", "9. Sinfonie", "Sinfonía n.º 9", "Symphonie n° 9", "הסימפוניה התשיעית"),
             creator: cAll("Ludwig van Beethoven"),
             fact: cLoc("Famous finale sets Friedrich Schiller's 'Ode to Joy' for chorus.", "Słynny finał zawiera chóralną 'Odę do radości' Schillera.", "Das berühmte Finale vertont Schillers „Ode an die Freude“.", "Su célebre final incluye la 'Oda a la alegría'.", "Son final célèbre met en musique l'« Ode à la joie ».", "הפרק האחרון כולל את 'האודה לשמחה' של שילר.")),
        cult("four_seasons", [.beginner], .classicalMusic, .baroqueClassical, "1725",
             titles: cLoc("The Four Seasons", "Cztery pory roku", "Die vier Jahreszeiten", "Las cuatro estaciones", "Les Quatre Saisons", "ארבע העונות"),
             creator: cAll("Antonio Vivaldi"),
             fact: cLoc("Group of four violin concertos illustrating spring, summer, autumn, and winter.", "Cykl czterech koncertów skrzypcowych opisujących pory roku.", "Vier Violinkonzerte, die musikalisch die Jahreszeiten malen.", "Cuatro conciertos para violín dedicados a las estaciones.", "Quatre concertos pour violon illustrant les saisons.", "מחזור של ארבעה קונצ'רטי לכינור המתארים את עונות השנה.")),
        // Overlap b17..b20 into Easy
        cult("persistence_memory", [.beginner, .easy], .visualArt, .modernAge, "1931", movement: .surrealism,
             titles: cLoc("The Persistence of Memory", "Trwałość pamięci", "Die Beständigkeit der Erinnerung", "La persistencia de la memoria", "La Persistance de la mémoire", "התמדת הזיכרון"),
             creator: cAll("Salvador Dalí"),
             fact: cLoc("Iconic surrealist painting featuring soft melting pocket watches.", "Surrealistyczny obraz słynący z miękkich, topniejących zegarków.", "Surrealistisches Gemälde mit weichen, schmelzenden Uhren.", "Lienzo surrealista famoso por sus relojes blandos.", "Toile surréaliste célèbre pour ses montres molles.", "ציור סוריאליסטי אייקוני עם שעונים נמסים.")),
        cult("nineteen_eighty_four", [.beginner, .easy], .literature, .modernAge, "1949",
             titles: cLoc("1984", "Rok 1984", "1984", "1984", "1984", "1984"),
             creator: cAll("George Orwell"),
             fact: cLoc("Dystopian novel warning against surveillance, censorship, and Big Brother.", "Antyutopijna powieść ostrzegająca przed totalitaryzmem i Wielkim Bratem.", "Dystopischer Roman über Überwachung und den Großen Bruder.", "Novela distópica sobre vigilancia y el Gran Hermano.", "Roman dystopique dénonçant la surveillance de masse.", "רומן דיסטופי המזהיר מפני פיקוח טוטליטרי והאח הגדול.")),
        cult("swan_lake", [.beginner, .easy], .classicalMusic, .impressionistAge, "1877", eraAmbiguous: true,
             titles: cLoc("Swan Lake", "Jezioro łabędzie", "Schwanensee", "El lago de los cisnes", "Le Lac des cygnes", "אגם הברבורים"),
             creator: cLoc("Pyotr Ilyich Tchaikovsky", "Piotr Czajkowski", "Pjotr Tschaikowski", "Piotr Chaikovski", "Piotr Tchaïkovski", "פיוטר צ'ייקובסקי"),
             fact: cLoc("Classic ballet telling the tale of Princess Odette turned into a swan.", "Klasyczny balet o księżniczce Odetcie zaklętej w łabędzia.", "Berühmtes Ballett über die verzauberte Prinzessin Odette.", "Ballet clásico sobre la princesa Odette convertida en cisne.", "Ballet classique sur la princesse Odette changée en cygne.", "בלט קלאסי על הנסיכה אודט שהפכה לברבור.")),
        cult("nachtmusik", [.beginner, .easy], .classicalMusic, .baroqueClassical, "1787",
             titles: cLoc("Eine kleine Nachtmusik", "Mała nocna muzyka", "Eine kleine Nachtmusik", "Pequeña serenata nocturna", "Petite musique de nuit", "מוזיקת לילה זעירה"),
             creator: cAll("Wolfgang Amadeus Mozart"),
             fact: cLoc("Bright Viennese serenade written for strings in G major.", "Pogodna wiedeńska serenada napisana na zespół smyczkowy.", "Bekannte Wiener Serenade für Streicher in G-Dur.", "Alegre serenata vienesa escrita para cuerdas.", "Célèbre sérénade viennoise composée pour cordes.", "סרנדה וינאית עליזה שנכתבה להרכב מיתרים.")),

        // MARK: - Easy (16 new; e13..e16 overlap +Medium)
        cult("birth_venus", [.easy], .visualArt, .renaissance, "1485", movement: .renaissance,
             titles: cLoc("The Birth of Venus", "Narodziny Wenus", "Die Geburt der Venus", "El nacimiento de Venus", "La Naissance de Vénus", "הולדת ונוס"),
             creator: cAll("Sandro Botticelli"),
             fact: cLoc("Shows the Roman goddess arriving ashore on a giant scallop shell.", "Przedstawia boginię Wenus płynącą do brzegu na muszli.", "Zeigt die Göttin Venus auf einer großen Muschelschale.", "Muestra a la diosa llegando a la costa en una concha.", "Montre la déesse arrivant sur une grande coquille.", "מציג את אלת האהבה מגיעה אל החוף על גבי צדף ענק.")),
        cult("sistine_chapel", [.easy], .visualArt, .renaissance, "1512", movement: .renaissance,
             titles: cLoc("Sistine Chapel Ceiling", "Sklepienie Kaplicy Sykstyńskiej", "Decke der Sixtinischen Kapelle", "Bóveda de la Capilla Sixtina", "Plafond de la chapelle Sixtine", "תקרת הקפלה הסיסטינית"),
             creator: cLoc("Michelangelo", "Michał Anioł", "Michelangelo", "Miguel Ángel", "Michel-Ange", "מיכלאנג'לו"),
             fact: cLoc("High Renaissance fresco cycle featuring 'The Creation of Adam'.", "Cykl fresków ze słynną sceną 'Stworzenia Adama'.", "Freskenzyklus mit der berühmten Szene „Die Erschaffung Adams“.", "Ciclo de frescos que incluye 'La creación de Adán'.", "Cycle de fresques comprenant « La Création d'Adam ».", "מחזור פרסקאות הכולל את 'בריאת אדם'.")),
        cult("water_lilies", [.easy], .visualArt, .impressionistAge, "1916", movement: .impressionism,
             titles: cLoc("Water Lilies", "Nenufary", "Seerosen", "Nenúfares", "Les Nymphéas", "חבצלות המים"),
             creator: cAll("Claude Monet"),
             fact: cLoc("Series of roughly 250 oil paintings of Monet's garden pond at Giverny.", "Cykl ok. 250 obrazów stawu w ogrodzie Moneta w Giverny.", "Serie aus rund 250 Gemälden von Monets Teich in Giverny.", "Serie de unas 250 pinturas del estanque en Giverny.", "Série d'environ 250 toiles du bassin de Giverny.", "סדרה של כ-250 ציורים מבריכת הגן של מונה בז'יברני.")),
        cult("guernica", [.easy], .visualArt, .modernAge, "1937", movement: .cubism,
             titles: cLoc("Guernica", "Guernica", "Guernica", "Guernica", "Guernica", "גרניקה"),
             creator: cAll("Pablo Picasso"),
             fact: cLoc("Powerful monochrome anti-war mural painted after the 1937 bombing.", "Czarno-biały protest przeciw wojnie namalowany po bombardowaniu miasta.", "Ausdrucksstarkes Antikriegsbild in Grau- und Schwarztönen.", "Mural antibélico pintado tras el bombardeo de 1937.", "Fresque antiguerre peinte après le bombardement de 1937.", "ציור קיר שחור-לבן נגד מלחמה שצויר לאחר ההפצצה ב-1937.")),
        cult("sunflowers", [.easy], .visualArt, .impressionistAge, "1888", movement: .postImpressionism,
             titles: cLoc("Sunflowers", "Słoneczniki", "Sonnenblumen", "Los girasoles", "Les Tournesols", "חמניות"),
             creator: cAll("Vincent van Gogh"),
             fact: cLoc("Vibrant still-life series painted in Arles to decorate Gauguin's room.", "Słoneczna martwa natura namalowana w Arles na przyjazd Gauguina.", "Leuchtende Stillleben-Serie aus Arles.", "Serie vibrante pintada en Arlés para la visita de Gauguin.", "Série lumineuse peinte à Arles pour Gauguin.", "סדרת טבע דומם עזת צבעים שצוירה בארל.")),
        cult("great_wave", [.easy], .visualArt, .romanticAge, "1831", eraAmbiguous: true, movement: .ukiyoE,
             titles: cLoc("The Great Wave", "Wielka fala w Kanagawie", "Die große Welle vor Kanagawa", "La gran ola de Kanagawa", "La Grande Vague de Kanagawa", "הגל הגדול בקנאגאווה"),
             creator: cAll("Katsushika Hokusai"),
             fact: cLoc("Woodblock print framing Mount Fuji beneath a towering curling wave.", "Drzeworyt przedstawiający górę Fudżi pod potężną falą.", "Holzschnitt mit dem Berg Fuji unter einer riesigen Welle.", "Estampa japonesa con el monte Fuji tras una ola gigante.", "Estampe montrant le mont Fuji sous une vague géante.", "הדפס עץ המציג את הר פוג'י מתחת לגל ענק.")),
        cult("macbeth", [.easy], .literature, .renaissance, "1606", eraAmbiguous: true,
             titles: cLoc("Macbeth", "Makbet", "Macbeth", "Macbeth", "Macbeth", "מקבת'"),
             creator: cAll("William Shakespeare"),
             fact: cLoc("Dark tragedy of ambition sparked by three witches' prophecy.", "Tragedia o żądzy władzy wywołanej przepowiednią trzech wiedźm.", "Tragödie über Ehrgeiz, ausgelöst durch drei Hexen.", "Tragedia de ambición desatada por tres brujas.", "Tragédie sur l'ambition attisée par trois sorcières.", "טרגדיה אפלה על שאפתנות בעקבות נבואת שלוש המכשפות.")),
        cult("iliad", [.easy], .literature, .ancientMedieval, "c. 750 BCE",
             titles: cLoc("The Iliad", "Iliada", "Ilias", "La Ilíada", "L'Iliade", "האיליאדה"),
             creator: cLoc("Homer", "Homer", "Homer", "Homero", "Homère", "הומרוס"),
             fact: cLoc("Ancient Greek epic recounting Achilles' wrath during the Trojan War.", "Starożytny epos o gniewie Achillesa w trakcie wojny trojańskiej.", "Antikes Epos über den Zorn des Achill vor Troja.", "Epopeya griega sobre la cólera de Aquiles en Troya.", "Épopée grecque sur la colère d'Achille devant Troie.", "אפוס יווני עתיק על זעם אכילס במלחמת טרויה.")),
        cult("christmas_carol", [.easy], .literature, .romanticAge, "1843",
             titles: cLoc("A Christmas Carol", "Opowieść wigilijna", "Eine Weihnachtsgeschichte", "Cuento de Navidad", "Un chant de Noël", "מזמור חג המולד"),
             creator: cAll("Charles Dickens"),
             fact: cLoc("Redemption story of Ebenezer Scrooge visited by three Christmas spirits.", "Opowieść o przemianie skąpca Scrooga odwiedzonego przez duchy.", "Erzählung über den Geizhals Scrooge und drei Geister.", "Historia de redención de Scrooge visitado por tres espíritus.", "Histoire de rédemption de Scrooge visité par trois esprits.", "סיפור גאולתו של סקרוג' לאחר ביקור שלוש רוחות.")),
        cult("les_miserables", [.easy], .literature, .romanticAge, "1862",
             titles: cLoc("Les Misérables", "Nędznicy", "Die Elenden", "Los miserables", "Les Misérables", "עלובי החיים"),
             creator: cAll("Victor Hugo"),
             fact: cLoc("Sweeping French novel following Jean Valjean's pursuit of justice.", "Panorama XIX-wiecznej Francji skupiona wokół Jeana Valjeana.", "Monumentaler Gesellschaftsroman um Jean Valjean.", "Gran novela francesa centrada en Jean Valjean.", "Vaste fresque sociale française autour de Jean Valjean.", "רומן חברתי צרפתי ענק העוקב אחר ז'אן ולז'אן.")),
        cult("moby_dick", [.easy], .literature, .romanticAge, "1851",
             titles: cLoc("Moby-Dick", "Moby Dick", "Moby-Dick", "Moby-Dick", "Moby-Dick", "מובי דיק"),
             creator: cAll("Herman Melville"),
             fact: cLoc("Sea epic of Captain Ahab's obsessive chase after a white sperm whale.", "Opowieść o obsesyjnym pościgu kapitana Ahaba za białym wielorybem.", "Seeepos um Kapitän Ahabs Jagd auf den weißen Wal.", "Epopeya marina sobre la obsesión del capitán Ahab.", "Épopée maritime sur la traque acharnée du capitaine Achab.", "סיפור מרדפו האובססיבי של קפטן אחאב אחר הלווייתן הלבן.")),
        cult("dracula", [.easy], .literature, .impressionistAge, "1897",
             titles: cLoc("Dracula", "Drakula", "Dracula", "Drácula", "Dracula", "דרקולה"),
             creator: cAll("Bram Stoker"),
             fact: cLoc("Gothic epistolary novel that shaped modern vampire mythology.", "Gotycka powieść w listach, która stworzyła współczesny mit wampira.", "Schauerroman in Briefform, Vorbild moderner Vampirgeschichten.", "Novela gótica epistolar clave en el mito del vampiro.", "Roman gothique épistolaire fondateur du mythe du vampire.", "רומן גותי במכתבים שעיצב את מיתוס הערפד המודרני.")),
        // Overlap e13..e16 into Medium
        cult("the_hobbit", [.easy, .medium], .literature, .modernAge, "1937",
             titles: cLoc("The Hobbit", "Hobbit", "Der Hobbit", "El hobbit", "Le Hobbit", "ההוביט"),
             creator: cAll("J. R. R. Tolkien"),
             fact: cLoc("Adventure prequel introducing Bilbo Baggins and the One Ring.", "Przygoda Bilbo Bagginsa poprzedzająca 'Władcę Pierścieni'.", "Abenteuer um Bilbo Beutlin als Vorgeschichte des Herrn der Ringe.", "Aventura de Bilbo Bolsón previa a El Señor de los Anillos.", "Aventure de Bilbon Sacquet avant Le Seigneur des anneaux.", "הרפתקתו של בילבו באגינס הקודמת ל'שר הטבעות'.")),
        cult("nutcracker", [.easy, .medium], .classicalMusic, .impressionistAge, "1892", eraAmbiguous: true,
             titles: cLoc("The Nutcracker", "Dziadek do orzechów", "Der Nussknacker", "El cascanueces", "Casse-Noisette", "מפצח האגוזים"),
             creator: cLoc("Pyotr Ilyich Tchaikovsky", "Piotr Czajkowski", "Pjotr Tschaikowski", "Piotr Chaikovski", "Piotr Tchaïkovski", "פיוטר צ'ייקובסקי"),
             fact: cLoc("Holiday ballet famous for the shimmering celesta in Sugar Plum Fairy.", "Świąteczny balet słynący z delikatnego brzmienia czelesty.", "Weihnachtsballett mit der berühmten Zuckerfee-Melodie.", "Ballet navideño célebre por el sonido de la celesta.", "Ballet féerique célèbre pour la danse de la Fée Dragée.", "בלט חגיגי הידוע בצלילי הצ'לסטה הקסומים.")),
        cult("magic_flute", [.easy, .medium], .classicalMusic, .baroqueClassical, "1791",
             titles: cLoc("The Magic Flute", "Czarodziejski flet", "Die Zauberflöte", "La flauta mágica", "La Flûte enchantée", "חליל הקסם"),
             creator: cAll("Wolfgang Amadeus Mozart"),
             fact: cLoc("Fairy-tale opera famed for the Queen of the Night's soaring aria.", "Opera baśniowa słynąca z wirtuozowskiej arii Królowej Nocy.", "Märchenoper mit der berühmten Arie der Königin der Nacht.", "Ópera célebre por el aria de la Reina de la Noche.", "Opéra célèbre pour l'air de la Reine de la nuit.", "אופרה אגדית הידועה באריה של מלכת הלילה.")),
        cult("carmen", [.easy, .medium], .classicalMusic, .impressionistAge, "1875", eraAmbiguous: true,
             titles: cLoc("Carmen", "Carmen", "Carmen", "Carmen", "Carmen", "כרמן"),
             creator: cAll("Georges Bizet"),
             fact: cLoc("Fiery French opera set in Seville featuring the famous Habanera.", "Ognista francuska opera z Sewilli ze słynną Habanerą.", "Leidenschaftliche Oper aus Sevilla mit der berühmten Habanera.", "Apasionada ópera francesa ambientada en Sevilla.", "Opéra passionné se déroulant à Séville.", "אופרה צרפתית סוערת המתרחשת בסביליה.")),

        // MARK: - Medium (16 new; m13..m16 overlap +Hard)
        cult("impression_sunrise", [.medium], .visualArt, .impressionistAge, "1872", movement: .impressionism,
             titles: cLoc("Impression, Sunrise", "Impresja, wschód słońca", "Impression, Sonnenaufgang", "Impresión, sol naciente", "Impression, soleil levant", "התרשמות, זריחה"),
             creator: cAll("Claude Monet"),
             fact: cLoc("Harbor painting of Le Havre that gave Impressionism its name.", "Pejzaż portu w Hawrze, który dał nazwę impresjonizmowi.", "Hafenbild von Le Havre, Namensgeber des Impressionismus.", "Pintura del puerto de Le Havre que bautizó el movimiento.", "Toile du Havre qui donna son nom à l'impressionnisme.", "ציור נמל לה האבר שהעניק לאימפרסיוניזם את שמו.")),
        cult("night_watch", [.medium], .visualArt, .baroqueClassical, "1642", movement: .baroque,
             titles: cLoc("The Night Watch", "Straż nocna", "Die Nachtwache", "La ronda de noche", "La Ronde de nuit", "משמר הלילה"),
             creator: cAll("Rembrandt"),
             fact: cLoc("Dynamic group portrait famous for dramatic chiaroscuro lighting.", "Dynamiczny portret zbiorowy o mistrzowskiej grze światła.", "Gruppenporträt mit meisterhaftem Hell-Dunkel-Kontrast.", "Retrato colectivo célebre por su dramático claroscuro.", "Portrait collectif célèbre pour son clair-obscur dramatique.", "דיוקן קבוצתי דינמי הידוע בשימוש הדרמטי באור וצל.")),
        cult("the_kiss", [.medium], .visualArt, .impressionistAge, "1908", movement: .artNouveau,
             titles: cLoc("The Kiss", "Pocałunek", "Der Kuss", "El beso", "Le Baiser", "הנשיקה"),
             creator: cAll("Gustav Klimt"),
             fact: cLoc("Gilded oil-and-gold-leaf canvas from Vienna's Golden Phase.", "Obraz zdobiony prawdziwym złotem z okresu wiedeńskiej secesji.", "Mit echtem Blattgold verziertes Hauptwerk des Jugendstils.", "Lienzo decorado con pan de oro del modernismo vienés.", "Toile ornée de feuilles d'or de la Sécession viennoise.", "ציור מצופה עלי זהב מהתקופה הזהובה של קלימט.")),
        cult("american_gothic", [.medium], .visualArt, .modernAge, "1930", movement: .modernism,
             titles: cLoc("American Gothic", "Amerykański gotyk", "American Gothic", "Gótico estadounidense", "American Gothic", "גותיקה אמריקנית"),
             creator: cAll("Grant Wood"),
             fact: cLoc("Iowa farmer holding a pitchfork beside his daughter before a pointed window.", "Portret farmera z widłami i córki na tle drewnianego domu.", "Bauer mit Mistgabel vor einem neugotischen Farmhaus.", "Retrato icónico de un granjero con horca y su hija.", "Portrait d'un fermier tenant une fourche devant une maison.", "דיוקן חקלאי אוחז בקלשון לצד בתו מול בית כפרי.")),
        cult("soup_cans", [.medium], .visualArt, .modernAge, "1962", movement: .popArt,
             titles: cLoc("Campbell's Soup Cans", "Puszki zupy Campbell", "Campbell’s-Suppendosen", "Latas de sopa Campbell", "Boîtes de soupe Campbell", "פחיות המרק של קמפבל"),
             creator: cAll("Andy Warhol"),
             fact: cLoc("32 canvases depicting every mass-market flavor sold at the time.", "32 obrazy przedstawiające wszystkie smaki zupy dostępne w sklepach.", "32 Leinwände mit allen damals verkauften Suppensorten.", "32 lienzos que muestran todos los sabores comerciales.", "32 toiles montrant toutes les variétés de soupe vendues.", "32 בדים המתארים את כל טעמי המרק שנמכרו אז.")),
        cult("the_thinker", [.medium], .visualArt, .impressionistAge, "1904", movement: nil,
             titles: cLoc("The Thinker", "Myśliciel", "Der Denker", "El pensador", "Le Penseur", "האדם החושב"),
             creator: cAll("Auguste Rodin"),
             fact: cLoc("Bronze figure originally conceived for Rodin's 'The Gates of Hell'.", "Brązowy posąg zaprojektowany pierwotnie dla 'Bram piekieł'.", "Bronzestatue, ursprünglich Teil des „Höllentors“.", "Escultura de bronce pensada para 'La puerta del infierno'.", "Sculpture en bronze conçue pour La Porte de l'Enfer.", "פסל ארד שתוכנן במקור עבור 'שערי הגיהינום'.")),
        cult("divine_comedy", [.medium], .literature, .ancientMedieval, "1320",
             titles: cLoc("The Divine Comedy", "Boska Komedia", "Göttliche Komödie", "La Divina Comedia", "La Divine Comédie", "הקומדיה האלוהית"),
             creator: cAll("Dante Alighieri"),
             fact: cLoc("Three-part poetic journey through Hell, Purgatory, and Paradise.", "Poetycka podróż przez Piekło, Czyściec i Raj.", "Dreiteilige Jenseitsreise durch Hölle, Fegefeuer und Paradies.", "Viaje poético por el Infierno, Purgatorio y Paraíso.", "Voyage poétique à travers l'Enfer, le Purgatoire et le Paradis.", "מסע שירי תלת-חלקי בגיהינום, כור המצרף וגן עדן.")),
        cult("crime_punishment", [.medium], .literature, .romanticAge, "1866",
             titles: cLoc("Crime and Punishment", "Zbrodnia i kara", "Schuld und Sühne", "Crimen y castigo", "Crime et Châtiment", "החטא ועונשו"),
             creator: cLoc("Fyodor Dostoevsky", "Fiodor Dostojewski", "Fjodor Dostojewski", "Fiódor Dostoyevski", "Fiodor Dostoïevski", "פיודור דוסטויבסקי"),
             fact: cLoc("Psychological drama of student Raskolnikov's guilt in St. Petersburg.", "Psychologiczna powieść o poczuciu winy studenta Raskolnikowa.", "Psychologischer Roman über Raskolnikows Schuld.", "Drama psicológico sobre la culpa de Raskólnikov.", "Roman psychologique sur la culpabilité de Raskolnikov.", "רומן פסיכולוגי על רגשות האשם של רסקולניקוב.")),
        cult("war_and_peace", [.medium], .literature, .romanticAge, "1869",
             titles: cLoc("War and Peace", "Wojna i pokój", "Krieg und Frieden", "Guerra y paz", "Guerre et Paix", "מלחמה ושלום"),
             creator: cLoc("Leo Tolstoy", "Lew Tołstoj", "Leo Tolstoi", "León Tolstói", "Léon Tolstoï", "לב טולסטוי"),
             fact: cLoc("Vast epic tracing aristocratic families through Napoleon's invasion.", "Monumentalna epopeja o Rosji w czasie wojen napoleońskich.", "Großepos über Adelsfamilien während Napoleons Feldzug.", "Gran novela sobre familias rusas frente a Napoleón.", "Vaste épopée suivant des familles russes face à Napoléon.", "אפוס רחב היקף על משפחות רוסיות בעת פלישת נפוליאון.")),
        cult("jane_eyre", [.medium], .literature, .romanticAge, "1847",
             titles: cLoc("Jane Eyre", "Dziwne losy Jane Eyre", "Jane Eyre", "Jane Eyre", "Jane Eyre", "ג'יין אייר"),
             creator: cAll("Charlotte Brontë"),
             fact: cLoc("Pioneering first-person tale of an independent orphaned governess.", "Historia niezależnej guwernantki poszukującej wolności i miłości.", "Entwicklungsroman einer selbstbestimmten Gouvernante.", "Relato en primera persona de una institutriz independiente.", "Récit d'une gouvernante indépendante en quête de dignité.", "סיפורה בגוף ראשון של אומנת יתומה ועצמאית.")),
        cult("great_gatsby", [.medium], .literature, .modernAge, "1925",
             titles: cLoc("The Great Gatsby", "Wielki Gatsby", "Der große Gatsby", "El gran Gatsby", "Gatsby le Magnifique", "גטסבי הגדול"),
             creator: cAll("F. Scott Fitzgerald"),
             fact: cLoc("Jazz Age portrait of wealth, illusion, and the American Dream.", "Portret epoki jazzu, bogactwa i iluzji amerykańskiego snu.", "Porträt der Jazz-Ära und des amerikanischen Traums.", "Retrato de la era del jazz y del sueño americano.", "Portrait des années folles et du rêve américain.", "דיוקן של עידן הג'אז והחלום האמריקני.")),
        cult("the_raven", [.medium], .literature, .romanticAge, "1845",
             titles: cLoc("The Raven", "Kruk", "Der Rabe", "El cuervo", "Le Corbeau", "העורב"),
             creator: cAll("Edgar Allan Poe"),
             fact: cLoc("Haunting narrative poem repeating the famous refrain 'Nevermore'.", "Mroczny poemat powtarzający słynny refren 'Nigdy więcej'.", "Düsteres Gedicht mit dem berühmten Refrain „Nimmermehr“.", "Poema sombrío famoso por su estribillo 'Nunca más'.", "Poème sombre célèbre pour son refrain « Jamais plus ».", "פואמה אפלה הידועה בפזמון 'לעולם לא עוד'.")),
        // Overlap m13..m16 into Hard
        cult("animal_farm", [.medium, .hard], .literature, .modernAge, "1945",
             titles: cLoc("Animal Farm", "Folwark zwierzęcy", "Farm der Tiere", "Rebelión en la granja", "La Ferme des animaux", "חוות החיות"),
             creator: cAll("George Orwell"),
             fact: cLoc("Political allegory where barnyard animals overthrow their human owner.", "Alegoria polityczna o zwierzętach przejmujących władzę na farmie.", "Politische Fabel über revoltierende Tiere.", "Alegoría política sobre animales que toman una granja.", "Fable politique où les animaux renversent leur fermier.", "משל פוליטי על חיות המפילות את שלטון בעליהן.")),
        cult("clair_de_lune", [.medium, .hard], .classicalMusic, .impressionistAge, "1905",
             titles: cLoc("Clair de Lune", "Światło księżyca", "Clair de Lune", "Claro de luna", "Clair de lune", "אור ירח"),
             creator: cAll("Claude Debussy"),
             fact: cLoc("Dreamy third movement from Debussy's piano suite Suite bergamasque.", "Nastrojowa miniatura fortepianowa ze suity 'Suite bergamasque'.", "Träumerisches Klavierstück aus der Suite bergamasque.", "Delicada pieza para piano de la Suite bergamasque.", "Célèbre mouvement pour piano de la Suite bergamasque.", "יצירת פסנתר חלומית מתוך הסוויטה ברגמאסק.")),
        cult("valkyries", [.medium, .hard], .classicalMusic, .romanticAge, "1856",
             titles: cLoc("Ride of the Valkyries", "Cwał Walkirii", "Walkürenritt", "Cabalgata de las valquirias", "Chevauchée des Walkyries", "דהרת הוולקירות"),
             creator: cAll("Richard Wagner"),
             fact: cLoc("Thundering orchestral motif from the opera cycle Ring of the Nibelung.", "Potężny temat orkiestrowy z cyklu operowego 'Pierścień Nibelunga'.", "Kraftvolles Motiv aus dem Opernzyklus „Der Ring des Nibelungen“.", "Enérgico tema orquestal del ciclo del anillo.", "Célèbre motif orchestral du cycle de L'Anneau.", "מוטיב תזמורתי עוצמתי ממחזור טבעת הניבלונגים.")),
        cult("nocturnes", [.medium, .hard], .classicalMusic, .romanticAge, "1832",
             titles: cLoc("Nocturnes (Op. 9)", "Nokturny op. 9", "Nocturnes (Op. 9)", "Nocturnos (Op. 9)", "Nocturnes (Op. 9)", "נוקטורנים (אופוס 9)"),
             creator: cLoc("Frédéric Chopin", "Fryderyk Chopin", "Frédéric Chopin", "Frédéric Chopin", "Frédéric Chopin", "פרדריק שופן"),
             fact: cLoc("Lyrical solo piano pieces showcasing Romantic warmth and cantabile.", "Nastrojowe miniatury fortepianowe pełne romantycznego liryzmu.", "Poetische Klavierstücke voller romantischer Melodik.", "Piezas líricas para piano llenas de emoción romántica.", "Pièces lyriques pour piano emblématiques du romantisme.", "יצירות פסנתר ליריות המבטאות רגש רומנטי.")),

        // MARK: - Hard (16 new; h13..h16 overlap +Ultimate)
        cult("school_athens", [.hard], .visualArt, .renaissance, "1511", movement: .renaissance,
             titles: cLoc("The School of Athens", "Szkoła Ateńska", "Die Schule von Athen", "La escuela de Atenas", "L'École d'Athènes", "אסכולת אתונה"),
             creator: cLoc("Raphael", "Rafael Santi", "Raffael", "Rafael Sanzio", "Raphaël", "רפאל"),
             fact: cLoc("Vatican fresco celebrating ancient thinkers like Plato and Aristotle.", "Fresk watykański ukazujący Platona, Arystotelesa i filozofów.", "Vatikan-Fresko mit Platon, Aristoteles und antiken Denkern.", "Fresco vaticano que reúne a Platón y Aristóteles.", "Fresque du Vatican réunissant Platon et Aristote.", "פרסקו בוותיקן המציג את אפלטון, אריסטו ופילוסופים עתיקים.")),
        cult("las_meninas", [.hard], .visualArt, .baroqueClassical, "1656", movement: .baroque,
             titles: cLoc("Las Meninas", "Panny dworskie", "Las Meninas", "Las Meninas", "Les Ménines", "נערות הכבוד"),
             creator: cAll("Diego Velázquez"),
             fact: cLoc("Complex Spanish court portrait cleverly featuring the painter himself.", "Złożony portret dworu hiszpańskiego z autoportretem samego malarza.", "Hofporträt mit dem Künstler selbst im Bildraum.", "Retrato cortesano español que incluye al propio pintor.", "Portrait de cour espagnole incluant le peintre lui-même.", "דיוקן חצר ספרדי שבו מופיע גם הצייר עצמו.")),
        cult("liberty_people", [.hard], .visualArt, .romanticAge, "1830", movement: .romanticism,
             titles: cLoc("Liberty Leading the People", "Wolność wiodąca lud na barykady", "Die Freiheit führt das Volk", "La libertad guiando al pueblo", "La Liberté guidant le peuple", "החירות מובילה את העם"),
             creator: cAll("Eugène Delacroix"),
             fact: cLoc("Commemorates the French July Revolution of 1830 with a tricolor flag.", "Symbol francuskiej rewolucji lipcowej z trójkolorową flagą.", "Symbol der Julirevolution von 1830 mit Trikolore.", "Evoca la Revolución de Julio de 1830 en Francia.", "Célèbre la révolution de Juillet 1830 en France.", "מציין את מהפכת יולי 1830 בצרפת עם דגל הטריקולור.")),
        cult("wanderer_fog", [.hard], .visualArt, .romanticAge, "1818", movement: .romanticism,
             titles: cLoc("Wanderer above the Sea of Fog", "Wędrowiec nad morzem mgły", "Der Wanderer über dem Nebelmeer", "El caminante sobre el mar de nubes", "Le Voyageur contemplant une mer de nuages", "הטייל מעל ים הערפילים"),
             creator: cAll("Caspar David Friedrich"),
             fact: cLoc("Icon of German Romanticism capturing awe before vast mountain mist.", "Ikona niemieckiego romantyzmu ukazująca człowieka wobec natury.", "Ikone der deutschen Romantik vor weiter Nebellandschaft.", "Icono del Romanticismo alemán ante la niebla alpina.", "Icône du romantisme allemand face à la brume alpine.", "סמל הרומנטיקה הגרמנית מול ערפילי ההרים.")),
        cult("grande_jatte", [.hard], .visualArt, .impressionistAge, "1886", movement: .postImpressionism,
             titles: cLoc("A Sunday on La Grande Jatte", "Niedzielne popołudnie na wyspie Grande Jatte", "Ein Sonntagnachmittag auf der Insel La Grande Jatte", "Tarde de domingo en La Grande Jatte", "Un dimanche après-midi à l'Île de la Grande Jatte", "יום ראשון אחר הצהריים באי לה גרנד ז'אט"),
             creator: cAll("Georges Seurat"),
             fact: cLoc("Masterwork of pointillism built from millions of tiny pure-color dots.", "Arcydzieło puentylizmu złożone z drobnych kropek czystego koloru.", "Hauptwerk des Pointillismus aus winzigen Farbpunkten.", "Obra maestra del puntillismo hecha con miles de puntos.", "Chef-d'œuvre du pointillisme composé de petits points.", "יצירת מופת של פוינטיליזם הבנויה מאינספור נקודות צבע.")),
        cult("son_of_man", [.hard], .visualArt, .modernAge, "1964", movement: .surrealism,
             titles: cLoc("The Son of Man", "Syn człowieczy", "Der Sohn des Menschen", "El hijo del hombre", "Le Fils de l'homme", "בן האדם"),
             creator: cAll("René Magritte"),
             fact: cLoc("Bowler-hatted man whose face is obscured by a hovering green apple.", "Mężczyzna w meloniku z twarzą zasłoniętą lewitującym zielonym jabłkiem.", "Mann mit Melone, dessen Gesicht ein schwebender Apfel verdeckt.", "Hombre con bombín cuyo rostro oculta una manzana verde.", "Homme au chapeau melon caché par une pomme verte.", "איש במגבעת שפניו מוסתרות בידי תפוח ירוק מרחף.")),
        cult("faust", [.hard], .literature, .romanticAge, "1808",
             titles: cLoc("Faust", "Faust", "Faust", "Fausto", "Faust", "פאוסט"),
             creator: cAll("Johann Wolfgang von Goethe"),
             fact: cLoc("Two-part German tragic play about a scholar's pact with Mephistopheles.", "Dramat o uczonym, który zawiera pakt z Mefistofelesem.", "Deutsches Drama um den Pakt mit Mephistopheles.", "Tragedia alemana sobre un pacto con Mefistófeles.", "Tragédie allemande sur le pacte avec Méphistophélès.", "מחזה גרמני על חוקר הכורת ברית עם מפיסטופלס.")),
        cult("pan_tadeusz", [.hard], .literature, .romanticAge, "1834",
             titles: cLoc("Pan Tadeusz", "Pan Tadeusz", "Herr Thaddäus", "Pan Tadeusz", "Messire Thaddée", "פאן טדאוש"),
             creator: cAll("Adam Mickiewicz"),
             fact: cLoc("Poland's national epic verse novel celebrating Soplicowo and memory.", "Polska epopeja narodowa opisująca świat dworu w Soplicowie.", "Polnisches Nationalepos rund um den Gutshof Soplicowo.", "Epopeya nacional polaca en verso ambientada en Soplicowo.", "Épopée nationale polonaise se déroulant à Soplicowo.", "האפוס הלאומי הפולני המתאר את עולמה של סופליצובו.")),
        cult("metamorphosis", [.hard], .literature, .modernAge, "1915",
             titles: cLoc("The Metamorphosis", "Przemiana", "Die Verwandlung", "La metamorfosis", "La Métamorphose", "הגלגול"),
             creator: cAll("Franz Kafka"),
             fact: cLoc("Novella opening as Gregor Samsa wakes up transformed into a giant insect.", "Opowiadanie zaczynające się przemianą Gregora Samsy w owada.", "Erzählung über Gregor Samsa, der als Insekt erwacht.", "Relato donde Gregorio Samsa despierta hecho insecto.", "Nouvelle où Gregor Samsa s'éveille changé en insecte.", "נובלה הנפתחת כשגרגור סמסא מתעורר כחרק ענק.")),
        cult("brave_new_world", [.hard], .literature, .modernAge, "1932",
             titles: cLoc("Brave New World", "Nowy wspaniały świat", "Schöne neue Welt", "Un mundo feliz", "Le Meilleur des mondes", "עולם חדש מופלא"),
             creator: cAll("Aldous Huxley"),
             fact: cLoc("Futuristic society engineered through conditioning and the drug soma.", "Dystopia o społeczeństwie kontrolowanym genetyką i somą.", "Dystopie über Konditionierung und die Droge Soma.", "Distopía basada en el condicionamiento y la droga soma.", "Dystopie fondée sur le conditionnement et le soma.", "דיסטופיה על חברה המבוקרת באמצעות התניה והסם סומה.")),
        cult("wuthering_heights", [.hard], .literature, .romanticAge, "1847",
             titles: cLoc("Wuthering Heights", "Wichrowe Wzgórza", "Sturmhöhe", "Cumbres borrascosas", "Les Hauts de Hurlevent", "אנקת גבהים"),
             creator: cAll("Emily Brontë"),
             fact: cLoc("Stormy Yorkshire moors tale of passion between Catherine and Heathcliff.", "Namiętna i mroczna historia Catherine i Heathcliffa na wrzosowiskach.", "Leidenschaftliche Tragödie um Catherine und Heathcliff.", "Apasionada tragedia entre Catherine y Heathcliff.", "Tragédie passionnée entre Catherine et Heathcliff.", "סיפור סוער על התשוקה בין קתרין והיתקליף.")),
        cult("dorian_gray", [.hard], .literature, .impressionistAge, "1890",
             titles: cLoc("The Picture of Dorian Gray", "Portret Doriana Graya", "Das Bildnis des Dorian Gray", "El retrato de Dorian Gray", "Le Portrait de Dorian Gray", "תמונתו של דוריאן גריי"),
             creator: cAll("Oscar Wilde"),
             fact: cLoc("Gothic novel where a painted portrait ages while its owner stays young.", "Gotycka powieść o portrecie, który starzeje się zamiast bohatera.", "Roman über ein Porträt, das statt seines Besitzers altert.", "Novela sobre un retrato que envejece en lugar del joven.", "Roman sur un portrait vieillissant à la place de son modèle.", "רומן גותי שבו דיוקן מזדקן במקום גיבורו.")),
        // Overlap h13..h16 into Ultimate
        cult("mockingbird", [.hard, .ultimate], .literature, .modernAge, "1960",
             titles: cLoc("To Kill a Mockingbird", "Zabić drozda", "Wer die Nachtigall stört", "Matar a un ruiseñor", "Ne tirez pas sur l'oiseau moqueur", "אל תיגע בזמיר"),
             creator: cAll("Harper Lee"),
             fact: cLoc("Pulitzer-winning classic about justice and courage told by young Scout.", "Nagrodzona Pulitzerem opowieść o sprawiedliwości widzianej oczami Scout.", "Pulitzer-Klassiker über Gerechtigkeit aus der Sicht von Scout.", "Clásico sobre justicia narrado por la pequeña Scout.", "Classique sur la justice raconté par la jeune Scout.", "קלאסיקה זוכת פוליצר על צדק מנקודת מבטה של סקאוט.")),
        cult("bolero", [.hard, .ultimate], .classicalMusic, .modernAge, "1928",
             titles: cLoc("Boléro", "Bolero", "Boléro", "Bolero", "Boléro", "בולרו"),
             creator: cAll("Maurice Ravel"),
             fact: cLoc("Hypnotic single-theme orchestral piece driven by an unbroken snare rhythm.", "Hipnotyzujący utwór oparty na nieustannym rytmie werbla.", "Hypnotisches Orchesterstück mit durchlaufender Trommel.", "Obra hipnótica guiada por un tambor incesante.", "Œuvre hypnotique portée par un rythme de caisse claire.", "יצירה תזמורתית מהפנטת עם קצב תוף בלתי פוסק.")),
        cult("brandenburg", [.hard, .ultimate], .classicalMusic, .baroqueClassical, "1721",
             titles: cLoc("Brandenburg Concertos", "Koncerty brandenburskie", "Brandenburgische Konzerte", "Conciertos de Brandeburgo", "Concertos brandebourgeois", "קונצ'רטי ברנדנבורג"),
             creator: cAll("Johann Sebastian Bach"),
             fact: cLoc("Six sparkling Baroque concertos presented to the Margrave of Brandenburg.", "Sześć barokowych koncertów dedykowanych margrabiemu Brandenburgii.", "Sechs Barockkonzerte für den Markgrafen von Brandenburg.", "Seis conciertos barrocos dedicados al margrave.", "Six concertos baroques dédiés au margrave de Brandebourg.", "שישה קונצ'רטי בארוקיים שהוקדשו למרגרף מברנדנבורג.")),
        cult("messiah", [.hard, .ultimate], .classicalMusic, .baroqueClassical, "1741",
             titles: cLoc("Messiah (Oratorio)", "Mesjasz (oratorium)", "Messias (Oratorium)", "El Mesías (oratorio)", "Le Messie (oratorio)", "המשיח (אורטוריה)"),
             creator: cLoc("George Frideric Handel", "Georg Friedrich Händel", "Georg Friedrich Händel", "Georg Friedrich Händel", "Georg Friedrich Haendel", "גאורג פרידריך הנדל"),
             fact: cLoc("Composed in just 24 days, culminating in the soaring 'Hallelujah' chorus.", "Napisany w zaledwie 24 dni; słynie z potężnego chóru 'Alleluja'.", "In nur 24 Tagen komponiert, berühmt für den „Halleluja“-Chor.", "Compuesto en 24 días, célebre por su coro 'Aleluya'.", "Composé en 24 jours, célèbre pour son chœur « Alléluia ».", "הולחן ב-24 ימים בלבד ומפורסם במקהלת 'הללויה'.")),

        // MARK: - Ultimate (16 new; u13..u16 overlap +Godlike)
        cult("earthly_delights", [.ultimate], .visualArt, .renaissance, "1510", movement: .renaissance,
             titles: cLoc("The Garden of Earthly Delights", "Ogród rozkoszy ziemskich", "Der Garten der Lüste", "El jardín de las delicias", "Le Jardin des délices", "גן התענוגות הארציים"),
             creator: cLoc("Hieronymus Bosch", "Hieronim Bosch", "Hieronymus Bosch", "El Bosco", "Jérôme Bosch", "הירונימוס בוש"),
             fact: cLoc("Three-panel triptych teeming with surreal creatures and moral allegory.", "Tryptyk pełen fantastycznych stworzeń i symbolicznych scen.", "Triptychon voller rätselhafter Wesen und Allegorien.", "Tríptico repleto de criaturas fantásticas y simbolismo.", "Triptyque foisonnant de créatures étranges et d'allégories.", "טריפטיכון גדוש יצורים פנטסטיים ומשלים מוסריים.")),
        cult("arnolfini", [.ultimate], .visualArt, .renaissance, "1434", movement: .renaissance,
             titles: cLoc("The Arnolfini Portrait", "Portret małżonków Arnolfinich", "Arnolfini-Hochzeit", "El matrimonio Arnolfini", "Les Époux Arnolfini", "דיוקן בני הזוג ארנולפיני"),
             creator: cAll("Jan van Eyck"),
             fact: cLoc("Early oil masterwork famed for its convex mirror reflection at center.", "Mistrzostwo malarstwa olejnego ze słynnym wypukłym lustrem w tle.", "Frühes Ölmeisterwerk mit berühmtem gewölbtem Spiegel.", "Obra temprana al óleo célebre por su espejo convexo.", "Chef-d'œuvre à l'huile célèbre pour son miroir convexe.", "יצירת מופת מוקדמת בשמן הידועה במראה הקמורה במרכזה.")),
        cult("raft_medusa", [.ultimate], .visualArt, .romanticAge, "1819", movement: .romanticism,
             titles: cLoc("The Raft of the Medusa", "Tratwa Meduzy", "Das Floß der Medusa", "La balsa de la Medusa", "Le Radeau de la Méduse", "רפסודת המדוזה"),
             creator: cAll("Théodore Géricault"),
             fact: cLoc("Dramatic depiction of shipwreck survivors calling to a distant sail.", "Dramatyczna scena rozbitków wzywających odległy żagiel.", "Dramatische Szene Schiffbrüchiger auf offener See.", "Escena dramática de náufragos pidiendo auxilio.", "Scène dramatique de naufragés appelant un navire lointain.", "תיאור דרמטי של ניצולי ספינה טרופה המאותתים לאונייה.")),
        cult("third_of_may", [.ultimate], .visualArt, .romanticAge, "1814", movement: .romanticism,
             titles: cLoc("The Third of May 1808", "Rozstrzelanie powstańców madryckich", "Die Erschießung der Aufständischen", "El 3 de mayo en Madrid", "Tres de mayo", "השלישי במאי 1808"),
             creator: cAll("Francisco Goya"),
             fact: cLoc("Anti-war painting highlighting a lone white-shirted prisoner under lantern light.", "Obraz antywojenny z postacią w białej koszuli oświetloną latarnią.", "Anklagendes Kriegsbild mit grell beleuchtetem Gefangenem.", "Obra antibélica con un prisionero iluminado por un farol.", "Toile antiguerre centrée sur un prisonnier éclairé par une lanterne.", "ציור נגד מלחמה המבליט אסיר בחולצה לבנה לאור פנס.")),
        cult("nighthawks", [.ultimate], .visualArt, .modernAge, "1942", movement: .modernism,
             titles: cLoc("Nighthawks", "Nocne marki", "Nighthawks (Nachtschwärmer)", "Noctámbulos", "Nighthawks (Oiseaux de nuit)", "ניצי לילה"),
             creator: cAll("Edward Hopper"),
             fact: cLoc("Quiet late-night diner scene glowing softly along an empty city corner.", "Scena cichego nocnego baru na opustoszałej ulicy miasta.", "Stille nächtliche Diner-Szene an einer leeren Straßenecke.", "Escena nocturna en una cafetería de esquina solitaria.", "Scène silencieuse d'un diner nocturne à un coin de rue.", "סצנה שקטה של דיינר לילי בפינת רחוב ריקה.")),
        cult("demoiselles", [.ultimate], .visualArt, .modernAge, "1907", eraAmbiguous: true, movement: .cubism,
             titles: cLoc("Les Demoiselles d'Avignon", "Panny z Awinionu", "Les Demoiselles d’Avignon", "Las señoritas de Avignon", "Les Demoiselles d'Avignon", "העלמות מאביניון"),
             creator: cAll("Pablo Picasso"),
             fact: cLoc("Fractured geometric canvas widely considered the dawn of Cubism.", "Geometryczny obraz uznawany za początek kubizmu.", "Geometrisches Bild am Beginn des Kubismus.", "Lienzo geométrico considerado el inicio del cubismo.", "Toile géométrique marquant la naissance du cubisme.", "ציור גיאומטרי הנחשב לפתיחת עידן הקוביזם.")),
        cult("aeneid", [.ultimate], .literature, .ancientMedieval, "19 BCE",
             titles: cLoc("The Aeneid", "Eneida", "Aeneis", "La Eneida", "L'Énéide", "אינאיס"),
             creator: cLoc("Virgil", "Wergiliusz", "Vergil", "Virgilio", "Virgile", "ורגיליוס"),
             fact: cLoc("Latin epic narrating Trojan hero Aeneas's founding destiny in Italy.", "Rzymski epos o losach Eneasza przybywającego do Italii.", "Römisches Epos über Aeneas’ Fahrt nach Italien.", "Epopeya latina sobre el viaje de Eneas hacia Italia.", "Épopée latine narrant le destin d'Énée vers l'Italie.", "אפוס לטיני על מסעו של איניאס מטרויה לאיטליה.")),
        cult("canterbury_tales", [.ultimate], .literature, .ancientMedieval, "1400",
             titles: cLoc("The Canterbury Tales", "Opowieści kanterberyjskie", "Canterbury Tales", "Cuentos de Canterbury", "Les Contes de Cantorbéry", "סיפורי קנטרברי"),
             creator: cAll("Geoffrey Chaucer"),
             fact: cLoc("Middle English story collection told by pilgrims traveling to Canterbury.", "Zbiór historii opowiadanych przez pielgrzymów w drodze do Canterbury.", "Versgeschichten von Pilgern auf dem Weg nach Canterbury.", "Relatos narrados por peregrinos rumbo a Canterbury.", "Recueil de récits contés par des pèlerins vers Cantorbéry.", "אוסף סיפורים מפי עולי רגל בדרכם לקנטרברי.")),
        cult("paradise_lost", [.ultimate], .literature, .baroqueClassical, "1667",
             titles: cLoc("Paradise Lost", "Raj utracony", "Das verlorene Paradies", "El paraíso perdido", "Le Paradis perdu", "גן העדן האבוד"),
             creator: cAll("John Milton"),
             fact: cLoc("Blank-verse epic poem dictated entirely by the blind poet.", "Epos pisany białym wierszem, dyktowany przez niewidomego poetę.", "Blankvers-Epos, das der blinde Dichter diktierte.", "Poema épico dictado íntegramente por el poeta ciego.", "Épopée en vers blancs dictée par le poète aveugle.", "אפוס בחרוז לבן שהוכתב במלואו בידי המשורר העיוור.")),
        cult("candide", [.ultimate], .literature, .baroqueClassical, "1759",
             titles: cLoc("Candide", "Kandyd", "Candide", "Cándido", "Candide", "קנדיד"),
             creator: cLoc("Voltaire", "Wolter", "Voltaire", "Voltaire", "Voltaire", "וולטר"),
             fact: cLoc("Sharp Enlightenment satire mocking blind optimism across adventures.", "Satyra oświeceniowa wyśmiewająca ślepy optymizm.", "Satire der Aufklärung gegen blinden Optimismus.", "Sátira ilustrada contra el optimismo ingenuo.", "Satire des Lumières raillant l'optimisme naïf.", "סאטירה מעידן הנאורות הלועגת לאופטימיות עיוורת.")),
        cult("anna_karenina", [.ultimate], .literature, .impressionistAge, "1878", eraAmbiguous: true,
             titles: cLoc("Anna Karenina", "Anna Karenina", "Anna Karenina", "Ana Karenina", "Anna Karénine", "אנה קארנינה"),
             creator: cLoc("Leo Tolstoy", "Lew Tołstoj", "Leo Tolstoi", "León Tolstói", "Léon Tolstoï", "לב טולסטוי"),
             fact: cLoc("Opens with the famed line about happy families all being alike.", "Słynie z pierwszego zdania o szczęśliwych i nieszczęśliwych rodzinach.", "Berühmter erster Satz über glückliche und unglückliche Familien.", "Famosa por su inicio sobre las familias felices.", "Célèbre pour sa première phrase sur les familles heureuses.", "מפורסם במשפט הפתיחה על משפחות מאושרות.")),
        cult("hundred_years", [.ultimate], .literature, .modernAge, "1967",
             titles: cLoc("One Hundred Years of Solitude", "Sto lat samotności", "Hundert Jahre Einsamkeit", "Cien años de soledad", "Cent ans de solitude", "מאה שנים של בדידות"),
             creator: cAll("Gabriel García Márquez"),
             fact: cLoc("Landmark of magical realism tracing generations in the town of Macondo.", "Arcydzieło realizmu magicznego o rodzie Buendía z Macondo.", "Hauptwerk des magischen Realismus um die Stadt Macondo.", "Cumbre del realismo mágico centrada en Macondo.", "Chef-d'œuvre du réalisme magique situé à Macondo.", "יצירת מופת של הריאליזם הקסום בעיירה מקונדו.")),
        // Overlap u13..u16 into Godlike
        cult("beowulf", [.ultimate, .godlike], .literature, .ancientMedieval, "c. 1000", named: false,
             titles: cLoc("Beowulf", "Beowulf", "Beowulf", "Beowulf", "Beowulf", "ביוולף"),
             creator: cLoc("Anonymous (Old English)", "Autor nieznany (staroangielski)", "Anonym (Altenglisch)", "Anónimo (inglés antiguo)", "Anonyme (vieil anglais)", "אנונימי (אנגלית עתיקה)"),
             fact: cLoc("Oldest surviving long epic poem written in Old English.", "Najstarszy zachowany długi epos w języku staroangielskim.", "Ältestes erhaltenes Epos in altenglischer Sprache.", "El poema épico largo más antiguo en inglés antiguo.", "Plus ancienne longue épopée conservée en vieil anglais.", "האפוס הארוך העתיק ביותר ששרד באנגלית עתיקה.")),
        cult("arabian_nights", [.ultimate, .godlike], .literature, .ancientMedieval, "c. 800–1400", named: false,
             titles: cLoc("One Thousand and One Nights", "Księga tysiąca i jednej nocy", "Tausendundeine Nacht", "Las mil y una noches", "Les Mille et Une Nuits", "אלף לילה ולילה"),
             creator: cLoc("Anonymous (Middle East)", "Autorzy nieznani (Bliski Wschód)", "Anonym (Naher Osten)", "Anónimo (Oriente Medio)", "Anonyme (Moyen-Orient)", "אנונימי (המזרח התיכון)"),
             fact: cLoc("Frame tales told by Scheherazade, including Aladdin and Sinbad.", "Zbiór baśni opowiadanych przez Szeherezadę (Aladyn, Sindbad).", "Rahmenerzählungen von Scheherazade mit Aladin und Sindbad.", "Cuentos relatados por Sherezade, como Aladino y Simbad.", "Contes narrés par Shéhérazade, dont Aladin et Sindbad.", "סיפורים שסופרו בידי שחרזאדה, כולל אלאדין וסינבד.")),
        cult("rite_of_spring", [.ultimate, .godlike], .classicalMusic, .modernAge, "1913",
             titles: cLoc("The Rite of Spring", "Święto wiosny", "Le Sacre du printemps", "La consagración de la primavera", "Le Sacre du printemps", "פולחן האביב"),
             creator: cLoc("Igor Stravinsky", "Igor Strawiński", "Igor Strawinsky", "Ígor Stravinski", "Igor Stravinsky", "איגור סטרווינסקי"),
             fact: cLoc("Its jagged rhythms famously sparked a riot at its Paris premiere.", "Nowatorska muzyka, której premiera wywołała słynny skandal w Paryżu.", "Löst bei der Pariser Uraufführung legendären Aufruhr aus.", "Su estreno en París provocó un célebre escándalo.", "Sa création parisienne provoqua un scandale célèbre.", "בכורתו בפריז עוררה מהומה מפורסמת בשל מקצביו הנועזים.")),
        cult("rhapsody_blue", [.ultimate, .godlike], .classicalMusic, .modernAge, "1924",
             titles: cLoc("Rhapsody in Blue", "Błękitna rapsodia", "Rhapsody in Blue", "Rhapsody in Blue", "Rhapsody in Blue", "רפסודיה בכחול"),
             creator: cAll("George Gershwin"),
             fact: cLoc("Blends classical concerto form with American jazz, opening with a clarinet glide.", "Łączy koncert klasyczny z jazzem; zaczyna się słynnym glissandem klarnetu.", "Verbindet Klassik und Jazz mit berühmtem Klarinettenglissando.", "Funde concierto clásico y jazz abriendo con clarinete.", "Mêle concerto classique et jazz dès la clarinette initiale.", "משלב קונצ'רטו קלאסי וג'אז ונפתח בגלישת קלרינט.")),

        // MARK: - Godlike (16 new + 4 overlap = 20)
        cult("calling_matthew", [.godlike], .visualArt, .baroqueClassical, "1600", movement: .baroque,
             titles: cLoc("The Calling of Saint Matthew", "Powołanie św. Mateusza", "Die Berufung des hl. Matthäus", "La vocación de san Mateo", "La Vocation de saint Matthieu", "קריאתו של מתי הקדוש"),
             creator: cAll("Caravaggio"),
             fact: cLoc("Pioneer of dramatic tenebrism slicing light across a dark Roman tavern.", "Arcydzieło tenebryzmu z ostrym snopem światła w ciemnym wnętrzu.", "Frühbarockes Meisterwerk extremer Hell-Dunkel-Malerei.", "Obra pionera del tenebrismo con un haz de luz diagonal.", "Chef-d'œuvre du ténébrisme traversé d'un rayon de lumière.", "יצירת מופת של אור וצל דרמטיים בחדר חשוך.")),
        cult("ecstasy_teresa", [.godlike], .visualArt, .baroqueClassical, "1652", movement: .baroque,
             titles: cLoc("Ecstasy of Saint Teresa", "Ekstaza św. Teresy", "Verzückung der hl. Teresa", "Éxtasis de santa Teresa", "L'Extase de sainte Thérèse", "האקסטזה של תרזה הקדושה"),
             creator: cAll("Gian Lorenzo Bernini"),
             fact: cLoc("Theatrical Baroque marble sculpture framed by gilded bronze sunbeams.", "Teatralna barokowa rzeźba marmurowa otoczona złoconymi promieniami.", "Dramatische Barockskulptur unter goldenen Bronzestrahlen.", "Escultura barroca teatral rodeada de rayos dorados.", "Sculpture baroque théâtrale baignée de rayons dorés.", "פסל שיש בארוקי דרמטי המוקף קרני ארד מוזהבות.")),
        cult("moulin_galette", [.godlike], .visualArt, .impressionistAge, "1876", movement: .impressionism,
             titles: cLoc("Bal du moulin de la Galette", "Bal w Moulin de la Galette", "Ball im Moulin de la Galette", "Baile en el Moulin de la Galette", "Bal du moulin de la Galette", "נשף במולן דה לה גאלט"),
             creator: cAll("Pierre-Auguste Renoir"),
             fact: cLoc("Sun-dappled Sunday dance scene set in Montmartre, Paris.", "Słoneczna scena niedzielnego tańca w paryskim Montmartre.", "Sonnendurchflutete Tanzszene auf dem Montmartre in Paris.", "Alegre escena de baile iluminada por el sol en Montmartre.", "Scène de danse ensoleillée peinte à Montmartre.", "סצנת ריקוד שטופת שמש במונמארטר שבפריז.")),
        cult("dance_class", [.godlike], .visualArt, .impressionistAge, "1874", movement: .impressionism,
             titles: cLoc("The Dance Class", "Lekcja tańca", "Die Tanzstunde", "La clase de danza", "La Classe de danse", "שיעור הריקוד"),
             creator: cAll("Edgar Degas"),
             fact: cLoc("Captures young ballet dancers rehearsing behind the scenes in Paris.", "Pokazuje młode baletnice podczas wymagającej próby w sali.", "Zeigt junge Ballerinas bei einer Probe in Paris.", "Retrata a jóvenes bailarinas durante un ensayo.", "Montre de jeunes ballerines en répétition à Paris.", "מציג רקדניות בלט צעירות בעיצומה של חזרה.")),
        cult("card_players", [.godlike], .visualArt, .impressionistAge, "1895", movement: .postImpressionism,
             titles: cLoc("The Card Players", "Gracze w karty", "Die Kartenspieler", "Los jugadores de cartas", "Les Joueurs de cartes", "שחקני הקלפים"),
             creator: cAll("Paul Cézanne"),
             fact: cLoc("Quiet series of Provençal peasants arranged with geometric balance.", "Seria stonowanych obrazów o niemal geometrycznej kompozycji.", "Ruhige Serie provenzalischer Spieler in strenger Geometrie.", "Serie serena de campesinos con equilibrio geométrico.", "Série calme de paysans aux volumes géométriques.", "סדרה שלווה של איכרים בפרובאנס באיזון גיאומטרי.")),
        cult("treachery_images", [.godlike], .visualArt, .modernAge, "1929", movement: .surrealism,
             titles: cLoc("The Treachery of Images", "Zdrada obrazów (To nie jest fajka)", "Der Verrat der Bilder", "La traición de las imágenes", "La Trahison des images", "בגידת הדימויים"),
             creator: cAll("René Magritte"),
             fact: cLoc("Displays a pipe above the caption 'This is not a pipe'.", "Przedstawia fajkę z podpisem 'To nie jest fajka'.", "Zeigt eine Pfeife mit dem Satz „Dies ist keine Pfeife“.", "Muestra una pipa junto a la frase 'Esto no es una pipa'.", "Représente une pipe avec la phrase « Ceci n'est pas une pipe ».", "מציג מקטרת עם הכיתוב 'זאת אינה מקטרת'.")),
        cult("composition_viii", [.godlike], .visualArt, .modernAge, "1923", movement: .modernism,
             titles: cLoc("Composition VIII", "Kompozycja VIII", "Komposition VIII", "Composición VIII", "Composition VIII", "קומפוזיציה VIII"),
             creator: cAll("Wassily Kandinsky"),
             fact: cLoc("Pioneering abstract symphony of circles, triangles, and dynamic lines.", "Pionierska abstrakcyjna kompozycja kół, trójkątów i linii.", "Pionierwerk der Abstraktion aus Kreisen und Linien.", "Obra abstracta pionera llena de círculos y líneas.", "Œuvre abstraite pionnière faite de cercles et de lignes.", "יצירה מופשטת חלוצית של עיגולים, משולשים וקווים.")),
        cult("two_fridas", [.godlike], .visualArt, .modernAge, "1939", movement: .surrealism,
             titles: cLoc("The Two Fridas", "Dwie Fridy", "Die zwei Fridas", "Las dos Fridas", "Les Deux Fridas", "שתי הפרידות"),
             creator: cAll("Frida Kahlo"),
             fact: cLoc("Double self-portrait exploring identity, heritage, and emotional pain.", "Podwójny autoportret ukazujący tożsamość i rozdarcie artystki.", "Doppel-Selbstporträt über Identität und Schmerz.", "Autorretrato doble sobre identidad, raíces y dolor.", "Double autoportrait explorant l'identité et la douleur.", "דיוקן עצמי כפול העוסק בזהות, שורשים וכאב.")),
        cult("venus_de_milo", [.godlike], .visualArt, .ancientMedieval, "c. 130 BCE", named: false,
             titles: cLoc("Venus de Milo", "Wenus z Milo", "Venus von Milo", "Venus de Milo", "Vénus de Milo", "ונוס ממילו"),
             creator: cLoc("Anonymous (Ancient Greece)", "Autor nieznany (Starożytna Grecja)", "Anonym (Antikes Griechenland)", "Anónimo (Antigua Grecia)", "Anonyme (Grèce antique)", "אנונימי (יוון העתיקה)"),
             fact: cLoc("Iconic Hellenistic marble statue famous for its graceful pose and missing arms.", "Słynna hellenistyczna rzeźba marmurowa bez ramion.", "Berühmte hellenistische Marmorstatue ohne Arme.", "Célebre escultura helenística de mármol sin brazos.", "Célèbre sculpture hellénistique en marbre sans bras.", "פסל שיש הלניסטי מפורסם ללא זרועות.")),
        cult("gilgamesh", [.godlike], .literature, .ancientMedieval, "c. 2100 BCE", named: false,
             titles: cLoc("Epic of Gilgamesh", "Epos o Gilgameszu", "Gilgamesch-Epos", "Poema de Gilgamesh", "Épopée de Gilgamesh", "עלילות גלגמש"),
             creator: cLoc("Anonymous (Mesopotamia)", "Autor nieznany (Mezopotamia)", "Anonym (Mesopotamien)", "Anónimo (Mesopotamia)", "Anonyme (Mésopotamie)", "אנונימי (מסופוטמיה)"),
             fact: cLoc("Oldest surviving major literary work, pressed into clay cuneiform tablets.", "Najstarsze znane dzieło literackie zapisane pismem klinowym.", "Ältestes erhaltenes Epos auf Keilschrifttafeln.", "La obra literaria más antigua, grabada en arcilla.", "Plus ancienne grande œuvre littéraire gravée sur argile.", "היצירה הספרותית הגדולה העתיקה ביותר ששרדה.")),
        cult("tale_of_genji", [.godlike], .literature, .ancientMedieval, "c. 1010",
             titles: cLoc("The Tale of Genji", "Opowieść o Genjim", "Die Geschichte vom Prinzen Genji", "La novela de Genji", "Le Dit du Genji", "מעשה גנג'י"),
             creator: cAll("Murasaki Shikibu"),
             fact: cLoc("Heian-period Japanese court classic often called the world's first novel.", "Japoński klasyk okresu Heian uznawany za pierwszą powieść świata.", "Japanischer Hofroman, oft als erster Roman der Welt bezeichnet.", "Clásico japonés considerado la primera novela del mundo.", "Classique japonais souvent cité comme premier roman du monde.", "קלאסיקה יפנית הנחשבת לעיתים לרומן הראשון בעולם.")),
        cult("antigone", [.godlike], .literature, .ancientMedieval, "441 BCE",
             titles: cLoc("Antigone", "Antygona", "Antigone", "Antígona", "Antigone", "אנטיגונה"),
             creator: cLoc("Sophocles", "Sofokles", "Sophokles", "Sófocles", "Sophocle", "סופוקלס"),
             fact: cLoc("Greek tragedy pitting moral conscience against royal decree.", "Tragedia grecka zderzająca prawo boskie z rozkazem władcy.", "Tragödie über den Konflikt zwischen Gewissen und Gesetz.", "Tragedia griega entre la conciencia moral y la ley.", "Tragédie grecque opposant conscience et loi du roi.", "טרגדיה יוונית המציבה מצפון מוסרי מול צו מלכותי.")),
        cult("the_prince", [.godlike], .literature, .renaissance, "1532",
             titles: cLoc("The Prince", "Książę", "Der Fürst", "El príncipe", "Le Prince", "הנסיך"),
             creator: cAll("Niccolò Machiavelli"),
             fact: cLoc("Influential Renaissance treatise examining pragmatic political power.", "Wpływowy traktat renesansowy o pragmatycznej władzy politycznej.", "Renaissance-Schrift über pragmatische Machtpolitik.", "Tratado renacentista sobre el poder político realista.", "Traité de la Renaissance sur le pouvoir politique.", "חיבור רנסאנסי משפיע על פוליטיקה מעשית.")),
        cult("ulysses", [.godlike], .literature, .modernAge, "1922",
             titles: cLoc("Ulysses", "Ulisses", "Ulysses", "Ulises", "Ulysse", "יוליסס"),
             creator: cAll("James Joyce"),
             fact: cLoc("Modernist landmark chronicling a single day in Dublin: 16 June 1904.", "Modernistyczna powieść opisująca jeden dzień w Dublinie.", "Hauptwerk der Moderne über einen einzigen Tag in Dublin.", "Obra modernista que narra un solo día en Dublín.", "Roman moderniste relatant une seule journée à Dublin.", "רומן מודרניסטי המתאר יום אחד בדבלין.")),
        cult("lost_time", [.godlike], .literature, .modernAge, "1913",
             titles: cLoc("In Search of Lost Time", "W poszukiwaniu straconego czasu", "Auf der Suche nach der verlorenen Zeit", "En busca del tiempo perdido", "À la recherche du temps perdu", "בעקבות הזמן האבוד"),
             creator: cAll("Marcel Proust"),
             fact: cLoc("Seven-volume meditation on memory famously sparked by a madeleine cake.", "Siedmiotomowa powieść o pamięci wywołanej smakiem magdalenki.", "Siebenbändiges Werk über Erinnerung, ausgelöst durch eine Madeleine.", "Siete volúmenes sobre la memoria evocada por una magdalena.", "Sept tomes sur la mémoire déclenchée par une madeleine.", "יצירה בת שבעה כרכים על זיכרון המוצת בידי עוגיית מדלן.")),
        cult("goldberg", [.godlike], .classicalMusic, .baroqueClassical, "1741",
             titles: cLoc("Goldberg Variations", "Wariacje Goldbergowskie", "Goldberg-Variationen", "Variaciones Goldberg", "Variations Goldberg", "וריאציות גולדברג"),
             creator: cAll("Johann Sebastian Bach"),
             fact: cLoc("Keyboard masterpiece framing 30 intricate variations between one aria.", "Arcydzieło klawesynowe złożone z arii i 30 misternych wariacji.", "Cembalowerk aus einer Aria und 30 kunstvollen Variationen.", "Obra para teclado con 30 variaciones sobre un aria.", "Chef-d'œuvre pour clavier de 30 variations sur une aria.", "יצירת מופת למקלדת עם 30 וריאציות על אריה אחת."))
    ]

    // MARK: - 62. Classic Books, Authors & Art Movements Generator

    func generateBooksArt(level: GameLevel, maxTime: Double) -> Question {
        let pool = culturePool(for: level)
        let item = pool.randomElement() ?? Self.cultureStorage[0]
        return makeCultureQuestion(from: item, level: level, maxTime: maxTime)
    }

    func makeCultureQuestion(from item: CultureItem, level: GameLevel, maxTime: Double) -> Question {
        let canWho = item.hasNamedCreator
        let canMovement = (item.movement != nil)
        let canEra = !item.eraAmbiguous
        let roll = Int.random(in: 0..<100)

        switch level {
        case .beginner:
            if roll < 20 && canMovement {
                return makeWorkToMovementQuestion(for: item, maxTime: maxTime)
            } else if roll < 45 && canEra {
                return makeWorkToEraQuestion(for: item, maxTime: maxTime)
            } else if canWho {
                return makeWorkToCreatorQuestion(for: item, maxTime: maxTime)
            } else if canEra {
                return makeWorkToEraQuestion(for: item, maxTime: maxTime)
            } else {
                return makeCultureMultiSelectQuestion(for: item, maxTime: maxTime)
            }
        case .easy:
            if roll < 20 && canMovement {
                return makeWorkToMovementQuestion(for: item, maxTime: maxTime)
            } else if roll < 50 && canWho {
                return makeCreatorToWorkQuestion(for: item, maxTime: maxTime)
            } else if roll < 65 && canEra {
                return makeWorkToEraQuestion(for: item, maxTime: maxTime)
            } else if canWho {
                return makeWorkToCreatorQuestion(for: item, maxTime: maxTime)
            } else if canEra {
                return makeWorkToEraQuestion(for: item, maxTime: maxTime)
            } else {
                return makeCultureMultiSelectQuestion(for: item, maxTime: maxTime)
            }
        default:
            if roll < 20 && canMovement {
                return makeWorkToMovementQuestion(for: item, maxTime: maxTime)
            } else if roll < 40 {
                return makeCultureMultiSelectQuestion(for: item, maxTime: maxTime)
            } else if roll < 62 && canWho {
                return makeCreatorToWorkQuestion(for: item, maxTime: maxTime)
            } else if roll < 76 && canEra {
                return makeWorkToEraQuestion(for: item, maxTime: maxTime)
            } else if canWho {
                return makeWorkToCreatorQuestion(for: item, maxTime: maxTime)
            } else if canEra {
                return makeWorkToEraQuestion(for: item, maxTime: maxTime)
            } else {
                return makeCultureMultiSelectQuestion(for: item, maxTime: maxTime)
            }
        }
    }

    private func makeWorkToCreatorQuestion(for item: CultureItem, maxTime: Double) -> Question {
        let correctCreator = localizedCultureCreator(for: item)
        let correctCreatorEn = (item.creator["en"] ?? "").lowercased()
        let sameMedium = Self.cultureStorage
            .filter { $0.hasNamedCreator && $0.medium == item.medium && ($0.creator["en"] ?? "").lowercased() != correctCreatorEn }
            .shuffled()
            .map { localizedCultureCreator(for: $0) }
        let fallback = Self.cultureStorage
            .filter { $0.hasNamedCreator && ($0.creator["en"] ?? "").lowercased() != correctCreatorEn }
            .shuffled()
            .map { localizedCultureCreator(for: $0) }

        let options = makeStringOptions(correct: correctCreator, distractors: sameMedium + fallback)
        let correctIdx = options.firstIndex(of: correctCreator) ?? 0

        return Question(
            itemKey: item.key,
            text: localizedCultureTitle(for: item),
            subtext: NSLocalizedString("prompt_cult_who", comment: "Who created this work?"),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime
        )
    }

    private func makeCreatorToWorkQuestion(for item: CultureItem, maxTime: Double) -> Question {
        let correctTitle = localizedCultureTitle(for: item)
        let correctCreatorEn = (item.creator["en"] ?? "").lowercased()
        let sameMedium = Self.cultureStorage
            .filter { $0.medium == item.medium && ($0.creator["en"] ?? "").lowercased() != correctCreatorEn }
            .shuffled()
            .map { localizedCultureTitle(for: $0) }
        let fallback = Self.cultureStorage
            .filter { ($0.creator["en"] ?? "").lowercased() != correctCreatorEn }
            .shuffled()
            .map { localizedCultureTitle(for: $0) }

        let options = makeStringOptions(correct: correctTitle, distractors: sameMedium + fallback)
        let correctIdx = options.firstIndex(of: correctTitle) ?? 0

        return Question(
            itemKey: item.key,
            text: localizedCultureCreator(for: item),
            subtext: NSLocalizedString("prompt_cult_work", comment: "Which work was created by them?"),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime
        )
    }

    private func makeWorkToMovementQuestion(for item: CultureItem, maxTime: Double) -> Question {
        guard let movement = item.movement else {
            return makeWorkToEraQuestion(for: item, maxTime: maxTime)
        }
        let correctMovement = localizedArtMovement(for: movement)
        let distractors = ArtMovement.allCases
            .filter { $0 != movement }
            .shuffled()
            .map { localizedArtMovement(for: $0) }

        let options = makeStringOptions(correct: correctMovement, distractors: distractors)
        let correctIdx = options.firstIndex(of: correctMovement) ?? 0

        return Question(
            itemKey: item.key,
            text: localizedCultureTitle(for: item),
            subtext: NSLocalizedString("prompt_cult_movement", comment: "Which art movement does this belong to?"),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime
        )
    }

    private func makeWorkToEraQuestion(for item: CultureItem, maxTime: Double) -> Question {
        let correctEra = localizedCultureEra(for: item.era)
        let distractors = CultureEra.allCases
            .filter { $0 != item.era }
            .shuffled()
            .map { localizedCultureEra(for: $0) }

        let options = makeStringOptions(correct: correctEra, distractors: distractors)
        let correctIdx = options.firstIndex(of: correctEra) ?? 0

        return Question(
            itemKey: item.key,
            text: localizedCultureTitle(for: item),
            subtext: NSLocalizedString("prompt_cult_era", comment: "Which cultural era does this belong to?"),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime
        )
    }

    private func makeCultureMultiSelectQuestion(for item: CultureItem, maxTime: Double) -> Question {
        var candidates: [CultureChallenge] = [.byMedium(item.medium)]
        if !item.eraAmbiguous {
            candidates.append(.byEra(item.era))
        }
        if let movement = item.movement,
           Self.cultureStorage.filter({ $0.movement == movement }).count >= 4 {
            candidates.append(.byMovement(movement))
        }
        let challenge = candidates.randomElement() ?? .byMedium(item.medium)

        let matchingPool = Self.cultureStorage
            .filter { $0.key != item.key && challenge.matches($0) == true }
            .shuffled()
        let nonMatchingPool = Self.cultureStorage
            .filter { $0.key != item.key && challenge.matches($0) == false }
            .shuffled()

        let maxPossibleCorrect = min(4, 1 + matchingPool.count)
        let desiredCorrect = Array(1...max(1, maxPossibleCorrect)).randomElement() ?? 1

        var chosenCorrect: [CultureItem] = [item]
        var usedKeys = Set<String>([item.key])
        var usedLoc = Set<String>([localizedCultureTitle(for: item).lowercased()])

        for cand in matchingPool {
            if chosenCorrect.count >= desiredCorrect { break }
            let loc = localizedCultureTitle(for: cand).lowercased()
            if usedKeys.insert(cand.key).inserted && usedLoc.insert(loc).inserted {
                chosenCorrect.append(cand)
            }
        }

        let neededDistractors = 4 - chosenCorrect.count
        var chosenDistractors: [CultureItem] = []
        for cand in nonMatchingPool {
            if chosenDistractors.count >= neededDistractors { break }
            let loc = localizedCultureTitle(for: cand).lowercased()
            if usedKeys.insert(cand.key).inserted && usedLoc.insert(loc).inserted {
                chosenDistractors.append(cand)
            }
        }

        var combined: [(CultureItem, Bool)] = chosenCorrect.map { ($0, true) } + chosenDistractors.map { ($0, false) }
        combined.shuffle()

        let options = combined.map { localizedCultureTitle(for: $0.0) }
        var correctIndices = Set<Int>()
        for (idx, entry) in combined.enumerated() where entry.1 {
            correctIndices.insert(idx)
        }

        return Question(
            itemKey: item.key,
            text: localizedCultureChallenge(for: challenge),
            subtext: NSLocalizedString("prompt_cult_select_group", comment: "Select all matching works"),
            options: options,
            correctIndex: correctIndices.sorted().first ?? 0,
            maxTime: maxTime * 1.25,
            interactionMode: .multiSelect(correctIndices: correctIndices)
        )
    }
}
