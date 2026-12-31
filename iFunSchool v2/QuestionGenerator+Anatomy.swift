import Foundation

// MARK: - Biology: Human Anatomy & Organs (51)

enum BodySystem: String, CaseIterable {
    case circulatory
    case respiratory
    case digestive
    case nervous
    case skeletal
    case muscular
    case urinary
    case endocrine
    case immune
    case sensory
    case integumentary

    var names: [String: String] {
        switch self {
        case .circulatory: return ["en": "Circulatory System", "pl": "Układ krążenia", "de": "Kreislaufsystem", "es": "Sistema circulatorio", "fr": "Système circulatoire", "he": "מערכת הדם"]
        case .respiratory: return ["en": "Respiratory System", "pl": "Układ oddechowy", "de": "Atmungssystem", "es": "Sistema respiratorio", "fr": "Système respiratoire", "he": "מערכת הנשימה"]
        case .digestive: return ["en": "Digestive System", "pl": "Układ pokarmowy", "de": "Verdauungssystem", "es": "Sistema digestivo", "fr": "Système digestif", "he": "מערכת העיכול"]
        case .nervous: return ["en": "Nervous System", "pl": "Układ nerwowy", "de": "Nervensystem", "es": "Sistema nervioso", "fr": "Système nerveux", "he": "מערכת העצבים"]
        case .skeletal: return ["en": "Skeletal System", "pl": "Układ szkieletowy", "de": "Skelettsystem", "es": "Sistema esquelético", "fr": "Système squelettique", "he": "מערכת השלד"]
        case .muscular: return ["en": "Muscular System", "pl": "Układ mięśniowy", "de": "Muskelsystem", "es": "Sistema muscular", "fr": "Système musculaire", "he": "מערכת השרירים"]
        case .urinary: return ["en": "Urinary System", "pl": "Układ moczowy", "de": "Harnsystem", "es": "Sistema urinario", "fr": "Système urinaire", "he": "מערכת השתן"]
        case .endocrine: return ["en": "Endocrine System", "pl": "Układ hormonalny", "de": "Endokrines System", "es": "Sistema endocrino", "fr": "Système endocrinien", "he": "המערכת האנדוקרינית"]
        case .immune: return ["en": "Immune System", "pl": "Układ odpornościowy", "de": "Immunsystem", "es": "Sistema inmunitario", "fr": "Système immunitaire", "he": "מערכת החיסון"]
        case .sensory: return ["en": "Sensory System", "pl": "Narządy zmysłów", "de": "Sinnessystem", "es": "Sistema sensorial", "fr": "Système sensoriel", "he": "מערכת החושים"]
        case .integumentary: return ["en": "Integumentary System", "pl": "Układ powłokowy", "de": "Hautsystem", "es": "Sistema tegumentario", "fr": "Système tégumentaire", "he": "מערכת העור"]
        }
    }

    var confusingSystems: [BodySystem] {
        switch self {
        case .circulatory: return [.respiratory, .immune, .endocrine, .urinary]
        case .respiratory: return [.circulatory, .digestive, .muscular, .sensory]
        case .digestive: return [.urinary, .endocrine, .respiratory, .immune]
        case .nervous: return [.endocrine, .sensory, .muscular, .circulatory]
        case .skeletal: return [.muscular, .integumentary, .nervous, .immune]
        case .muscular: return [.skeletal, .nervous, .circulatory, .respiratory]
        case .urinary: return [.digestive, .circulatory, .endocrine, .immune]
        case .endocrine: return [.nervous, .immune, .digestive, .circulatory]
        case .immune: return [.circulatory, .endocrine, .digestive, .urinary]
        case .sensory: return [.nervous, .integumentary, .respiratory, .endocrine]
        case .integumentary: return [.sensory, .skeletal, .muscular, .immune]
        }
    }
}

enum AnatomyRegion: String, CaseIterable {
    case headNeck
    case chest
    case abdomen
    case limbs
    case wholeBody

    var names: [String: String] {
        switch self {
        case .headNeck: return ["en": "Head & Neck", "pl": "Głowa i szyja", "de": "Kopf & Hals", "es": "Cabeza y cuello", "fr": "Tête et cou", "he": "ראש וצוואר"]
        case .chest: return ["en": "Chest", "pl": "Klatka piersiowa", "de": "Brustkorb", "es": "Tórax", "fr": "Thorax", "he": "חזה"]
        case .abdomen: return ["en": "Abdomen", "pl": "Brzuch", "de": "Bauchraum", "es": "Abdomen", "fr": "Abdomen", "he": "בטן"]
        case .limbs: return ["en": "Limbs", "pl": "Kończyny", "de": "Gliedmaßen", "es": "Extremidades", "fr": "Membres", "he": "גפיים"]
        case .wholeBody: return ["en": "Whole Body", "pl": "Całe ciało", "de": "Ganzer Körper", "es": "Todo el cuerpo", "fr": "Corps entier", "he": "כל הגוף"]
        }
    }
}

enum AnatomyKind: String {
    case organ
    case bone
    case muscle
    case vessel
    case gland
    case structure
}

struct AnatomyItem {
    let key: String
    let names: [String: String]
    let functions: [String: String]
    let system: BodySystem
    let secondarySystems: Set<BodySystem>
    let region: AnatomyRegion
    let kind: AnatomyKind
    let level: GameLevel

    var allSystems: Set<BodySystem> {
        var s = secondarySystems
        s.insert(system)
        return s
    }

    init(
        key: String,
        names: [String: String],
        functions: [String: String],
        system: BodySystem,
        secondarySystems: Set<BodySystem> = [],
        region: AnatomyRegion,
        kind: AnatomyKind,
        level: GameLevel
    ) {
        self.key = key
        self.names = names
        self.functions = functions
        self.system = system
        self.secondarySystems = secondarySystems
        self.region = region
        self.kind = kind
        self.level = level
    }
}

extension QuestionGenerator {

    var allAnatomyItems: [AnatomyItem] {
        Self.anatomyStorage
    }

    func anatomyByKey(_ key: String) -> AnatomyItem? {
        Self.anatomyStorage.first { $0.key == key }
    }

    func humanAnatomyPool(for level: GameLevel) -> [AnatomyItem] {
        Self.anatomyStorage.filter { $0.level == level }
    }

    func localizedAnatomyName(for item: AnatomyItem) -> String {
        let lang = currentPreferredLanguageCode()
        return item.names[lang] ?? item.names["en"] ?? item.key
    }

    func localizedAnatomyFunction(for item: AnatomyItem) -> String {
        let lang = currentPreferredLanguageCode()
        return item.functions[lang] ?? item.functions["en"] ?? ""
    }

    func localizedBodySystem(for system: BodySystem) -> String {
        let lang = currentPreferredLanguageCode()
        return system.names[lang] ?? system.names["en"] ?? system.rawValue.capitalized
    }

    func bodySystem(matchingLocalizedTitle title: String) -> BodySystem? {
        let lower = title.lowercased()
        return BodySystem.allCases.first { localizedBodySystem(for: $0).lowercased() == lower }
    }

    func localizedAnatomyDetails(for item: AnatomyItem) -> [String] {
        let lang = currentPreferredLanguageCode()
        let sysName = localizedBodySystem(for: item.system)
        let regionName = item.region.names[lang] ?? item.region.names["en"] ?? ""
        let functionText = localizedAnatomyFunction(for: item)
        return [
            String(format: NSLocalizedString("anatomy_detail_system", comment: "System: %@"), sysName),
            String(format: NSLocalizedString("anatomy_detail_region", comment: "Region: %@"), regionName),
            String(format: NSLocalizedString("anatomy_detail_function", comment: "Function: %@"), functionText)
        ]
    }

    private static let anatomyStorage: [AnatomyItem] = [
        // MARK: Beginner (16)
        AnatomyItem(
            key: "anatomy_heart",
            names: ["en": "Heart", "pl": "Serce", "de": "Herz", "es": "Corazón", "fr": "Cœur", "he": "לב"],
            functions: ["en": "Pumps blood through the entire body", "pl": "Pompuje krew przez całe ciało", "de": "Pumpt Blut durch den gesamten Körper", "es": "Bombea sangre por todo el cuerpo", "fr": "Pompe le sang dans tout le corps", "he": "מזרים דם לכל חלקי הגוף"],
            system: .circulatory, region: .chest, kind: .organ, level: .beginner
        ),
        AnatomyItem(
            key: "anatomy_lungs",
            names: ["en": "Lungs", "pl": "Płuca", "de": "Lungen", "es": "Pulmones", "fr": "Poumons", "he": "ריאות"],
            functions: ["en": "Take in oxygen and release carbon dioxide", "pl": "Pobierają tlen i usuwają dwutlenek węgla", "de": "Nehmen Sauerstoff auf und geben Kohlendioxid ab", "es": "Absorben oxígeno y expulsan dióxido de carbono", "fr": "Captent l'oxygène et rejettent le CO₂", "he": "קולטות חמצן ופולטות פחמן דו-חמצני"],
            system: .respiratory, region: .chest, kind: .organ, level: .beginner
        ),
        AnatomyItem(
            key: "anatomy_brain",
            names: ["en": "Brain", "pl": "Mózg", "de": "Gehirn", "es": "Cerebro", "fr": "Cerveau", "he": "מוח"],
            functions: ["en": "Controls thoughts, memory, and body functions", "pl": "Steruje myśleniem, pamięcią i pracą ciała", "de": "Steuert Denken, Gedächtnis und Körperfunktionen", "es": "Controla el pensamiento, la memoria y el cuerpo", "fr": "Contrôle la pensée, la mémoire et le corps", "he": "שולט במחשבות, בזיכרון ובתפקודי הגוף"],
            system: .nervous, region: .headNeck, kind: .organ, level: .beginner
        ),
        AnatomyItem(
            key: "anatomy_stomach",
            names: ["en": "Stomach", "pl": "Żołądek", "de": "Magen", "es": "Estómago", "fr": "Estomac", "he": "קיבה"],
            functions: ["en": "Breaks down food using acid and enzymes", "pl": "Trawi pokarm za pomocą kwasu i enzymów", "de": "Zersetzt Nahrung mit Säure und Enzymen", "es": "Descompone los alimentos con ácido y enzimas", "fr": "Décompose les aliments avec acide et enzymes", "he": "מפרקת מזון בעזרת חומצה ואנזימים"],
            system: .digestive, region: .abdomen, kind: .organ, level: .beginner
        ),
        AnatomyItem(
            key: "anatomy_liver",
            names: ["en": "Liver", "pl": "Wątroba", "de": "Leber", "es": "Hígado", "fr": "Foie", "he": "כבד"],
            functions: ["en": "Filters toxins from blood and makes bile", "pl": "Filtruje toksyny z krwi i wytwarza żółć", "de": "Filtert Giftstoffe aus dem Blut und bildet Galle", "es": "Filtra toxinas de la sangre y produce bilis", "fr": "Filtre les toxines du sang et produit la bile", "he": "מסנן רעלים מהדם ומייצר מרה"],
            system: .digestive, region: .abdomen, kind: .organ, level: .beginner
        ),
        AnatomyItem(
            key: "anatomy_kidneys",
            names: ["en": "Kidneys", "pl": "Nerki", "de": "Nieren", "es": "Riñones", "fr": "Reins", "he": "כליות"],
            functions: ["en": "Filter waste from blood to produce urine", "pl": "Filtrują odpady z krwi i tworzą mocz", "de": "Filtern Abfallstoffe aus dem Blut zu Urin", "es": "Filtran desechos de la sangre para formar orina", "fr": "Filtrent les déchets du sang pour former l'urine", "he": "מסננות פסולת מהדם ומייצרות שתן"],
            system: .urinary, region: .abdomen, kind: .organ, level: .beginner
        ),
        AnatomyItem(
            key: "anatomy_skin",
            names: ["en": "Skin", "pl": "Skóra", "de": "Haut", "es": "Piel", "fr": "Peau", "he": "עור"],
            functions: ["en": "Largest external organ that protects the body", "pl": "Największy narząd zewnętrzny chroniący ciało", "de": "Größtes äußeres Organ zum Schutz des Körpers", "es": "Órgano externo más grande que protege el cuerpo", "fr": "Plus grand organe externe protégeant le corps", "he": "האיבר החיצוני הגדול ביותר המגן על הגוף"],
            system: .integumentary, secondarySystems: [.sensory], region: .wholeBody, kind: .organ, level: .beginner
        ),
        AnatomyItem(
            key: "anatomy_eyes",
            names: ["en": "Eyes", "pl": "Oczy", "de": "Augen", "es": "Ojos", "fr": "Yeux", "he": "עיניים"],
            functions: ["en": "Detect light and allow vision", "pl": "Wykrywają światło i umożliwiają widzenie", "de": "Nehmen Licht wahr und ermöglichen das Sehen", "es": "Detectan la luz y permiten ver", "fr": "Détectent la lumière et permettent la vision", "he": "קולטות אור ומאפשרות ראייה"],
            system: .sensory, region: .headNeck, kind: .organ, level: .beginner
        ),
        AnatomyItem(
            key: "anatomy_ears",
            names: ["en": "Ears", "pl": "Uszy", "de": "Ohren", "es": "Oídos", "fr": "Oreilles", "he": "אוזניים"],
            functions: ["en": "Detect sound waves and help maintain balance", "pl": "Wykrywają dźwięki i pomagają utrzymać równowagę", "de": "Nehmen Schall wahr und halten das Gleichgewicht", "es": "Detectan sonidos y ayudan al equilibrio", "fr": "Captent les sons et aident à l'équilibre", "he": "קולטות גלי קול ומסייעות בשיווי המשקל"],
            system: .sensory, region: .headNeck, kind: .organ, level: .beginner
        ),
        AnatomyItem(
            key: "anatomy_nose",
            names: ["en": "Nose", "pl": "Nos", "de": "Nase", "es": "Nariz", "fr": "Nez", "he": "אף"],
            functions: ["en": "Warms inhaled air and detects smells", "pl": "Ogrzewa wdychane powietrze i wykrywa zapachy", "de": "Erwärmt die Atemluft und erkennt Gerüche", "es": "Calienta el aire inhalado y detecta olores", "fr": "Réchauffe l'air inspiré et détecte les odeurs", "he": "מחמם את האוויר הנשאף ומזהה ריחות"],
            system: .respiratory, secondarySystems: [.sensory], region: .headNeck, kind: .structure, level: .beginner
        ),
        AnatomyItem(
            key: "anatomy_tongue",
            names: ["en": "Tongue", "pl": "Język", "de": "Zunge", "es": "Lengua", "fr": "Langue", "he": "לשון"],
            functions: ["en": "Tastes food and helps with swallowing and speech", "pl": "Rozpoznaje smak i pomaga w połykaniu oraz mowie", "de": "Schmeckt Nahrung und hilft beim Sprechen", "es": "Detecta sabores y ayuda a tragar y hablar", "fr": "Perçoit le goût et aide à parler", "he": "טועמת מזון ומסייעת בבליעה ובדיבור"],
            system: .sensory, secondarySystems: [.digestive, .muscular], region: .headNeck, kind: .muscle, level: .beginner
        ),
        AnatomyItem(
            key: "anatomy_teeth",
            names: ["en": "Teeth", "pl": "Zęby", "de": "Zähne", "es": "Dientes", "fr": "Dents", "he": "שיניים"],
            functions: ["en": "Cut and grind food before swallowing", "pl": "Tną i rozdrabniają pokarm przed połknięciem", "de": "Schneiden und zermahlen die Nahrung", "es": "Cortan y trituran los alimentos", "fr": "Coupent et broient les aliments", "he": "חותכות וטוחנות את המזון לפני הבליעה"],
            system: .digestive, secondarySystems: [.skeletal], region: .headNeck, kind: .structure, level: .beginner
        ),
        AnatomyItem(
            key: "anatomy_skull",
            names: ["en": "Skull", "pl": "Czaszka", "de": "Schädel", "es": "Cráneo", "fr": "Crâne", "he": "גולגולת"],
            functions: ["en": "Bony case that protects the brain", "pl": "Kostna osłona chroniąca mózg", "de": "Knöcherne Hülle zum Schutz des Gehirns", "es": "Estructura ósea que protege el cerebro", "fr": "Boîte osseuse protégeant le cerveau", "he": "מבנה עצם המגן על המוח"],
            system: .skeletal, region: .headNeck, kind: .bone, level: .beginner
        ),
        AnatomyItem(
            key: "anatomy_spine",
            names: ["en": "Spine", "pl": "Kręgosłup", "de": "Wirbelsäule", "es": "Columna vertebral", "fr": "Colonne vertébrale", "he": "עמוד השדרה"],
            functions: ["en": "Supports posture and shields the spinal cord", "pl": "Podtrzymuje ciało i chroni rdzeń kręgowy", "de": "Stützt den Körper und schützt das Rückenmark", "es": "Sostiene el cuerpo y protege la médula espinal", "fr": "Soutient le corps et protège la moelle épinière", "he": "תומך בגוף ומגן על חוט השדרה"],
            system: .skeletal, region: .wholeBody, kind: .bone, level: .beginner
        ),
        AnatomyItem(
            key: "anatomy_rib_cage",
            names: ["en": "Rib Cage", "pl": "Klatka żebrowa", "de": "Brustkorb (Rippen)", "es": "Caja torácica", "fr": "Cage thoracique", "he": "כלוב הצלעות"],
            functions: ["en": "Curved bones guarding the heart and lungs", "pl": "Łukowate kości chroniące serce i płuca", "de": "Rippen, die Herz und Lunge schützen", "es": "Huesos curvos que protegen corazón y pulmones", "fr": "Os courbes protégeant cœur et poumons", "he": "עצמות קשתיות המגינות על הלב והריאות"],
            system: .skeletal, region: .chest, kind: .bone, level: .beginner
        ),
        AnatomyItem(
            key: "anatomy_blood",
            names: ["en": "Blood", "pl": "Krew", "de": "Blut", "es": "Sangre", "fr": "Sang", "he": "דם"],
            functions: ["en": "Liquid tissue transporting oxygen and nutrients", "pl": "Płynna tkanka transportująca tlen i składniki", "de": "Flüssiges Gewebe für Sauerstoff und Nährstoffe", "es": "Tejido líquido que lleva oxígeno y nutrientes", "fr": "Tissu liquide transportant oxygène et nutriments", "he": "רקמה נוזלית המובילה חמצן וחומרי מזון"],
            system: .circulatory, secondarySystems: [.immune], region: .wholeBody, kind: .structure, level: .beginner
        ),

        // MARK: Easy (16)
        AnatomyItem(
            key: "anatomy_small_intestine",
            names: ["en": "Small Intestine", "pl": "Jelito cienkie", "de": "Dünndarm", "es": "Intestino delgado", "fr": "Intestin grêle", "he": "מעי דק"],
            functions: ["en": "Absorbs most nutrients from digested food", "pl": "Wchłania większość składników odżywczych", "de": "Nimmt die meisten Nährstoffe auf", "es": "Absorbe la mayoría de los nutrientes", "fr": "Absorbe la majorité des nutriments", "he": "סופג את רוב חומרי המזון מהאוכל"],
            system: .digestive, region: .abdomen, kind: .organ, level: .easy
        ),
        AnatomyItem(
            key: "anatomy_large_intestine",
            names: ["en": "Large Intestine", "pl": "Jelito grube", "de": "Dickdarm", "es": "Intestino grueso", "fr": "Gros intestin", "he": "מעי גס"],
            functions: ["en": "Absorbs water and forms solid waste", "pl": "Wchłania wodę i formuje stolec", "de": "Entzieht Wasser und formt festen Stuhl", "es": "Absorbe agua y forma los desechos sólidos", "fr": "Absorbe l'eau et forme les selles", "he": "סופג מים ומגבש פסולת מוצקה"],
            system: .digestive, region: .abdomen, kind: .organ, level: .easy
        ),
        AnatomyItem(
            key: "anatomy_esophagus",
            names: ["en": "Esophagus", "pl": "Przełyk", "de": "Speiseröhre", "es": "Esófago", "fr": "Œsophage", "he": "ושט"],
            functions: ["en": "Muscular tube moving food to the stomach", "pl": "Mięśniowa rurka przesuwająca pokarm do żołądka", "de": "Muskelschlauch, der Nahrung zum Magen führt", "es": "Tubo muscular que lleva comida al estómago", "fr": "Tube musculaire menant au estomac", "he": "צינור שרירי המעביר מזון אל הקיבה"],
            system: .digestive, region: .chest, kind: .organ, level: .easy
        ),
        AnatomyItem(
            key: "anatomy_trachea",
            names: ["en": "Trachea", "pl": "Tchawica", "de": "Luftröhre", "es": "Tráquea", "fr": "Trachée", "he": "קנה הנשימה"],
            functions: ["en": "Windpipe carrying air from throat to bronchi", "pl": "Przewód doprowadzający powietrze do oskrzeli", "de": "Luftröhre, die Luft in die Bronchien leitet", "es": "Conducto que lleva aire hacia los bronquios", "fr": "Conduit amenant l'air vers les bronches", "he": "צינור אוויר המוליך מהגרון אל הסימפונות"],
            system: .respiratory, region: .chest, kind: .organ, level: .easy
        ),
        AnatomyItem(
            key: "anatomy_diaphragm",
            names: ["en": "Diaphragm", "pl": "Przepona", "de": "Zwerchfell", "es": "Diafragma", "fr": "Diaphragme", "he": "סרעפת"],
            functions: ["en": "Dome muscle beneath lungs driving breathing", "pl": "Mięsień pod płucami umożliwiający oddychanie", "de": "Atemmuskel unter den Lungen", "es": "Músculo bajo los pulmones que permite respirar", "fr": "Muscle sous les poumons assurant la respiration", "he": "שריר מתחת לריאות המניע את הנשימה"],
            system: .respiratory, secondarySystems: [.muscular], region: .chest, kind: .muscle, level: .easy
        ),
        AnatomyItem(
            key: "anatomy_spinal_cord",
            names: ["en": "Spinal Cord", "pl": "Rdzeń kręgowy", "de": "Rückenmark", "es": "Médula espinal", "fr": "Moelle épinière", "he": "חוט השדרה"],
            functions: ["en": "Main nerve bundle linking brain and body", "pl": "Główny przewód nerwowy łączący mózg z ciałem", "de": "Nervenstrang zwischen Gehirn und Körper", "es": "Cordón nervioso que une cerebro y cuerpo", "fr": "Faisceau nerveux reliant cerveau et corps", "he": "צרור העצבים הראשי בין המוח לגוף"],
            system: .nervous, region: .wholeBody, kind: .structure, level: .easy
        ),
        AnatomyItem(
            key: "anatomy_bladder",
            names: ["en": "Urinary Bladder", "pl": "Pęcherz moczowy", "de": "Harnblase", "es": "Vejiga urinaria", "fr": "Vessie", "he": "שלפוחית השתן"],
            functions: ["en": "Stores urine before it leaves the body", "pl": "Magazynuje mocz przed wydaleniem", "de": "Speichert Urin vor der Ausscheidung", "es": "Almacena la orina antes de expulsarla", "fr": "Stocke l'urine avant son évacuation", "he": "אוגרת שתן לפני פליטתו מהגוף"],
            system: .urinary, region: .abdomen, kind: .organ, level: .easy
        ),
        AnatomyItem(
            key: "anatomy_femur",
            names: ["en": "Femur", "pl": "Kość udowa", "de": "Oberschenkelknochen", "es": "Fémur", "fr": "Fémur", "he": "עצם הירך"],
            functions: ["en": "Longest and strongest bone, in the thigh", "pl": "Najdłuższa i najsilniejsza kość człowieka (udo)", "de": "Längster und stärkster Knochen im Oberschenkel", "es": "El hueso más largo y fuerte del cuerpo", "fr": "L'os le plus long et solide de la cuisse", "he": "העצם הארוכה והחזקה ביותר בגוף"],
            system: .skeletal, region: .limbs, kind: .bone, level: .easy
        ),
        AnatomyItem(
            key: "anatomy_humerus",
            names: ["en": "Humerus", "pl": "Kość ramienna", "de": "Oberarmknochen", "es": "Húmero", "fr": "Humérus", "he": "עצם הזרוע"],
            functions: ["en": "Long bone of the upper arm", "pl": "Długa kość w górnej części ręki", "de": "Langer Knochen des Oberarms", "es": "Hueso largo de la parte superior del brazo", "fr": "Os long du haut du bras", "he": "העצם הארוכה בחלק העליון של הזרוע"],
            system: .skeletal, region: .limbs, kind: .bone, level: .easy
        ),
        AnatomyItem(
            key: "anatomy_pelvis",
            names: ["en": "Pelvis", "pl": "Miednica", "de": "Becken", "es": "Pelvis", "fr": "Bassin", "he": "אגן הירכיים"],
            functions: ["en": "Ring of bones connecting spine and legs", "pl": "Pierścień kości łączący kręgosłup z nogami", "de": "Knochenring zwischen Wirbelsäule und Beinen", "es": "Anillo óseo que une columna y piernas", "fr": "Anneau osseux reliant colonne et jambes", "he": "טבעת עצמות המחברת את עמוד השדרה לרגליים"],
            system: .skeletal, region: .abdomen, kind: .bone, level: .easy
        ),
        AnatomyItem(
            key: "anatomy_clavicle",
            names: ["en": "Clavicle", "pl": "Obojczyk", "de": "Schlüsselbein", "es": "Clavícula", "fr": "Clavicule", "he": "עצם הבריח"],
            functions: ["en": "Collarbone linking sternum to shoulder", "pl": "Kość łącząca mostek z łopatką", "de": "Verbindet Brustbein und Schulter", "es": "Hueso que une el esternón con el hombro", "fr": "Os reliant le sternum à l'épaule", "he": "עצם המחברת בין עצם החזה לכתף"],
            system: .skeletal, region: .chest, kind: .bone, level: .easy
        ),
        AnatomyItem(
            key: "anatomy_patella",
            names: ["en": "Patella", "pl": "Rzepka", "de": "Kniescheibe", "es": "Rótula", "fr": "Rotule", "he": "פיקת הברך"],
            functions: ["en": "Triangular bone protecting the front of the knee", "pl": "Trójkątna kość chroniąca staw kolanowy", "de": "Dreieckiger Knochen vor dem Kniegelenk", "es": "Hueso triangular que protege la rodilla", "fr": "Os triangulaire protégeant le genou", "he": "עצם משולשת המגינה על הברך"],
            system: .skeletal, region: .limbs, kind: .bone, level: .easy
        ),
        AnatomyItem(
            key: "anatomy_biceps",
            names: ["en": "Biceps", "pl": "Biceps", "de": "Bizeps", "es": "Bíceps", "fr": "Biceps", "he": "שריר דו-ראשי"],
            functions: ["en": "Front upper-arm muscle that bends the elbow", "pl": "Mięsień z przodu ramienia zginający łokieć", "de": "Vorderer Oberarmmuskel zum Beugen des Arms", "es": "Músculo anterior del brazo que flexiona el codo", "fr": "Muscle antérieur du bras fléchissant le coude", "he": "שריר קדמי בזרוע המכופף את המרפק"],
            system: .muscular, region: .limbs, kind: .muscle, level: .easy
        ),
        AnatomyItem(
            key: "anatomy_triceps",
            names: ["en": "Triceps", "pl": "Triceps", "de": "Trizeps", "es": "Tríceps", "fr": "Triceps", "he": "שריר תלת-ראשי"],
            functions: ["en": "Back upper-arm muscle that straightens the elbow", "pl": "Mięsień z tyłu ramienia prostujący łokieć", "de": "Hinterer Oberarmmuskel zum Strecken des Arms", "es": "Músculo posterior que extiende el codo", "fr": "Muscle postérieur qui étend le coude", "he": "שריר אחורי בזרוע המיישר את המרפק"],
            system: .muscular, region: .limbs, kind: .muscle, level: .easy
        ),
        AnatomyItem(
            key: "anatomy_arteries",
            names: ["en": "Arteries", "pl": "Tętnice", "de": "Arterien", "es": "Arterias", "fr": "Artères", "he": "עורקים"],
            functions: ["en": "Blood vessels carrying blood away from the heart", "pl": "Naczynia wyprowadzające krew z serca", "de": "Blutgefäße, die Blut vom Herzen wegführen", "es": "Vasos que llevan sangre desde el corazón", "fr": "Vaisseaux transportant le sang hors du cœur", "he": "כלי דם המובילים דם מהלב החוצה"],
            system: .circulatory, region: .wholeBody, kind: .vessel, level: .easy
        ),
        AnatomyItem(
            key: "anatomy_veins",
            names: ["en": "Veins", "pl": "Żyły", "de": "Venen", "es": "Venas", "fr": "Veines", "he": "ורידים"],
            functions: ["en": "Blood vessels returning blood back to the heart", "pl": "Naczynia odprowadzające krew z powrotem do serca", "de": "Blutgefäße, die Blut zum Herzen zurückführen", "es": "Vasos que devuelven la sangre al corazón", "fr": "Vaisseaux ramenant le sang vers le cœur", "he": "כלי דם המחזירים דם אל הלב"],
            system: .circulatory, region: .wholeBody, kind: .vessel, level: .easy
        ),

        // MARK: Medium (16)
        AnatomyItem(
            key: "anatomy_pancreas",
            names: ["en": "Pancreas", "pl": "Trzustka", "de": "Bauchspeicheldrüse", "es": "Páncreas", "fr": "Pancréas", "he": "לבלב"],
            functions: ["en": "Produces insulin and digestive enzymes", "pl": "Wytwarza insulinę i enzymy trawienne", "de": "Produziert Insulin und Verdauungsenzyme", "es": "Produce insulina y enzimas digestivas", "fr": "Produit l'insuline et des enzymes digestives", "he": "מייצר אינסולין ואנזימי עיכול"],
            system: .digestive, secondarySystems: [.endocrine], region: .abdomen, kind: .gland, level: .medium
        ),
        AnatomyItem(
            key: "anatomy_gallbladder",
            names: ["en": "Gallbladder", "pl": "Pęcherzyk żółciowy", "de": "Gallenblase", "es": "Vesícula biliar", "fr": "Vésicule biliaire", "he": "כיס המרה"],
            functions: ["en": "Stores and concentrates bile from the liver", "pl": "Przechowuje i zagęszcza żółć z wątroby", "de": "Speichert die von der Leber gebildete Galle", "es": "Almacena la bilis producida por el hígado", "fr": "Stocke la bile produite par le foie", "he": "אוגר מרה המיוצרת בכבד"],
            system: .digestive, region: .abdomen, kind: .organ, level: .medium
        ),
        AnatomyItem(
            key: "anatomy_spleen",
            names: ["en": "Spleen", "pl": "Śledziona", "de": "Milz", "es": "Bazo", "fr": "Rate", "he": "טחול"],
            functions: ["en": "Filters old red blood cells and fights infection", "pl": "Usuwa stare krwinki i wspiera odporność", "de": "Filtert alte Blutzellen und stärkt die Abwehr", "es": "Filtra glóbulos viejos y combate infecciones", "fr": "Filtre les vieux globules et combat l'infection", "he": "מסנן תאי דם ישנים ותומך בחיסון"],
            system: .immune, secondarySystems: [.circulatory], region: .abdomen, kind: .organ, level: .medium
        ),
        AnatomyItem(
            key: "anatomy_appendix",
            names: ["en": "Appendix", "pl": "Wyrostek robaczkowy", "de": "Blinddarmfortsatz", "es": "Apéndice", "fr": "Appendice", "he": "תוספתן"],
            functions: ["en": "Small pouch at the start of the large intestine", "pl": "Mały woreczek na początku jelita grubego", "de": "Kleiner Fortsatz am Anfang des Dickdarms", "es": "Pequeño saco al inicio del intestino grueso", "fr": "Petite poche au début du gros intestin", "he": "שקיק קטן בתחילת המעי הגס"],
            system: .digestive, secondarySystems: [.immune], region: .abdomen, kind: .organ, level: .medium
        ),
        AnatomyItem(
            key: "anatomy_bronchi",
            names: ["en": "Bronchi", "pl": "Oskrzela", "de": "Bronchien", "es": "Bronquios", "fr": "Bronches", "he": "סימפונות"],
            functions: ["en": "Main branching airways entering the lungs", "pl": "Rozgałęzione drogi oddechowe wchodzące do płuc", "de": "Verzweigte Atemwege in die Lungen", "es": "Vías aéreas ramificadas hacia los pulmones", "fr": "Voies aériennes ramifiées entrant dans les poumons", "he": "דרכי האוויר המתפצלות אל תוך הריאות"],
            system: .respiratory, region: .chest, kind: .structure, level: .medium
        ),
        AnatomyItem(
            key: "anatomy_alveoli",
            names: ["en": "Alveoli", "pl": "Pęcherzyki płucne", "de": "Lungenbläschen", "es": "Alvéolos", "fr": "Alvéoles", "he": "נאדיות הריאה"],
            functions: ["en": "Tiny air sacs where blood swaps O₂ and CO₂", "pl": "Maleńkie woreczki wymiany tlenu i CO₂", "de": "Kleine Bläschen für den Gasaustausch", "es": "Sacos diminutos de intercambio de gases", "fr": "Petits sacs d'échange gazeux dans les poumons", "he": "שקיקי אוויר זעירים לחילוף גזים"],
            system: .respiratory, region: .chest, kind: .structure, level: .medium
        ),
        AnatomyItem(
            key: "anatomy_larynx",
            names: ["en": "Larynx", "pl": "Krtań", "de": "Kehlkopf", "es": "Laringe", "fr": "Larynx", "he": "גרון (תיבת הקול)"],
            functions: ["en": "Voice box housing the vocal cords", "pl": "Narząd głosu zawierający struny głosowe", "de": "Enthält die Stimmbänder für die Sprache", "es": "Órgano que aloja las cuerdas vocales", "fr": "Organe abritant les cordes vocales", "he": "תיבת הקול המכילה את מיתרי הקול"],
            system: .respiratory, region: .headNeck, kind: .organ, level: .medium
        ),
        AnatomyItem(
            key: "anatomy_aorta",
            names: ["en": "Aorta", "pl": "Aorta", "de": "Aorta", "es": "Aorta", "fr": "Aorte", "he": "אבי העורקים"],
            functions: ["en": "Largest artery carrying blood from the heart", "pl": "Największa tętnica wychodząca z serca", "de": "Größte Schlagader des menschlichen Körpers", "es": "La arteria más grande que sale del corazón", "fr": "Plus grande artère partant du cœur", "he": "העורק הגדול ביותר היוצא מהלב"],
            system: .circulatory, region: .chest, kind: .vessel, level: .medium
        ),
        AnatomyItem(
            key: "anatomy_capillaries",
            names: ["en": "Capillaries", "pl": "Naczynia włosowate", "de": "Kapillaren", "es": "Capilares", "fr": "Capillaires", "he": "נימים"],
            functions: ["en": "Microscopic vessels exchanging gases with tissues", "pl": "Najcieńsze naczynia wymiany tlenu z tkankami", "de": "Feinste Gefäße für den Stoffaustausch", "es": "Vasos finísimos de intercambio en tejidos", "fr": "Vaisseaux microscopiques d'échange cellulaire", "he": "כלי דם זעירים לחילוף חומרים ברקמות"],
            system: .circulatory, region: .wholeBody, kind: .vessel, level: .medium
        ),
        AnatomyItem(
            key: "anatomy_rbc",
            names: ["en": "Red Blood Cells", "pl": "Krwinki czerwone", "de": "Rote Blutkörperchen", "es": "Glóbulos rojos", "fr": "Globules rouges", "he": "תאי דם אדומים"],
            functions: ["en": "Carry oxygen via hemoglobin through the blood", "pl": "Transportują tlen dzięki hemoglobinie", "de": "Transportieren Sauerstoff mithilfe von Hämoglobin", "es": "Transportan oxígeno con hemoglobina", "fr": "Transportent l'oxygène grâce à l'hémoglobine", "he": "נושאים חמצן באמצעות המוגלובין"],
            system: .circulatory, region: .wholeBody, kind: .structure, level: .medium
        ),
        AnatomyItem(
            key: "anatomy_wbc",
            names: ["en": "White Blood Cells", "pl": "Krwinki białe", "de": "Weiße Blutkörperchen", "es": "Glóbulos blancos", "fr": "Globules blancs", "he": "תאי דם לבנים"],
            functions: ["en": "Defend the body against viruses and bacteria", "pl": "Bronią organizm przed bakteriami i wirusami", "de": "Bekämpfen Viren, Bakterien und Infektionen", "es": "Defienden el cuerpo frente a infecciones", "fr": "Défendent l'organisme contre les microbes", "he": "מגנים על הגוף מפני חיידקים ונגיפים"],
            system: .immune, secondarySystems: [.circulatory], region: .wholeBody, kind: .structure, level: .medium
        ),
        AnatomyItem(
            key: "anatomy_platelets",
            names: ["en": "Platelets", "pl": "Płytki krwi", "de": "Blutplättchen", "es": "Plaquetas", "fr": "Plaquettes", "he": "טסיות דם"],
            functions: ["en": "Help blood clot to stop bleeding", "pl": "Tworzą skrzepy zatrzymujące krwawienie", "de": "Helfen dem Blut beim Gerinnen bei Wunden", "es": "Ayudan a coagular la sangre ante heridas", "fr": "Permettent la coagulation du sang", "he": "מסייעות בקרישת הדם ועצירת דימום"],
            system: .circulatory, region: .wholeBody, kind: .structure, level: .medium
        ),
        AnatomyItem(
            key: "anatomy_sternum",
            names: ["en": "Sternum", "pl": "Mostek", "de": "Brustbein", "es": "Esternón", "fr": "Sternum", "he": "עצם החזה"],
            functions: ["en": "Flat bone down the center of the chest", "pl": "Płaska kość pośrodku klatki piersiowej", "de": "Flacher Knochen in der Mitte der Brust", "es": "Hueso plano en el centro del pecho", "fr": "Os plat au centre de la poitrine", "he": "עצם שטוחה במרכז בית החזה"],
            system: .skeletal, region: .chest, kind: .bone, level: .medium
        ),
        AnatomyItem(
            key: "anatomy_scapula",
            names: ["en": "Scapula", "pl": "Łopatka", "de": "Schulterblatt", "es": "Escápula", "fr": "Omoplate", "he": "שכמה"],
            functions: ["en": "Flat triangular shoulder blade on the upper back", "pl": "Trójkątna kość w górnej części pleców", "de": "Dreieckiger Knochen am oberen Rücken", "es": "Hueso triangular en la parte alta de la espalda", "fr": "Os triangulaire du haut du dos", "he": "עצם משולשת בחלק העליון של הגב"],
            system: .skeletal, region: .chest, kind: .bone, level: .medium
        ),
        AnatomyItem(
            key: "anatomy_tibia",
            names: ["en": "Tibia", "pl": "Kość piszczelowa", "de": "Schienbein", "es": "Tibia", "fr": "Tibia", "he": "עצם השוקה"],
            functions: ["en": "Thick weight-bearing shinbone of the lower leg", "pl": "Główna kość nośna przedniej części podudzia", "de": "Kräftiger Knochen an der Vorderseite des Unterschenkels", "es": "Hueso principal y grueso de la espinilla", "fr": "Gros os porteur de la jambe inférieure", "he": "העצם המרכזית והעבה בשוק"],
            system: .skeletal, region: .limbs, kind: .bone, level: .medium
        ),
        AnatomyItem(
            key: "anatomy_quadriceps",
            names: ["en": "Quadriceps", "pl": "Mięsień czworogłowy uda", "de": "Quadrizeps", "es": "Cuádriceps", "fr": "Quadriceps", "he": "שריר ארבע-ראשי"],
            functions: ["en": "Front thigh muscle group extending the knee", "pl": "Mięśnie przedniej części uda prostujące kolano", "de": "Vorderer Oberschenkelmuskel zum Strecken des Knies", "es": "Músculos frontales del muslo que extienden la rodilla", "fr": "Muscles antérieurs de la cuisse tendant le genou", "he": "שריר קדמי בירך המיישר את הברך"],
            system: .muscular, region: .limbs, kind: .muscle, level: .medium
        ),

        // MARK: Hard (16)
        AnatomyItem(
            key: "anatomy_cerebrum",
            names: ["en": "Cerebrum", "pl": "Kresomózgowie", "de": "Großhirn", "es": "Cerebro anterior", "fr": "Cerveau supérieur", "he": "מוח גדול"],
            functions: ["en": "Largest brain part handling speech and reasoning", "pl": "Największa część mózgu (mowa i myślenie)", "de": "Größter Hirnteil für Sprache und Denken", "es": "Mayor parte cerebral para lenguaje y razón", "fr": "Plus grande partie gérant langage et raison", "he": "החלק הגדול במוח לדיבור וחשיבה"],
            system: .nervous, region: .headNeck, kind: .structure, level: .hard
        ),
        AnatomyItem(
            key: "anatomy_cerebellum",
            names: ["en": "Cerebellum", "pl": "Móżdżek", "de": "Kleinhirn", "es": "Cerebelo", "fr": "Cervelet", "he": "מוח קטן"],
            functions: ["en": "Coordinates smooth movement and balance", "pl": "Koordynuje płynność ruchów i równowagę", "de": "Koordiniert Bewegungen und Gleichgewicht", "es": "Coordina el movimiento y el equilibrio", "fr": "Coordonne les mouvements et l'équilibre", "he": "מתאם תנועות חלקות ושיווי משקל"],
            system: .nervous, region: .headNeck, kind: .structure, level: .hard
        ),
        AnatomyItem(
            key: "anatomy_brainstem",
            names: ["en": "Brainstem", "pl": "Pień mózgu", "de": "Hirnstamm", "es": "Tronco encefálico", "fr": "Tronc cérébral", "he": "גזע המוח"],
            functions: ["en": "Controls automatic breathing and heart rate", "pl": "Steruje oddechem i biciem serca", "de": "Steuert automatisches Atmen und Herzschlag", "es": "Controla respiración y latido automáticos", "fr": "Contrôle respiration et rythme cardiaque", "he": "מווסת נשימה ודופק אוטומטיים"],
            system: .nervous, region: .headNeck, kind: .structure, level: .hard
        ),
        AnatomyItem(
            key: "anatomy_retina",
            names: ["en": "Retina", "pl": "Siatkówka", "de": "Netzhaut", "es": "Retina", "fr": "Rétine", "he": "רשתית"],
            functions: ["en": "Light-sensitive layer at the back of the eye", "pl": "Światłoczuła warstwa w tylnej części oka", "de": "Lichtempfindliche Schicht hinten im Auge", "es": "Capa sensible a la luz al fondo del ojo", "fr": "Couche sensible à la lumière au fond de l'œil", "he": "שכבה רגישה לאור בחלק האחורי של העין"],
            system: .sensory, secondarySystems: [.nervous], region: .headNeck, kind: .structure, level: .hard
        ),
        AnatomyItem(
            key: "anatomy_cornea",
            names: ["en": "Cornea", "pl": "Rogówka", "de": "Hornhaut", "es": "Córnea", "fr": "Cornée", "he": "קרנית"],
            functions: ["en": "Clear front window focusing light into the eye", "pl": "Przezroczysta warstwa skupiająca światło w oku", "de": "Klare Frontschicht, die Licht ins Auge bündelt", "es": "Capa transparente frontal que enfoca la luz", "fr": "Couche transparente concentrant la lumière", "he": "שכבה שקופה בקדמת העין הממקדת אור"],
            system: .sensory, region: .headNeck, kind: .structure, level: .hard
        ),
        AnatomyItem(
            key: "anatomy_eardrum",
            names: ["en": "Eardrum", "pl": "Błona bębenkowa", "de": "Trommelfell", "es": "Tímpano", "fr": "Tympan", "he": "עור התוף"],
            functions: ["en": "Thin membrane vibrating when sound hits the ear", "pl": "Cienka błona drgająca pod wpływem dźwięku", "de": "Dünne Membran, die durch Schall schwingt", "es": "Membrana delgada que vibra con el sonido", "fr": "Fine membrane vibrant sous l'effet du son", "he": "קרום דק הרוטט כאשר קול פוגע בו"],
            system: .sensory, region: .headNeck, kind: .structure, level: .hard
        ),
        AnatomyItem(
            key: "anatomy_cochlea",
            names: ["en": "Cochlea", "pl": "Ślimak (ucho)", "de": "Hörschnecke", "es": "Cóclea", "fr": "Cochlée", "he": "שבלול האוזן"],
            functions: ["en": "Spiral inner-ear tube turning sound into signals", "pl": "Spiralna część ucha zamieniająca dźwięk w impulsy", "de": "Spirale im Innenohr zur Umwandlung von Schall", "es": "Tubo espiral que convierte sonido en señales", "fr": "Spirale transformant les sons en signaux", "he": "צינור ספירלי ההופך קול לאותות עצביים"],
            system: .sensory, secondarySystems: [.nervous], region: .headNeck, kind: .structure, level: .hard
        ),
        AnatomyItem(
            key: "anatomy_thyroid",
            names: ["en": "Thyroid Gland", "pl": "Tarczyca", "de": "Schilddrüse", "es": "Tiroides", "fr": "Thyroïde", "he": "בלוטת התריס"],
            functions: ["en": "Neck gland regulating body metabolism", "pl": "Gruczoł w szyi regulujący metabolizm", "de": "Drüse im Hals zur Steuerung des Stoffwechsels", "es": "Glándula del cuello que regula el metabolismo", "fr": "Glande du cou régulant le métabolisme", "he": "בלוטה בצוואר המווסתת את חילוף החומרים"],
            system: .endocrine, region: .headNeck, kind: .gland, level: .hard
        ),
        AnatomyItem(
            key: "anatomy_adrenal",
            names: ["en": "Adrenal Glands", "pl": "Nadnercza", "de": "Nebennieren", "es": "Glándulas suprarrenales", "fr": "Glandes surrénales", "he": "בלוטות יותרת הכליה"],
            functions: ["en": "Release adrenaline and cortisol above kidneys", "pl": "Wydzielają adrenalinę i kortyzol nad nerkami", "de": "Setzen Adrenalin und Kortisol frei", "es": "Liberan adrenalina y cortisol sobre los riñones", "fr": "Libèrent adrénaline et cortisol sur les reins", "he": "מפרישות אדרנלין וקורטיזול מעל הכליות"],
            system: .endocrine, region: .abdomen, kind: .gland, level: .hard
        ),
        AnatomyItem(
            key: "anatomy_pituitary",
            names: ["en": "Pituitary Gland", "pl": "Przysadka mózgowa", "de": "Hypophyse", "es": "Hipófisis", "fr": "Hypophyse", "he": "בלוטת יותרת המוח"],
            functions: ["en": "Master hormone gland at the base of the brain", "pl": "Nadrzędny gruczoł hormonalny u podstawy mózgu", "de": "Übergeordnete Hormondrüse an der Hirnbasis", "es": "Glándula maestra en la base del cerebro", "fr": "Glande maîtresse à la base du cerveau", "he": "בלוטת הבקרה הראשית בבסיס המוח"],
            system: .endocrine, secondarySystems: [.nervous], region: .headNeck, kind: .gland, level: .hard
        ),
        AnatomyItem(
            key: "anatomy_bone_marrow",
            names: ["en": "Bone Marrow", "pl": "Szpik kostny", "de": "Knochenmark", "es": "Médula ósea", "fr": "Moelle osseuse", "he": "מח העצם"],
            functions: ["en": "Soft core inside bones making new blood cells", "pl": "Wnętrze kości produkujące nowe komórki krwi", "de": "Weiches Gewebe im Knochen, das Blutzellen bildet", "es": "Tejido interno óseo que crea células sanguíneas", "fr": "Tissu osseux interne fabriquant les cellules sanguines", "he": "רקמה רכה בעצמות המייצרת תאי דם"],
            system: .immune, secondarySystems: [.skeletal, .circulatory], region: .wholeBody, kind: .structure, level: .hard
        ),
        AnatomyItem(
            key: "anatomy_lymph_nodes",
            names: ["en": "Lymph Nodes", "pl": "Węzły chłonne", "de": "Lymphknoten", "es": "Ganglios linfáticos", "fr": "Ganglions lymphatiques", "he": "קשרי לימפה"],
            functions: ["en": "Small filters trapping germs in lymph fluid", "pl": "Małe filtry zatrzymujące drobnoustroje w limfie", "de": "Kleine Filter, die Keime in der Lymphe abfangen", "es": "Filtros que atrapan microbios en la linfa", "fr": "Petits filtres retenant les microbes dans la lymphe", "he": "מסננים קטנים הלוכדים חיידקים בנוזל הלימפה"],
            system: .immune, region: .wholeBody, kind: .structure, level: .hard
        ),
        AnatomyItem(
            key: "anatomy_radius",
            names: ["en": "Radius", "pl": "Kość promieniowa", "de": "Speiche", "es": "Radio", "fr": "Radius", "he": "עצם החישור"],
            functions: ["en": "Thumb-side forearm bone enabling wrist rotation", "pl": "Kość przedramienia od strony kciuka", "de": "Unterarmknochen auf der Daumenseite", "es": "Hueso del antebrazo del lado del pulgar", "fr": "Os de l'avant-bras côté pouce", "he": "עצם האמה בצד האגודל"],
            system: .skeletal, region: .limbs, kind: .bone, level: .hard
        ),
        AnatomyItem(
            key: "anatomy_ulna",
            names: ["en": "Ulna", "pl": "Kość łokciowa", "de": "Elle", "es": "Cúbito", "fr": "Cubitus", "he": "עצם הגומד"],
            functions: ["en": "Pinky-side forearm bone forming the elbow point", "pl": "Kość przedramienia od strony małego palca", "de": "Unterarmknochen auf der Kleinfingerseite", "es": "Hueso del antebrazo del lado del meñique", "fr": "Os de l'avant-bras côté auriculaire", "he": "עצם האמה בצד הזרת היוצרת את המרפק"],
            system: .skeletal, region: .limbs, kind: .bone, level: .hard
        ),
        AnatomyItem(
            key: "anatomy_fibula",
            names: ["en": "Fibula", "pl": "Kość strzałkowa", "de": "Wadenbein", "es": "Peroné", "fr": "Péroné", "he": "עצם השוקית"],
            functions: ["en": "Slender outer bone stabilizing the ankle", "pl": "Cienka zewnętrzna kość podudzia przy kostce", "de": "Schmaler äußerer Knochen im Unterschenkel", "es": "Hueso delgado externo que estabiliza el tobillo", "fr": "Fin os externe stabilisant la cheville", "he": "העצם הדקה החיצונית בשוק המייצבת את הקרסול"],
            system: .skeletal, region: .limbs, kind: .bone, level: .hard
        ),
        AnatomyItem(
            key: "anatomy_achilles",
            names: ["en": "Achilles Tendon", "pl": "Ścięgno Achillesa", "de": "Achillessehne", "es": "Tendón de Aquiles", "fr": "Tendon d'Achille", "he": "גיד אכילס"],
            functions: ["en": "Strongest tendon joining calf muscle to heel", "pl": "Najsilniejsze ścięgno łączące łydkę z piętą", "de": "Stärkste Sehne zwischen Wade und Ferse", "es": "Tendón más fuerte entre pantorrilla y talón", "fr": "Plus fort tendon reliant mollet et talon", "he": "הגיד החזק ביותר המחבר את השוק לעקב"],
            system: .muscular, secondarySystems: [.skeletal], region: .limbs, kind: .structure, level: .hard
        ),

        // MARK: Ultimate (16)
        AnatomyItem(
            key: "anatomy_hippocampus",
            names: ["en": "Hippocampus", "pl": "Hipokamp", "de": "Hippocampus", "es": "Hipocampo", "fr": "Hippocampe", "he": "היפוקמפוס"],
            functions: ["en": "Brain region essential for forming new memories", "pl": "Obszar mózgu tworzący nowe wspomnienia", "de": "Hirnregion für das Bilden neuer Erinnerungen", "es": "Área cerebral clave para crear recuerdos", "fr": "Région cérébrale formant les nouveaux souvenirs", "he": "אזור במוח החיוני ליצירת זיכרונות חדשים"],
            system: .nervous, region: .headNeck, kind: .structure, level: .ultimate
        ),
        AnatomyItem(
            key: "anatomy_amygdala",
            names: ["en": "Amygdala", "pl": "Ciało migdałowate", "de": "Amygdala", "es": "Amígdala cerebral", "fr": "Amygdale", "he": "אמיגדלה"],
            functions: ["en": "Almond-shaped brain center processing fear", "pl": "Ośrodek mózgu przetwarzający strach i emocje", "de": "Mandelkern im Gehirn für Angst und Emotionen", "es": "Centro cerebral que procesa miedo y emociones", "fr": "Centre cérébral traitant la peur et l'émotion", "he": "מרכז במוח המעבד פחד ורגשות"],
            system: .nervous, region: .headNeck, kind: .structure, level: .ultimate
        ),
        AnatomyItem(
            key: "anatomy_hypothalamus",
            names: ["en": "Hypothalamus", "pl": "Podwzgórze", "de": "Hypothalamus", "es": "Hipotálamo", "fr": "Hypothalamus", "he": "היפותלמוס"],
            functions: ["en": "Regulates body temperature, hunger, and thirst", "pl": "Reguluje temperaturę ciała, głód i pragnienie", "de": "Steuert Körpertemperatur, Hunger und Durst", "es": "Regula temperatura corporal, hambre y sed", "fr": "Régule température, faim et soif", "he": "מווסת חום גוף, רעב וצמא"],
            system: .endocrine, secondarySystems: [.nervous], region: .headNeck, kind: .gland, level: .ultimate
        ),
        AnatomyItem(
            key: "anatomy_pineal",
            names: ["en": "Pineal Gland", "pl": "Szyszynka", "de": "Zirbeldrüse", "es": "Glándula pineal", "fr": "Glande pinéale", "he": "בלוטת האצטרובל"],
            functions: ["en": "Secretes melatonin to govern sleep cycles", "pl": "Wydziela melatoninę regulującą sen", "de": "Bildet Melatonin zur Steuerung des Schlafs", "es": "Secreta melatonina para regular el sueño", "fr": "Sécrète la mélatonine régulant le sommeil", "he": "מפרישה מלטונין לוויסות השינה"],
            system: .endocrine, secondarySystems: [.nervous], region: .headNeck, kind: .gland, level: .ultimate
        ),
        AnatomyItem(
            key: "anatomy_thymus",
            names: ["en": "Thymus", "pl": "Grasica", "de": "Thymus", "es": "Timo", "fr": "Thymus", "he": "תימוס"],
            functions: ["en": "Chest organ where T-cell immune cells mature", "pl": "Narząd, w którym dojrzewają limfocyty T", "de": "Organ, in dem T-Zellen der Abwehr reifen", "es": "Órgano donde maduran los linfocitos T", "fr": "Organe où mûrissent les lymphocytes T", "he": "איבר בו מבשילים תאי T של מערכת החיסון"],
            system: .immune, secondarySystems: [.endocrine], region: .chest, kind: .organ, level: .ultimate
        ),
        AnatomyItem(
            key: "anatomy_tonsils",
            names: ["en": "Tonsils", "pl": "Migdałki", "de": "Mandeln", "es": "Amígdalas", "fr": "Amygdales", "he": "שקדים"],
            functions: ["en": "Throat lymph tissue trapping inhaled germs", "pl": "Tkanka w gardle zatrzymująca drobnoustroje", "de": "Abwehrgewebe im Rachen gegen Keime", "es": "Tejido linfático que atrapa gérmenes en garganta", "fr": "Tissu lymphoïde piégeant les microbes", "he": "רקמה חיסונית בגרון הלוכדת חיידקים"],
            system: .immune, region: .headNeck, kind: .structure, level: .ultimate
        ),
        AnatomyItem(
            key: "anatomy_ureters",
            names: ["en": "Ureters", "pl": "Moczowody", "de": "Harnleiter", "es": "Uréteres", "fr": "Uretères", "he": "שופכנים"],
            functions: ["en": "Tubes carrying urine from kidneys to bladder", "pl": "Przewody transportujące mocz z nerek do pęcherza", "de": "Röhren, die Urin von den Nieren zur Blase leiten", "es": "Conductos de los riñones hacia la vejiga", "fr": "Canaux reliant les reins à la vessie", "he": "צינורות המעבירים שתן מהכליות לשלפוחית"],
            system: .urinary, region: .abdomen, kind: .structure, level: .ultimate
        ),
        AnatomyItem(
            key: "anatomy_nephron",
            names: ["en": "Nephron", "pl": "Nefron", "de": "Nephron", "es": "Nefrona", "fr": "Néphron", "he": "נפרון"],
            functions: ["en": "Microscopic filtering unit inside each kidney", "pl": "Mikroskopijna jednostka filtrująca w nerce", "de": "Mikroskopische Filtereinheit in der Niere", "es": "Unidad microscópica filtradora del riñón", "fr": "Unité microscopique filtrante du rein", "he": "יחידת הסינון הזעירה בתוך הכליה"],
            system: .urinary, region: .abdomen, kind: .structure, level: .ultimate
        ),
        AnatomyItem(
            key: "anatomy_duodenum",
            names: ["en": "Duodenum", "pl": "Dwunastnica", "de": "Zwölffingerdarm", "es": "Duodeno", "fr": "Duodénum", "he": "תריסריון"],
            functions: ["en": "First section of the small intestine after stomach", "pl": "Pierwszy odcinek jelita cienkiego za żołądkiem", "de": "Erster Abschnitt des Dünndarms nach dem Magen", "es": "Primera parte del intestino delgado", "fr": "Première portion de l'intestin grêle", "he": "החלק הראשון של המעי הדק אחרי הקיבה"],
            system: .digestive, region: .abdomen, kind: .structure, level: .ultimate
        ),
        AnatomyItem(
            key: "anatomy_epiglottis",
            names: ["en": "Epiglottis", "pl": "Nagłośnia", "de": "Kehldeckel", "es": "Epiglotis", "fr": "Épiglotte", "he": "מכסה הגרון"],
            functions: ["en": "Flap preventing food from entering the windpipe", "pl": "Klapa chroniąca tchawicę przed jedzeniem", "de": "Klappe, die Nahrung von der Luftröhre fernhält", "es": "Válvula que evita que comida entre a la tráquea", "fr": "Clapet empêchant les aliments d'entrer dans la trachée", "he": "שסתום המונע ממזון להיכנס לקנה הנשימה"],
            system: .respiratory, secondarySystems: [.digestive], region: .headNeck, kind: .structure, level: .ultimate
        ),
        AnatomyItem(
            key: "anatomy_vena_cava",
            names: ["en": "Vena Cava", "pl": "Żyła główna", "de": "Hohlvene", "es": "Vena cava", "fr": "Veine cave", "he": "וריד נבוב"],
            functions: ["en": "Largest vein returning blood into the heart", "pl": "Największa żyła doprowadzająca krew do serca", "de": "Größte Vene, die Blut zum Herzen führt", "es": "La mayor vena que regresa sangre al corazón", "fr": "Plus grande veine ramenant le sang au cœur", "he": "הוריד הגדול ביותר המחזיר דם ללב"],
            system: .circulatory, region: .chest, kind: .vessel, level: .ultimate
        ),
        AnatomyItem(
            key: "anatomy_mitral_valve",
            names: ["en": "Mitral Valve", "pl": "Zastawka mitralna", "de": "Mitralklappe", "es": "Válvula mitral", "fr": "Valve mitrale", "he": "המסתם המיטרלי"],
            functions: ["en": "Heart valve between left atrium and ventricle", "pl": "Zastawka między lewym przedsionkiem a komorą", "de": "Herzklappe zwischen linkem Vorhof und Kammer", "es": "Válvula entre aurícula y ventrículo izquierdos", "fr": "Valve entre oreillette et ventricule gauches", "he": "מסתם בלב בין העלייה והחדר השמאליים"],
            system: .circulatory, region: .chest, kind: .structure, level: .ultimate
        ),
        AnatomyItem(
            key: "anatomy_deltoid",
            names: ["en": "Deltoid", "pl": "Mięsień naramienny", "de": "Deltamuskel", "es": "Deltoides", "fr": "Deltoïde", "he": "שריר הדלתא"],
            functions: ["en": "Rounded shoulder muscle lifting the arm", "pl": "Mięsień barku unoszący ramię do góry", "de": "Schultermuskel zum Anheben des Arms", "es": "Músculo del hombro que levanta el brazo", "fr": "Muscle de l'épaule levant le bras", "he": "שריר הכתף המרים את הזרוע"],
            system: .muscular, region: .limbs, kind: .muscle, level: .ultimate
        ),
        AnatomyItem(
            key: "anatomy_pectoralis",
            names: ["en": "Pectoralis Major", "pl": "Mięsień piersiowy większy", "de": "Großer Brustmuskel", "es": "Pectoral mayor", "fr": "Grand pectoral", "he": "שריר החזה הגדול"],
            functions: ["en": "Broad upper chest muscle for pushing motions", "pl": "Duży mięsień klatki piersiowej do pchania", "de": "Breiter Brustmuskel für Druckbewegungen", "es": "Músculo ancho del pecho para empujar", "fr": "Large muscle pectoral pour pousser", "he": "שריר רחב בחזה לפעולות דחיפה"],
            system: .muscular, region: .chest, kind: .muscle, level: .ultimate
        ),
        AnatomyItem(
            key: "anatomy_gluteus",
            names: ["en": "Gluteus Maximus", "pl": "Mięsień pośladkowy wielki", "de": "Großer Gesäßmuskel", "es": "Glúteo mayor", "fr": "Grand fessier", "he": "שריר העכוז הגדול"],
            functions: ["en": "Largest muscle in the human body, at the hip", "pl": "Największy mięsień człowieka w okolicy biodra", "de": "Größter Muskel des menschlichen Körpers", "es": "El músculo más grande del cuerpo humano", "fr": "Le plus grand muscle du corps humain", "he": "השריר הגדול ביותר בגוף האדם"],
            system: .muscular, region: .limbs, kind: .muscle, level: .ultimate
        ),
        AnatomyItem(
            key: "anatomy_sciatic_nerve",
            names: ["en": "Sciatic Nerve", "pl": "Nerw kulszowy", "de": "Ischiasnerv", "es": "Nervio ciático", "fr": "Nerf sciatique", "he": "עצב השת"],
            functions: ["en": "Longest nerve running from lower back to leg", "pl": "Najdłuższy nerw biegnący z pleców do nogi", "de": "Längster Nerv vom unteren Rücken ins Bein", "es": "El nervio más largo desde la espalda a la pierna", "fr": "Plus long nerf allant du dos à la jambe", "he": "העצב הארוך ביותר מהגב התחתון לרגל"],
            system: .nervous, region: .limbs, kind: .structure, level: .ultimate
        ),

        // MARK: Godlike (16)
        AnatomyItem(
            key: "anatomy_medulla",
            names: ["en": "Medulla Oblongata", "pl": "Rdzeń przedłużony", "de": "Verlängertes Mark", "es": "Bulbo raquídeo", "fr": "Bulbe rachidien", "he": "מוח מוארך"],
            functions: ["en": "Lower brainstem center for heartbeat and reflexes", "pl": "Dolna część pnia mózgu (odruchy, tętno)", "de": "Steuert Reflexe, Atmung und Herzfrequenz", "es": "Regula reflejos, respiración y ritmo cardíaco", "fr": "Contrôle réflexes, respiration et cœur", "he": "מרכז בגזע המוח לרפלקסים ודופק"],
            system: .nervous, region: .headNeck, kind: .structure, level: .godlike
        ),
        AnatomyItem(
            key: "anatomy_corpus_callosum",
            names: ["en": "Corpus Callosum", "pl": "Ciało modzelowate", "de": "Balken (Gehirn)", "es": "Cuerpo calloso", "fr": "Corps calleux", "he": "כפיס המוח"],
            functions: ["en": "Fiber bridge linking left and right brain halves", "pl": "Most nerwowy łączący obie półkule mózgu", "de": "Nervenbrücke zwischen beiden Hirnhälften", "es": "Puente de fibras entre ambos hemisferios", "fr": "Pont reliant les deux hémisphères cérébraux", "he": "גשר עצבי בין שתי ההמיספרות של המוח"],
            system: .nervous, region: .headNeck, kind: .structure, level: .godlike
        ),
        AnatomyItem(
            key: "anatomy_optic_nerve",
            names: ["en": "Optic Nerve", "pl": "Nerw wzrokowy", "de": "Sehnerv", "es": "Nervio óptico", "fr": "Nerf optique", "he": "עצב הראייה"],
            functions: ["en": "Transmits visual signals from retina to brain", "pl": "Przesyła obraz z siatkówki do mózgu", "de": "Leitet Sehsignale von der Netzhaut ins Gehirn", "es": "Transmite señales visuales al cerebro", "fr": "Transmet les signaux visuels au cerveau", "he": "מעביר אותות ראייה מהרשתית למוח"],
            system: .nervous, secondarySystems: [.sensory], region: .headNeck, kind: .structure, level: .godlike
        ),
        AnatomyItem(
            key: "anatomy_vagus_nerve",
            names: ["en": "Vagus Nerve", "pl": "Nerw błędny", "de": "Vagusnerv", "es": "Nervio vago", "fr": "Nerf vague", "he": "עצב התועה"],
            functions: ["en": "Key cranial nerve calming heart and digestion", "pl": "Główny nerw czaszkowy wpływający na serce i jelita", "de": "Wichtiger Hirnnerv für Herz und Verdauung", "es": "Nervio craneal clave para corazón y digestión", "fr": "Nerf crânien clé pour cœur et digestion", "he": "עצב גולגולת מרכזי ללב ולעיכול"],
            system: .nervous, region: .wholeBody, kind: .structure, level: .godlike
        ),
        AnatomyItem(
            key: "anatomy_parathyroid",
            names: ["en": "Parathyroid Glands", "pl": "Przytarczyce", "de": "Nebenschilddrüsen", "es": "Glándulas paratiroides", "fr": "Glandes parathyroïdes", "he": "בלוטות יותרת התריס"],
            functions: ["en": "Tiny neck glands balancing blood calcium levels", "pl": "Małe gruczoły regulujące poziom wapnia we krwi", "de": "Steuern den Kalziumspiegel im Blut", "es": "Regulan el nivel de calcio en la sangre", "fr": "Régulent le taux de calcium sanguin", "he": "מווסתות את רמת הסידן בדם"],
            system: .endocrine, region: .headNeck, kind: .gland, level: .godlike
        ),
        AnatomyItem(
            key: "anatomy_islets",
            names: ["en": "Islets of Langerhans", "pl": "Wyspy Langerhansa", "de": "Langerhans-Inseln", "es": "Islotes de Langerhans", "fr": "Îlots de Langerhans", "he": "איי לנגרהנס"],
            functions: ["en": "Pancreas clusters secreting insulin and glucagon", "pl": "Komórki trzustki wydzielające insulinę", "de": "Zellgruppen der Bauchspeicheldrüse für Insulin", "es": "Grupos celulares pancreáticos de insulina", "fr": "Amas du pancréas sécrétant l'insuline", "he": "תאים בלבלב המפרישים אינסולין וגלוקגון"],
            system: .endocrine, secondarySystems: [.digestive], region: .abdomen, kind: .gland, level: .godlike
        ),
        AnatomyItem(
            key: "anatomy_glomerulus",
            names: ["en": "Glomerulus", "pl": "Kłębuszek nerkowy", "de": "Glomerulus", "es": "Glomérulo", "fr": "Glomérule", "he": "פקעית הכליה"],
            functions: ["en": "Capillary tuft starting filtration inside a nephron", "pl": "Splot naczyń rozpoczynający filtrację w nerce", "de": "Kapillarknäuel zur Blutfiltration in der Niere", "es": "Red capilar que inicia el filtrado renal", "fr": "Peloton capillaire filtrant le sang rénal", "he": "פקעת נימים המתחילה את סינון הדם בכליה"],
            system: .urinary, region: .abdomen, kind: .structure, level: .godlike
        ),
        AnatomyItem(
            key: "anatomy_villi",
            names: ["en": "Intestinal Villi", "pl": "Kosmki jelitowe", "de": "Darmzotten", "es": "Vellosidades intestinales", "fr": "Villosités intestinales", "he": "סיסי המעי"],
            functions: ["en": "Tiny projections enlarging nutrient absorption area", "pl": "Wypustki zwiększające powierzchnię wchłaniania", "de": "Ausstülpungen zur Vergrößerung der Resorptionsfläche", "es": "Proyecciones que amplían la absorción", "fr": "Repliements augmentant l'absorption digestive", "he": "בליטות המגדילות את שטח ספיגת המזון"],
            system: .digestive, region: .abdomen, kind: .structure, level: .godlike
        ),
        AnatomyItem(
            key: "anatomy_sa_node",
            names: ["en": "Sinoatrial Node", "pl": "Węzeł zatokowy", "de": "Sinusknoten", "es": "Nódulo sinoauricular", "fr": "Nœud sinusal", "he": "קשרית הגת"],
            functions: ["en": "Natural pacemaker setting the heart's rhythm", "pl": "Naturalny rozrusznik nadający rytm serca", "de": "Natürlicher Taktgeber des Herzschlags", "es": "Marcapasos natural que fija el ritmo cardíaco", "fr": "Stimulateur naturel du rythme cardiaque", "he": "קוצב הלב הטבעי הקובע את קצב הלב"],
            system: .circulatory, region: .chest, kind: .structure, level: .godlike
        ),
        AnatomyItem(
            key: "anatomy_pericardium",
            names: ["en": "Pericardium", "pl": "Osierdzie", "de": "Herzbeutel", "es": "Pericardio", "fr": "Péricarde", "he": "קרום הלב"],
            functions: ["en": "Protective fluid-filled sac surrounding the heart", "pl": "Ochronny worek otaczający serce", "de": "Schützende Hülle rund um das Herz", "es": "Saco protector que rodea el corazón", "fr": "Enveloppe protectrice entourant le cœur", "he": "שק מגן המקיף את הלב"],
            system: .circulatory, region: .chest, kind: .structure, level: .godlike
        ),
        AnatomyItem(
            key: "anatomy_pleura",
            names: ["en": "Pleura", "pl": "Opłucna", "de": "Brustfell", "es": "Pleura", "fr": "Plèvre", "he": "אדר (קרום הריאה)"],
            functions: ["en": "Thin membrane wrapping the lungs to ease motion", "pl": "Cienka błona otaczająca płuca ułatwiająca ruch", "de": "Dünne Haut um die Lungen für reibungsarmes Atmen", "es": "Membrana fina que envuelve los pulmones", "fr": "Fine membrane enveloppant les poumons", "he": "קרום דק העוטף את הריאות לתנועה חלקה"],
            system: .respiratory, region: .chest, kind: .structure, level: .godlike
        ),
        AnatomyItem(
            key: "anatomy_stapes",
            names: ["en": "Stapes", "pl": "Strzemiączko", "de": "Steigbügel", "es": "Estribo", "fr": "Étrier", "he": "ארכוף"],
            functions: ["en": "Smallest bone in the body, in the middle ear", "pl": "Najmniejsza kość w ciele człowieka (ucho środkowe)", "de": "Kleinster Knochen des Körpers im Mittelohr", "es": "El hueso más pequeño, situado en el oído medio", "fr": "Plus petit os du corps, dans l'oreille moyenne", "he": "העצם הקטנה ביותר בגוף, באוזן התיכונה"],
            system: .skeletal, secondarySystems: [.sensory], region: .headNeck, kind: .bone, level: .godlike
        ),
        AnatomyItem(
            key: "anatomy_hyoid",
            names: ["en": "Hyoid Bone", "pl": "Kość gnykowa", "de": "Zungenbein", "es": "Hueso hioides", "fr": "Os hyoïde", "he": "עצם הלשון"],
            functions: ["en": "U-shaped neck bone unconnected to other bones", "pl": "Kość w szyi niepołączona z innymi kośćmi", "de": "Hufeisenförmiger Knochen ohne Gelenkverbindung", "es": "Hueso en forma de U sin unión con otros huesos", "fr": "Os en U non articulé avec d'autres os", "he": "עצם בצורת U בצוואר שאינה מחוברת לעצם אחרת"],
            system: .skeletal, region: .headNeck, kind: .bone, level: .godlike
        ),
        AnatomyItem(
            key: "anatomy_sacrum",
            names: ["en": "Sacrum", "pl": "Kość krzyżowa", "de": "Kreuzbein", "es": "Sacro", "fr": "Sacrum", "he": "עצם העצה"],
            functions: ["en": "Triangular base of the spine wedged into pelvis", "pl": "Trójkątna podstawa kręgosłupa łącząca miednicę", "de": "Dreieckiger Knochen am unteren Ende der Wirbelsäule", "es": "Base triangular de la columna en la pelvis", "fr": "Base triangulaire de la colonne dans le bassin", "he": "עצם משולשת בבסיס עמוד השדרה באגן"],
            system: .skeletal, region: .abdomen, kind: .bone, level: .godlike
        ),
        AnatomyItem(
            key: "anatomy_scm",
            names: ["en": "Sternocleidomastoid", "pl": "Mięsień mostkowo-obojczykowo-sutkowy", "de": "Kopfwender", "es": "Esternocleidomastoideo", "fr": "Sterno-cléido-mastoïdien", "he": "שריר מפנה הראש"],
            functions: ["en": "Paired side neck muscle turning and nodding head", "pl": "Mięsień boczny szyi obracający głowę", "de": "Seitlicher Halsmuskel zum Drehen des Kopfes", "es": "Músculo lateral del cuello que gira la cabeza", "fr": "Muscle latéral du cou tournant la tête", "he": "שריר בצד הצוואר המסובב את הראש"],
            system: .muscular, region: .headNeck, kind: .muscle, level: .godlike
        ),
        AnatomyItem(
            key: "anatomy_epidermis",
            names: ["en": "Epidermis", "pl": "Naskórek", "de": "Oberhaut", "es": "Epidermis", "fr": "Épiderme", "he": "אפידרמיס"],
            functions: ["en": "Outermost protective layer of human skin", "pl": "Najbardziej zewnętrzna warstwa ochronna skóry", "de": "Äußerste Schutzschicht der menschlichen Haut", "es": "Capa externa protectora de la piel", "fr": "Couche externe protectrice de la peau", "he": "השכבה החיצונית המגינה של העור"],
            system: .integumentary, secondarySystems: [.sensory], region: .wholeBody, kind: .structure, level: .godlike
        )
    ]

    // MARK: - 51. Human Anatomy Generator

    func generateHumanAnatomy(level: GameLevel, maxTime: Double) -> Question {
        let pool = humanAnatomyPool(for: level)
        let item = pool.randomElement() ?? Self.anatomyStorage[0]
        return makeHumanAnatomyQuestion(from: item, level: level, maxTime: maxTime)
    }

    func makeHumanAnatomyQuestion(from item: AnatomyItem, level: GameLevel, maxTime: Double) -> Question {
        let sameSystemCount = Self.anatomyStorage.filter { $0.system == item.system && $0.key != item.key }.count
        let roll = Int.random(in: 0..<3)

        if roll == 2 && level.rawValue >= GameLevel.easy.rawValue && sameSystemCount >= 2 {
            return makeAnatomyMultiSelectQuestion(for: item, maxTime: maxTime)
        } else if roll == 1 {
            return makeAnatomySystemQuestion(for: item, maxTime: maxTime)
        } else {
            return makeAnatomyFunctionQuestion(for: item, level: level, maxTime: maxTime)
        }
    }

    private func makeAnatomyFunctionQuestion(for item: AnatomyItem, level: GameLevel, maxTime: Double) -> Question {
        let correctName = localizedAnatomyName(for: item)

        let sameKindSameLevel = Self.anatomyStorage
            .filter { $0.key != item.key && $0.kind == item.kind && $0.level == level }
            .shuffled()
        let sameSystem = Self.anatomyStorage
            .filter { $0.key != item.key && $0.system == item.system }
            .shuffled()
        let sameKind = Self.anatomyStorage
            .filter { $0.key != item.key && $0.kind == item.kind }
            .shuffled()
        let fallback = Self.anatomyStorage
            .filter { $0.key != item.key }
            .shuffled()

        let distractors = (sameKindSameLevel + sameSystem + sameKind + fallback).map { localizedAnatomyName(for: $0) }
        let options = makeStringOptions(correct: correctName, distractors: distractors)
        let correctIdx = options.firstIndex(of: correctName) ?? 0

        return Question(
            itemKey: item.key,
            text: localizedAnatomyFunction(for: item),
            subtext: NSLocalizedString("prompt_anatomy_by_function", comment: "Which organ or structure performs this role?"),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime
        )
    }

    private func makeAnatomySystemQuestion(for item: AnatomyItem, maxTime: Double) -> Question {
        let correctSystem = localizedBodySystem(for: item.system)
        let forbidden = item.allSystems

        let confusing = item.system.confusingSystems.filter { !forbidden.contains($0) }.shuffled()
        let rest = BodySystem.allCases.filter { !forbidden.contains($0) }.shuffled()
        let distractors = (confusing + rest).map { localizedBodySystem(for: $0) }

        let options = makeStringOptions(correct: correctSystem, distractors: distractors)
        let correctIdx = options.firstIndex(of: correctSystem) ?? 0

        return Question(
            itemKey: item.key,
            text: localizedAnatomyName(for: item),
            subtext: NSLocalizedString("prompt_anatomy_which_system", comment: "Which body system does this belong to?"),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime
        )
    }

    private func makeAnatomyMultiSelectQuestion(for item: AnatomyItem, maxTime: Double) -> Question {
        let targetSystem = item.system
        let matchingPool = Self.anatomyStorage
            .filter { $0.key != item.key && $0.allSystems.contains(targetSystem) }
            .shuffled()
        let nonMatchingConfusing = Self.anatomyStorage
            .filter {
                $0.key != item.key &&
                !$0.allSystems.contains(targetSystem) &&
                targetSystem.confusingSystems.contains($0.system)
            }
            .shuffled()
        let nonMatchingFallback = Self.anatomyStorage
            .filter { $0.key != item.key && !$0.allSystems.contains(targetSystem) }
            .shuffled()

        let maxPossibleCorrect = min(4, 1 + matchingPool.count)
        let weights: [Int]
        switch maxPossibleCorrect {
        case 1: weights = [1]
        case 2: weights = [1, 2]
        case 3: weights = [1, 2, 2, 3]
        default: weights = [1, 2, 2, 3, 3, 4]
        }
        let desiredCorrect = weights.randomElement() ?? 1

        var chosenCorrect: [AnatomyItem] = [item]
        var usedKeys = Set<String>([item.key])
        var usedLoc = Set<String>([localizedAnatomyName(for: item).lowercased()])

        for cand in matchingPool {
            if chosenCorrect.count >= desiredCorrect { break }
            let loc = localizedAnatomyName(for: cand).lowercased()
            if usedKeys.insert(cand.key).inserted && usedLoc.insert(loc).inserted {
                chosenCorrect.append(cand)
            }
        }

        let neededDistractors = 4 - chosenCorrect.count
        var chosenDistractors: [AnatomyItem] = []
        for cand in (nonMatchingConfusing + nonMatchingFallback) {
            if chosenDistractors.count >= neededDistractors { break }
            let loc = localizedAnatomyName(for: cand).lowercased()
            if usedKeys.insert(cand.key).inserted && usedLoc.insert(loc).inserted {
                chosenDistractors.append(cand)
            }
        }

        var combined: [(AnatomyItem, Bool)] = chosenCorrect.map { ($0, true) } + chosenDistractors.map { ($0, false) }
        combined.shuffle()

        let options = combined.map { localizedAnatomyName(for: $0.0) }
        var correctIndices = Set<Int>()
        for (idx, entry) in combined.enumerated() where entry.1 {
            correctIndices.insert(idx)
        }

        return Question(
            itemKey: item.key,
            text: localizedBodySystem(for: targetSystem),
            subtext: NSLocalizedString("prompt_anatomy_select_system", comment: "Select all parts of this body system"),
            options: options,
            correctIndex: correctIndices.sorted().first ?? 0,
            maxTime: maxTime * 1.25,
            interactionMode: .multiSelect(correctIndices: correctIndices)
        )
    }
}
