import Foundation

// MARK: - Safety, Hazard & Everyday Symbols Models (108 standardized symbols)

enum SafetySymbolFamily: String, CaseIterable, Equatable {
    case ghs
    case isoWarning
    case isoProhibition
    case isoMandatory
    case isoEmergency
    case recycling
    case laundryWash
    case laundryDry
    case laundryIronClean
    case shippingElectronics

    var titles: [String: String] {
        switch self {
        case .ghs:
            return ["en": "GHS Chemical Hazards", "pl": "Zagrożenia chemiczne GHS", "de": "GHS-Gefahrensymbole", "es": "Peligros químicos SGA", "fr": "Dangers chimiques SGH", "he": "מפגעים כימיים GHS"]
        case .isoWarning:
            return ["en": "Warning Signs (ISO 7010)", "pl": "Znaki ostrzegawcze (ISO 7010)", "de": "Warnzeichen (ISO 7010)", "es": "Señales de advertencia (ISO 7010)", "fr": "Panneaux d’avertissement (ISO 7010)", "he": "שלטי אזהרה (ISO 7010)"]
        case .isoProhibition:
            return ["en": "Prohibition Signs (ISO 7010)", "pl": "Znaki zakazu (ISO 7010)", "de": "Verbotszeichen (ISO 7010)", "es": "Señales de prohibición (ISO 7010)", "fr": "Panneaux d’interdiction (ISO 7010)", "he": "שלטי איסור (ISO 7010)"]
        case .isoMandatory:
            return ["en": "Mandatory PPE (ISO 7010)", "pl": "Znaki nakazu (ISO 7010)", "de": "Gebotszeichen (ISO 7010)", "es": "Obligación / EPI (ISO 7010)", "fr": "Panneaux d’obligation (ISO 7010)", "he": "שלטי חובה ומיגון (ISO 7010)"]
        case .isoEmergency:
            return ["en": "Emergency & Fire (ISO 7010)", "pl": "Ratunkowe i pożarowe (ISO 7010)", "de": "Rettung & Brandschutz (ISO 7010)", "es": "Emergencia e incendios (ISO 7010)", "fr": "Secours et incendie (ISO 7010)", "he": "חירום וכיבוי אש (ISO 7010)"]
        case .recycling:
            return ["en": "Recycling & Eco Codes", "pl": "Recykling i eko-kody", "de": "Recycling & Öko-Codes", "es": "Reciclaje y códigos eco", "fr": "Recyclage & éco-codes", "he": "מיחזור וקודים סביבתיים"]
        case .laundryWash:
            return ["en": "Laundry: Wash & Bleach", "pl": "Pranie i wybielanie", "de": "Wäsche: Waschen & Bleichen", "es": "Lavado y lejía", "fr": "Lavage & blanchiment", "he": "כביסה והלבנה"]
        case .laundryDry:
            return ["en": "Laundry: Drying", "pl": "Suszenie", "de": "Wäsche: Trocknen", "es": "Secado", "fr": "Séchage", "he": "ייבוש"]
        case .laundryIronClean:
            return ["en": "Laundry: Iron & Dry Clean", "pl": "Prasowanie i czyszczenie", "de": "Bügeln & Reinigung", "es": "Planchado y limpieza en seco", "fr": "Repassage & nettoyage à sec", "he": "גיהוץ וניקוי יבש"]
        case .shippingElectronics:
            return ["en": "Shipping & Electronics", "pl": "Transport i elektronika", "de": "Versand & Elektronik", "es": "Envío y electrónica", "fr": "Expédition & électronique", "he": "משלוח ואלקטרוניקה"]
        }
    }
}

enum SafetySymbolKind: String, CaseIterable, Equatable {
    // GHS (9)
    case safety_ghs_explosive
    case safety_ghs_flammable
    case safety_ghs_oxidizer
    case safety_ghs_gas
    case safety_ghs_corrosive
    case safety_ghs_toxic
    case safety_ghs_irritant
    case safety_ghs_health
    case safety_ghs_environment

    // ISO Warning (14)
    case safety_w_general
    case safety_w_radioactive
    case safety_w_laser
    case safety_w_non_ionizing
    case safety_w_magnetic
    case safety_w_biohazard
    case safety_w_cold
    case safety_w_slippery
    case safety_w_voltage
    case safety_w_hot
    case safety_w_autostart
    case safety_w_flammable
    case safety_w_crush_hands
    case safety_w_battery

    // ISO Prohibition (9)
    case safety_p_no_smoking
    case safety_p_no_flame
    case safety_p_no_pedestrians
    case safety_p_not_drinkable
    case safety_p_no_pacemaker
    case safety_p_do_not_touch
    case safety_p_no_water_extinguish
    case safety_p_no_phones
    case safety_p_no_photo

    // ISO Mandatory (6)
    case safety_m_ear
    case safety_m_eye
    case safety_m_gloves
    case safety_m_helmet
    case safety_m_mask
    case safety_m_wash_hands

    // ISO Emergency & Fire (5)
    case safety_e_exit
    case safety_e_first_aid
    case safety_e_assembly
    case safety_e_aed
    case safety_f_extinguisher

    // Recycling & Eco (19)
    case safety_rec_01_pet
    case safety_rec_02_hdpe
    case safety_rec_03_pvc
    case safety_rec_04_ldpe
    case safety_rec_05_pp
    case safety_rec_06_ps
    case safety_rec_07_other
    case safety_rec_20_pap
    case safety_rec_21_pap
    case safety_rec_40_fe
    case safety_rec_41_alu
    case safety_rec_70_gl
    case safety_rec_mobius
    case safety_rec_weee
    case safety_rec_tidy_man
    case safety_rec_green_dot
    case safety_rec_food_safe
    case safety_rec_pao_12m
    case safety_rec_compostable

    // Laundry Wash & Bleach (12)
    case safety_lw_normal
    case safety_lw_30
    case safety_lw_40
    case safety_lw_60
    case safety_lw_95
    case safety_lw_gentle
    case safety_lw_delicate
    case safety_lw_hand
    case safety_lw_no_wash
    case safety_lb_any
    case safety_lb_non_chlorine
    case safety_lb_no_bleach

    // Laundry Dry (9)
    case safety_ld_tumble
    case safety_ld_tumble_low
    case safety_ld_tumble_normal
    case safety_ld_no_tumble
    case safety_ld_line
    case safety_ld_flat
    case safety_ld_drip
    case safety_ld_shade
    case safety_ld_no_wring

    // Laundry Iron & Dry Clean (10)
    case safety_li_low
    case safety_li_med
    case safety_li_high
    case safety_li_no_iron
    case safety_li_no_steam
    case safety_lc_any_a
    case safety_lc_p
    case safety_lc_f
    case safety_lc_wet_w
    case safety_lc_no_dryclean

    // Shipping & Electronics (15)
    case safety_sh_fragile
    case safety_sh_this_way_up
    case safety_sh_keep_dry
    case safety_sh_keep_sun
    case safety_sh_no_hooks
    case safety_sh_center_gravity
    case safety_el_ce
    case safety_el_double_insulated
    case safety_el_indoor
    case safety_el_dc
    case safety_el_ac
    case safety_el_earth
    case safety_el_standby
    case safety_el_under_3
    case safety_el_estimated
}

struct SafetySymbolItem {
    let kind: SafetySymbolKind
    let family: SafetySymbolFamily
    let levels: Set<GameLevel>
    let names: [String: String]
    let notes: [String: String]

    var key: String { kind.rawValue }
}

// MARK: - Helper Factory

private func ssLoc(_ en: String, _ pl: String, _ de: String, _ es: String, _ fr: String, _ he: String) -> [String: String] {
    ["en": en, "pl": pl, "de": de, "es": es, "fr": fr, "he": he]
}

// MARK: - QuestionGenerator Extension

extension QuestionGenerator {

    private func safetyLangCode() -> String {
        let code = Locale.preferredLanguages.first?.lowercased() ?? "en"
        for lang in ["pl", "de", "es", "fr", "he", "en"] {
            if code.hasPrefix(lang) { return lang }
        }
        return "en"
    }

    private func safetyLocalized(_ key: String, fallback: String) -> String {
        let v = NSLocalizedString(key, comment: "")
        return v != key ? v : fallback
    }

    private func safetyFormat(_ key: String, fallback: String, _ args: CVarArg...) -> String {
        let template = safetyLocalized(key, fallback: fallback)
        return String(format: template, arguments: args)
    }

    func localizedSafetyName(for item: SafetySymbolItem) -> String {
        let lang = safetyLangCode()
        return item.names[lang] ?? item.names["en"] ?? item.key
    }

    func localizedSafetyNote(for item: SafetySymbolItem) -> String {
        let lang = safetyLangCode()
        return item.notes[lang] ?? item.notes["en"] ?? ""
    }

    func localizedSafetyFamily(_ family: SafetySymbolFamily) -> String {
        let lang = safetyLangCode()
        return family.titles[lang] ?? family.titles["en"] ?? family.rawValue
    }

    func localizedSafetyDetails(for item: SafetySymbolItem) -> [String] {
        let note = localizedSafetyNote(for: item)
        return note.isEmpty ? [] : [note]
    }

    // Complete 108-item catalog across 5 major symbol groups / 10 families
    private static let safetyCatalog: [SafetySymbolItem] = [
        // ── 1. GHS / CLP Chemical Hazards (9) ────────────────────────────────
        SafetySymbolItem(
            kind: .safety_ghs_explosive, family: .ghs, levels: [.easy, .ultimate],
            names: ssLoc("Explosive (GHS01)", "Wybuchowe (GHS01)", "Explosiv (GHS01)", "Explosivo (SGA01)", "Explosif (SGH01)", "נפיץ (GHS01)"),
            notes: ssLoc("Unstable explosives or substances that may explode by heat or shock.", "Substancje wybuchowe lub niestabilne pod wpływem ciepła albo wstrząsu.", "Explosive Stoffe oder Gemische.", "Explosivos inestables o sensibles al calor.", "Matières explosives ou instables.", "חומרים נפיצים או רגישים לחום וזעזוע.")
        ),
        SafetySymbolItem(
            kind: .safety_ghs_flammable, family: .ghs, levels: [.beginner, .easy],
            names: ssLoc("Flammable (GHS02)", "Łatwopalne (GHS02)", "Entzündbar (GHS02)", "Inflamable (SGA02)", "Inflammable (SGH02)", "דליק (GHS02)"),
            notes: ssLoc("Catches fire easily near sparks, flames, or heat.", "Łatwo zapala się od iskier, płomienia lub ciepła.", "Entzündet sich leicht bei Funken oder Hitze.", "Se inflama fácilmente con chispas o calor.", "S’enflamme facilement près d’une flamme.", "מתלקח בקלות מניצוצות, להבה או חום.")
        ),
        SafetySymbolItem(
            kind: .safety_ghs_oxidizer, family: .ghs, levels: [.medium, .ultimate, .godlike],
            names: ssLoc("Oxidizer (GHS03)", "Utleniające (GHS03)", "Oxidierend (GHS03)", "Comburente (SGA03)", "Comburant (SGH03)", "מחמצן (GHS03)"),
            notes: ssLoc("Supplies oxygen to intensify or start a fire (flame over O).", "Dostarcza tlen i podsyca pożar (płomień nad okręgiem).", "Kann Brand verursachen oder verstärken (Flamme über Kreis).", "Aporta oxígeno e intensifica incendios.", "Peut provoquer ou aggraver un incendie.", "מספק חמצן ומגביר בעירה (להבה מעל O).")
        ),
        SafetySymbolItem(
            kind: .safety_ghs_gas, family: .ghs, levels: [.medium, .ultimate],
            names: ssLoc("Compressed Gas (GHS04)", "Gaz pod ciśnieniem (GHS04)", "Gas unter Druck (GHS04)", "Gas a presión (SGA04)", "Gaz sous pression (SGH04)", "גז דחוס (GHS04)"),
            notes: ssLoc("Pressurized cylinder may explode if heated or punctured.", "Butla pod ciśnieniem może wybuchnąć po podgrzaniu.", "Behälter kann bei Erwärmung explodieren.", "Puede explotar si se calienta.", "Peut exploser sous l’effet de la chaleur.", "מיכל בלחץ שעלול להתפוצץ בחימום.")
        ),
        SafetySymbolItem(
            kind: .safety_ghs_corrosive, family: .ghs, levels: [.easy, .medium, .ultimate],
            names: ssLoc("Corrosive (GHS05)", "Żrące (GHS05)", "Ätzend (GHS05)", "Corrosivo (SGA05)", "Corrosif (SGH05)", "מאכל (GHS05)"),
            notes: ssLoc("Causes severe skin burns, eye damage, or metal corrosion.", "Powoduje poważne oparzenia skóry, oczu i korozję metali.", "Verursacht schwere Verätzungen oder Metallkorrosion.", "Causa quemaduras graves o corroe metales.", "Provoque de graves brûlures ou corrode les métaux.", "גורם לכוויות חמורות ומאכל מתכות.")
        ),
        SafetySymbolItem(
            kind: .safety_ghs_toxic, family: .ghs, levels: [.beginner, .easy],
            names: ssLoc("Acute Toxicity (GHS06)", "Silnie toksyczne (GHS06)", "Akute Toxizität (GHS06)", "Toxicidad aguda (SGA06)", "Toxicité aiguë (SGH06)", "רעיל ביותר (GHS06)"),
            notes: ssLoc("Fatal or severely toxic if swallowed, inhaled, or on skin.", "Śmiertelnie trujące po połknięciu, wdychaniu lub kontakcie ze skórą.", "Lebensgefahr bei Verschlucken, Einatmen oder Hautkontakt.", "Mortal o tóxico si se ingiere o inhala.", "Mortel en cas d’ingestion ou d’inhalation.", "קטלני או רעיל חמור בבליעה או שאיפה.")
        ),
        SafetySymbolItem(
            kind: .safety_ghs_irritant, family: .ghs, levels: [.easy, .medium, .ultimate, .godlike],
            names: ssLoc("Harmful / Irritant (GHS07)", "Drażniące / szkodliwe (GHS07)", "Reizend / Gesundheitsschädlich (GHS07)", "Irritante / Nocivo (SGA07)", "Irritant / Nocif (SGH07)", "מגרה / מזיק (GHS07)"),
            notes: ssLoc("Causes skin/eye irritation, allergies, or lower acute toxicity.", "Wywołuje podrażnienia skóry, oczu lub reakcje alergiczne.", "Verursacht Haut- oder Augenreizungen.", "Causa irritación leve o alergias.", "Provoque une irritation cutanée ou oculaire.", "גורם לגירוי עור/עיניים או אלרגיה.")
        ),
        SafetySymbolItem(
            kind: .safety_ghs_health, family: .ghs, levels: [.medium, .ultimate, .godlike],
            names: ssLoc("Serious Health Hazard (GHS08)", "Poważne zagrożenie zdrowia (GHS08)", "Ernste Gesundheitsgefahr (GHS08)", "Peligro grave para la salud (SGA08)", "Danger grave pour la santé (SGH08)", "סכנה חמורה לבריאות (GHS08)"),
            notes: ssLoc("Long-term risks such as carcinogenicity or organ damage.", "Długotrwałe skutki: rakotwórczość lub uszkodzenia narządów.", "Kann Krebs erzeugen oder Organe schädigen.", "Puede provocar cáncer o daño orgánico.", "Peut provoquer le cancer ou léser des organes.", "סיכון ארוך טווח כגון סרטן או פגיעה באיברים.")
        ),
        SafetySymbolItem(
            kind: .safety_ghs_environment, family: .ghs, levels: [.easy, .ultimate],
            names: ssLoc("Environmental Hazard (GHS09)", "Zagrożenie środowiska (GHS09)", "Umweltgefährdend (GHS09)", "Peligro ambiental (SGA09)", "Danger environnement (SGH09)", "מסוכן לסביבה (GHS09)"),
            notes: ssLoc("Toxic to aquatic life with long-lasting effects.", "Toksyczne dla organizmów wodnych i środowiska.", "Giftig für Wasserorganismen.", "Tóxico para la vida acuática.", "Toxique pour les organismes aquatiques.", "רעיל לחיים במים ולסביבה.")
        ),

        // ── 2. ISO 7010 Warning Signs (14) ───────────────────────────────────
        SafetySymbolItem(
            kind: .safety_w_general, family: .isoWarning, levels: [.beginner],
            names: ssLoc("General Warning", "Ogólne ostrzeżenie", "Allgemeines Warnzeichen", "Advertencia general", "Avertissement général", "אזהרה כללית"),
            notes: ssLoc("ISO W001: alerts you to an unspecified hazard.", "ISO W001: ogólne ostrzeżenie przed niebezpieczeństwem.", "ISO W001: weist auf eine allgemeine Gefahr hin.", "ISO W001: alerta sobre un peligro general.", "ISO W001 : alerte d’un danger général.", "ISO W001: אזהרה מפני סכנה כללית.")
        ),
        SafetySymbolItem(
            kind: .safety_w_radioactive, family: .isoWarning, levels: [.medium],
            names: ssLoc("Radioactive Material", "Promieniowanie jonizujące", "Radioaktive Stoffe", "Material radiactivo", "Matière radioactive", "חומר רדיואקטיבי"),
            notes: ssLoc("ISO W003: ionizing radiation hazard trefoil.", "ISO W003: zagrożenie promieniowaniem jonizującym.", "ISO W003: Gefahr durch ionisierende Strahlung.", "ISO W003: peligro de radiación ionizante.", "ISO W003 : danger de rayonnement ionisant.", "ISO W003: סכנת קרינה מייננת.")
        ),
        SafetySymbolItem(
            kind: .safety_w_laser, family: .isoWarning, levels: [.medium, .hard, .godlike],
            names: ssLoc("Laser Beam", "Wiązka laserowa", "Laserstrahl", "Rayo láser", "Rayon laser", "קרן לייזר"),
            notes: ssLoc("ISO W004: risk of eye or skin injury from laser radiation.", "ISO W004: ryzyko uszkodzenia wzroku przez laser.", "ISO W004: Augengefahr durch Laserstrahlung.", "ISO W004: riesgo ocular por radiación láser.", "ISO W004 : risque oculaire lié au laser.", "ISO W004: סכנת פגיעה לעין מקרן לייזר.")
        ),
        SafetySymbolItem(
            kind: .safety_w_non_ionizing, family: .isoWarning, levels: [.hard, .ultimate, .godlike],
            names: ssLoc("Non-Ionizing Radiation", "Promieniowanie niejonizujące", "Nichtionisierende Strahlung", "Radiación no ionizante", "Rayonnement non ionisant", "קרינה בלתי מייננת"),
            notes: ssLoc("ISO W005: strong RF, microwave, or UV radiation field.", "ISO W005: silne pole fal radiowych, mikrofal lub UV.", "ISO W005: starke HF-, Mikrowellen- oder UV-Strahlung.", "ISO W005: campos de radiofrecuencia o UV.", "ISO W005 : champs radiofréquences ou UV.", "ISO W005: קרינת רדיו, מיקרוגל או UV.")
        ),
        SafetySymbolItem(
            kind: .safety_w_magnetic, family: .isoWarning, levels: [.medium, .hard, .godlike],
            names: ssLoc("Strong Magnetic Field", "Silne pole magnetyczne", "Starkes Magnetfeld", "Campo magnético fuerte", "Champ magnétique intense", "שדה מגנטי חזק"),
            notes: ssLoc("ISO W006: pulls metal objects; risk to medical implants.", "ISO W006: przyciąga metale; groźne dla implantów.", "ISO W006: zieht Metall an; Gefahr für Implantate.", "ISO W006: atrae metales y afecta implantes.", "ISO W006 : attire le métal, risque d’implants.", "ISO W006: מושך מתכות ומסכן שתלים.")
        ),
        SafetySymbolItem(
            kind: .safety_w_biohazard, family: .isoWarning, levels: [.medium],
            names: ssLoc("Biological Hazard", "Zagrożenie biologiczne", "Biogefährdung", "Riesgo biológico", "Risque biologique", "סיכון ביולוגי"),
            notes: ssLoc("ISO W009: infectious agents, blood, or medical waste.", "ISO W009: patogeny zakaźne lub odpady medyczne.", "ISO W009: Infektionserreger oder medizinischer Abfall.", "ISO W009: agentes infecciosos o residuos médicos.", "ISO W009 : agents infectieux ou déchets médicaux.", "ISO W009: חומרים מדבקים או פסולת רפואית.")
        ),
        SafetySymbolItem(
            kind: .safety_w_cold, family: .isoWarning, levels: [.easy],
            names: ssLoc("Low Temperature / Freezing", "Niska temperatura / mróz", "Tiefe Temperatur / Kälte", "Baja temperatura / Frío", "Basse température / Gel", "טמפרטורה נמוכה / קיפאון"),
            notes: ssLoc("ISO W010: frostbite or cold-surface hazard.", "ISO W010: ryzyko odmrożeń i zimnych powierzchni.", "ISO W010: Gefahr durch Kälte oder Vereisung.", "ISO W010: riesgo de congelación.", "ISO W010 : risque de gelure.", "ISO W010: סכנת כוויות קור או קיפאון.")
        ),
        SafetySymbolItem(
            kind: .safety_w_slippery, family: .isoWarning, levels: [.beginner],
            names: ssLoc("Slippery Surface", "Śliska powierzchnia", "Rutschige Oberfläche", "Superficie resbaladiza", "Surface glissante", "משטח חלקלק"),
            notes: ssLoc("ISO W011: wet, icy, or freshly waxed floor.", "ISO W011: mokra, oblodzona lub śliska podłoga.", "ISO W011: Rutschgefahr auf nassem Boden.", "ISO W011: suelo mojado o resbaladizo.", "ISO W011 : sol humide ou glissant.", "ISO W011: רצפה רטובה או חלקה.")
        ),
        SafetySymbolItem(
            kind: .safety_w_voltage, family: .isoWarning, levels: [.beginner, .easy],
            names: ssLoc("High Voltage / Electricity", "Wysokie napięcie / prąd", "Hochspannung / Strom", "Alta tensión / Electricidad", "Haute tension / Électricité", "מתח גבוה / חשמל"),
            notes: ssLoc("ISO W012: electric shock danger.", "ISO W012: niebezpieczeństwo porażenia prądem.", "ISO W012: Warnung vor elektrischer Spannung.", "ISO W012: peligro de descarga eléctrica.", "ISO W012 : danger de choc électrique.", "ISO W012: סכנת התחשמלות.")
        ),
        SafetySymbolItem(
            kind: .safety_w_hot, family: .isoWarning, levels: [.easy],
            names: ssLoc("Hot Surface", "Gorąca powierzchnia", "Heiße Oberfläche", "Superficie caliente", "Surface chaude", "משטח חם"),
            notes: ssLoc("ISO W017: burn risk on contact.", "ISO W017: ryzyko poparzenia przy dotknięciu.", "ISO W017: Verbrennungsgefahr bei Berührung.", "ISO W017: riesgo de quemadura al tocar.", "ISO W017 : risque de brûlure au toucher.", "ISO W017: סכנת כוויה במגע.")
        ),
        SafetySymbolItem(
            kind: .safety_w_autostart, family: .isoWarning, levels: [.hard, .godlike],
            names: ssLoc("Automatic Start-Up", "Automatyczny rozruch", "Automatischer Anlauf", "Arranque automático", "Démarrage automatique", "הפעלה אוטומטית"),
            notes: ssLoc("ISO W018: machinery can start moving without warning.", "ISO W018: maszyna może ruszyć bez ostrzeżenia.", "ISO W018: Maschine kann unerwartet anlaufen.", "ISO W018: la máquina puede arrancar sola.", "ISO W018 : la machine peut démarrer seule.", "ISO W018: מכונה עלולה לפעול ללא אזהרה.")
        ),
        SafetySymbolItem(
            kind: .safety_w_flammable, family: .isoWarning, levels: [.hard, .ultimate],
            names: ssLoc("Flammable Material (ISO)", "Materiał łatwopalny (ISO)", "Feuergefährlicher Stoff (ISO)", "Material inflamable (ISO)", "Matière inflammable (ISO)", "חומר דליק (ISO)"),
            notes: ssLoc("ISO W021: triangular workplace warning for fire hazard.", "ISO W021: trójkątny znak ostrzegający przed ogniem.", "ISO W021: Warnung vor feuergefährlichen Stoffen.", "ISO W021: advertencia de material inflamable.", "ISO W021 : panneau triangle incendie.", "ISO W021: תמרור משולש לחומר דליק.")
        ),
        SafetySymbolItem(
            kind: .safety_w_crush_hands, family: .isoWarning, levels: [.hard, .godlike],
            names: ssLoc("Crushing of Hands", "Zgniecenie rąk", "Handquetsche", "Aplastamiento de manos", "Écrasement des mains", "מחיצת ידיים"),
            notes: ssLoc("ISO W024: keep hands clear of closing parts.", "ISO W024: uważaj na zamykające się elementy.", "ISO W024: Hände von Quetschstellen fernhalten.", "ISO W024: peligro de atrapamiento manual.", "ISO W024 : risque d’écrasement des mains.", "ISO W024: סכנת לכידה ומחיצת ידיים.")
        ),
        SafetySymbolItem(
            kind: .safety_w_battery, family: .isoWarning, levels: [.hard],
            names: ssLoc("Battery Charging Hazard", "Zagrożenie ładowania akumulatora", "Gefahr beim Batterieladen", "Peligro al cargar baterías", "Danger de charge de batterie", "סכנת טעינת סוללה"),
            notes: ssLoc("ISO W026: explosive gases or electrical risk during charging.", "ISO W026: gazy lub zwarcie podczas ładowania akumulatorów.", "ISO W026: Explosions- oder Stromgefahr beim Laden.", "ISO W026: gases explosivos o riesgo eléctrico.", "ISO W026 : risque lié à la charge.", "ISO W026: סכנת גזים או קצר בזמן טעינה.")
        ),

        // ── 3. ISO 7010 Prohibition Signs (9) ────────────────────────────────
        SafetySymbolItem(
            kind: .safety_p_no_smoking, family: .isoProhibition, levels: [.beginner, .easy],
            names: ssLoc("No Smoking", "Zakaz palenia", "Rauchen verboten", "Prohibido fumar", "Défense de fumer", "אין עישון"),
            notes: ssLoc("ISO P002: smoking is prohibited here.", "ISO P002: palenie tytoniu jest zabronione.", "ISO P002: Rauchen ist untersagt.", "ISO P002: prohibido fumar.", "ISO P002 : interdit de fumer.", "ISO P002: העישון אסור במקום זה.")
        ),
        SafetySymbolItem(
            kind: .safety_p_no_flame, family: .isoProhibition, levels: [.easy],
            names: ssLoc("No Open Flame", "Zakaz otwartego ognia", "Feuer und offenes Licht verboten", "Prohibido llama abierta", "Flamme nue interdite", "אסורה להבה גלויה"),
            notes: ssLoc("ISO P003: matches, lighters, and flames prohibited.", "ISO P003: zakaz używania ognia i zapalniczek.", "ISO P003: keine Streichhölzer oder Flammen.", "ISO P003: prohibido fuego o chispas.", "ISO P003 : flammes et briquets interdits.", "ISO P003: אין להדליק אש או מצתים.")
        ),
        SafetySymbolItem(
            kind: .safety_p_no_pedestrians, family: .isoProhibition, levels: [.medium],
            names: ssLoc("No Pedestrians", "Zakaz ruchu pieszych", "Für Fußgänger verboten", "Prohibido peatones", "Accès interdit aux piétons", "אין כניסה להולכי רגל"),
            notes: ssLoc("ISO P004: pedestrian entry prohibited.", "ISO P004: zakaz wstępu dla pieszych.", "ISO P004: Zutritt für Fußgänger untersagt.", "ISO P004: paso prohibido a peatones.", "ISO P004 : accès interdit aux piétons.", "ISO P004: הכניסה להולכי רגל אסורה.")
        ),
        SafetySymbolItem(
            kind: .safety_p_not_drinkable, family: .isoProhibition, levels: [.easy],
            names: ssLoc("Not Drinkable Water", "Woda niezdatna do picia", "Kein Trinkwasser", "Agua no potable", "Eau non potable", "מים לא לשתייה"),
            notes: ssLoc("ISO P005: do not drink from this tap or source.", "ISO P005: nie pić wody z tego źródła.", "ISO P005: Wasser ist nicht zum Trinken geeignet.", "ISO P005: no beber de este grifo.", "ISO P005 : ne pas boire cette eau.", "ISO P005: אין לשתות מברז זה.")
        ),
        SafetySymbolItem(
            kind: .safety_p_no_pacemaker, family: .isoProhibition, levels: [.hard, .godlike],
            names: ssLoc("No Access: Pacemakers", "Zakaz dla osób z rozrusznikiem", "Kein Zutritt für Herzschrittmacher", "Prohibido marcapasos", "Interdit aux pacemakers", "אסור לבעלי קוצב לב"),
            notes: ssLoc("ISO P007: electromagnetic fields may disrupt implants.", "ISO W007: pole magnetyczne może zakłócić rozrusznik.", "ISO P007: Magnetfelder gefährden Implantate.", "ISO P007: campos afectan implantes cardíacos.", "ISO P007 : champs dangereux pour implants.", "ISO P007: שדות מגנטיים מסכנים קוצב לב.")
        ),
        SafetySymbolItem(
            kind: .safety_p_do_not_touch, family: .isoProhibition, levels: [.easy],
            names: ssLoc("Do Not Touch", "Nie dotykać", "Nicht berühren", "No tocar", "Ne pas toucher", "אסור לגעת"),
            notes: ssLoc("ISO P010: hot, sharp, or energized surface.", "ISO P010: powierzchnia gorąca, ostra lub pod napięciem.", "ISO P010: Berührung untersagt.", "ISO P010: prohibido tocar.", "ISO P010 : interdit de toucher.", "ISO P010: אין לגעת במשטח.")
        ),
        SafetySymbolItem(
            kind: .safety_p_no_water_extinguish, family: .isoProhibition, levels: [.medium, .godlike],
            names: ssLoc("Do Not Extinguish with Water", "Nie gasić wodą", "Nicht mit Wasser löschen", "No apagar con agua", "Ne pas éteindre avec de l’eau", "אין לכבות במים"),
            notes: ssLoc("ISO P011: electrical, oil, or reactive metal fires.", "ISO P011: pożary elektryczne, olejowe lub metali.", "ISO P011: bei Elektro-, Öl- oder Metallbränden.", "ISO P011: incendios eléctricos o de aceite.", "ISO P011 : feux électriques ou d’huile.", "ISO P011: שריפות חשמל, שמן או מתכת.")
        ),
        SafetySymbolItem(
            kind: .safety_p_no_phones, family: .isoProhibition, levels: [.easy],
            names: ssLoc("No Mobile Phones", "Zakaz używania telefonów", "Mobiltelefone verboten", "Prohibido móviles", "Téléphones interdits", "אין להשתמש בטלפונים"),
            notes: ssLoc("ISO P013: switch off phones in sensitive zones.", "ISO P013: wyłącz telefon w strefie wrażliwej.", "ISO P013: Handys ausschalten.", "ISO P013: apagar teléfonos móviles.", "ISO P013 : éteindre les téléphones.", "ISO P013: יש לכבות טלפון נייד.")
        ),
        SafetySymbolItem(
            kind: .safety_p_no_photo, family: .isoProhibition, levels: [.easy],
            names: ssLoc("No Photography", "Zakaz fotografowania", "Fotografieren verboten", "Prohibido hacer fotos", "Photos interdites", "אסור לצלם"),
            notes: ssLoc("ISO P029: cameras prohibited here.", "ISO P029: używanie aparatów jest zabronione.", "ISO P029: Kameras sind hier verboten.", "ISO P029: prohibido usar cámaras.", "ISO P029 : appareils photo interdits.", "ISO P029: הצילום אסור במקום זה.")
        ),

        // ── 4. ISO 7010 Mandatory PPE (6) ────────────────────────────────────
        SafetySymbolItem(
            kind: .safety_m_ear, family: .isoMandatory, levels: [.easy],
            names: ssLoc("Wear Ear Protection", "Stosuj ochronę słuchu", "Gehörschutz tragen", "Usar protección auditiva", "Protection auditive obligatoire", "חובת מיגון שמיעה"),
            notes: ssLoc("ISO M003: high-noise area requiring earplugs or earmuffs.", "ISO M003: strefa hałasu wymagająca ochronników słuchu.", "ISO M003: Lärmbereich – Gehörschutz nötig.", "ISO M003: zona de ruido elevado.", "ISO M003 : zone bruyante.", "ISO M003: אזור רועש הדורש אטמים או אוזניות.")
        ),
        SafetySymbolItem(
            kind: .safety_m_eye, family: .isoMandatory, levels: [.easy],
            names: ssLoc("Wear Eye Protection", "Stosuj ochronę oczu", "Augenschutz tragen", "Usar protección ocular", "Lunettes de protection", "חובת משקפי מגן"),
            notes: ssLoc("ISO M004: safety goggles required.", "ISO M004: wymagane okulary ochronne.", "ISO M004: Schutzbrille erforderlich.", "ISO M004: gafas de seguridad obligatorias.", "ISO M004 : lunettes de sécurité requises.", "ISO M004: חובה להרכיב משקפי מגן.")
        ),
        SafetySymbolItem(
            kind: .safety_m_gloves, family: .isoMandatory, levels: [.easy],
            names: ssLoc("Wear Protective Gloves", "Stosuj rękawice ochronne", "Schutzhandschuhe tragen", "Usar guantes de protección", "Gants de protection", "חובת כפפות מגן"),
            notes: ssLoc("ISO M009: protect hands from chemicals, heat, or cuts.", "ISO M009: chroń dłonie przed chemią lub przecięciem.", "ISO M009: Handschutz gegen Schnitte oder Chemie.", "ISO M009: proteger manos contra riesgos.", "ISO M009 : gants obligatoires.", "ISO M009: חובה לעטות כפפות מגן.")
        ),
        SafetySymbolItem(
            kind: .safety_m_helmet, family: .isoMandatory, levels: [.easy],
            names: ssLoc("Wear Head Protection", "Stosuj kask ochronny", "Kopfschutz tragen", "Usar casco de seguridad", "Casque obligatoire", "חובת קסדת מגן"),
            notes: ssLoc("ISO M014: hard hat required against falling objects.", "ISO M014: kask chroniący przed spadającymi przedmiotami.", "ISO M014: Schutzhelm erforderlich.", "ISO M014: casco contra caída de objetos.", "ISO M014 : casque de chantier requis.", "ISO M014: חובה לחבוש קסדת בטיחות.")
        ),
        SafetySymbolItem(
            kind: .safety_m_mask, family: .isoMandatory, levels: [.easy, .medium],
            names: ssLoc("Wear Face Mask / Respirator", "Stosuj maskę ochronną", "Atemschutz tragen", "Usar mascarilla", "Masque respiratoire", "חובת מסכת מגן"),
            notes: ssLoc("ISO M017: dust, fumes, or airborne hazard protection.", "ISO M017: ochrona przed pyłem i oparami.", "ISO M017: Schutz vor Staub oder Dämpfen.", "ISO M017: protección contra polvo o vapores.", "ISO M017 : protection contre poussières.", "ISO M017: הגנה מאבק או אדים.")
        ),
        SafetySymbolItem(
            kind: .safety_m_wash_hands, family: .isoMandatory, levels: [.easy],
            names: ssLoc("Wash Hands", "Umyj ręce", "Hände waschen", "Lavarse las manos", "Se laver les mains", "חובה לשטוף ידיים"),
            notes: ssLoc("ISO M011: hygiene rule before eating or leaving lab.", "ISO M011: zasada higieny rąk.", "ISO M011: Hygienevorschrift.", "ISO M011: norma de higiene de manos.", "ISO M011 : règle d’hygiène.", "ISO M011: חובת שמירה על היגיינת ידיים.")
        ),

        // ── 5. ISO 7010 Emergency & Fire (5) ─────────────────────────────────
        SafetySymbolItem(
            kind: .safety_e_exit, family: .isoEmergency, levels: [.beginner],
            names: ssLoc("Emergency Exit", "Wyjście ewakuacyjne", "Notausgang", "Salida de emergencia", "Issue de secours", "יציאת חירום"),
            notes: ssLoc("ISO E001: fastest escape route.", "ISO E001: droga ewakuacyjna.", "ISO E001: kennzeichnet den Fluchtweg.", "ISO E001: ruta de evacuación.", "ISO E001 : sortie d’évacuation.", "ISO E001: נתיב מילוט.")
        ),
        SafetySymbolItem(
            kind: .safety_e_first_aid, family: .isoEmergency, levels: [.beginner, .easy],
            names: ssLoc("First Aid", "Pierwsza pomoc", "Erste Hilfe", "Primeros auxilios", "Premiers secours", "עזרה ראשונה"),
            notes: ssLoc("ISO E003: location of first aid kit or medical station.", "ISO E003: punkt apteczki i pierwszej pomocy.", "ISO E003: Verbandkasten oder Sanitätsraum.", "ISO E003: botiquín o puesto médico.", "ISO E003 : trousse de secours.", "ISO E003: ערכת עזרה ראשונה.")
        ),
        SafetySymbolItem(
            kind: .safety_e_assembly, family: .isoEmergency, levels: [.medium],
            names: ssLoc("Assembly Point", "Punkt zbiórki", "Sammelstelle", "Punto de encuentro", "Point de rassemblement", "נקודת כינוס"),
            notes: ssLoc("ISO E007: safe outdoor gathering spot during evacuation.", "ISO E007: bezpieczne miejsce zbiórki podczas ewakuacji.", "ISO E007: sicherer Sammelplatz bei Evakuierung.", "ISO E007: lugar seguro tras evacuar.", "ISO E007 : lieu de rassemblement sûr.", "ISO E007: נקודת מפגש בטוחה בעת פינוי.")
        ),
        SafetySymbolItem(
            kind: .safety_e_aed, family: .isoEmergency, levels: [.medium],
            names: ssLoc("Defibrillator (AED)", "Defibrylator (AED)", "Defibrillator (AED)", "Desfibrilador (DEA)", "Défibrillateur (DAE)", "דפיברילטור (AED)"),
            notes: ssLoc("ISO E010: automated external defibrillator location.", "ISO E010: lokalizacja defibrylatora AED.", "ISO E010: Standort des Herzdefibrillators.", "ISO E010: ubicación del desfibrilador.", "ISO E010 : emplacement du défibrillateur.", "ISO E010: מיקום מכשיר החייאה AED.")
        ),
        SafetySymbolItem(
            kind: .safety_f_extinguisher, family: .isoEmergency, levels: [.beginner],
            names: ssLoc("Fire Extinguisher", "Gaśnica", "Feuerlöscher", "Extintor", "Extincteur", "מטף כיבוי"),
            notes: ssLoc("ISO F001: red square marks firefighting equipment.", "ISO F001: czerwony kwadrat oznacza sprzęt gaśniczy.", "ISO F001: rotes Quadrat kennzeichnet Löschmittel.", "ISO F001: cuadro rojo para equipos contra incendio.", "ISO F001 : carré rouge incendie.", "ISO F001: ריבוע אדום לציוד כיבוי אש.")
        ),

        // ── 6. Recycling, Resin & Eco Codes (19) ─────────────────────────────
        SafetySymbolItem(
            kind: .safety_rec_01_pet, family: .recycling, levels: [.medium, .ultimate],
            names: ssLoc("01 PET (Plastic Bottles)", "01 PET (butelki plastikowe)", "01 PET (Getränkeflaschen)", "01 PET (botellas)", "01 PET (bouteilles)", "01 PET (בקבוקי פלסטיק)"),
            notes: ssLoc("Polyethylene terephthalate — widely recycled clear bottles.", "Politereftalan etylenu — butelki i opakowania spożywcze.", "Polyethylenterephthalat — gut recycelbar.", "Polietileno tereftalato — fácil de reciclar.", "Polytéréphtalate d’éthylène — très recyclable.", "פוליאתילן טרפתאלט — בקבוקים שקופים למיחזור.")
        ),
        SafetySymbolItem(
            kind: .safety_rec_02_hdpe, family: .recycling, levels: [.medium, .ultimate],
            names: ssLoc("02 HDPE (Rigid Containers)", "02 HDPE (sztywne pojemniki)", "02 HDPE (Hartplastik)", "02 HDPE (envases rígidos)", "02 HDPE (flacons rigides)", "02 HDPE (מיכלים קשיחים)"),
            notes: ssLoc("High-density polyethylene — milk jugs, shampoo bottles.", "Polietylen wysokiej gęstości — butelki po chemii i mleku.", "Polyethylen hoher Dichte — Milchkannen, Shampoo.", "Polietileno de alta densidad — botes de champú.", "Polyéthylène haute densité — bidons, flacons.", "פוליאתילן בצפיפות גבוהה — מיכלי חלב ושמפו.")
        ),
        SafetySymbolItem(
            kind: .safety_rec_03_pvc, family: .recycling, levels: [.hard, .ultimate, .godlike],
            names: ssLoc("03 PVC (Vinyl / Pipes)", "03 PVC (winyl / rury)", "03 PVC (Vinyl / Rohre)", "03 PVC (vinilo / tuberías)", "03 PVC (vinyle / tuyaux)", "03 PVC (ויניל / צנרת)"),
            notes: ssLoc("Polyvinyl chloride — pipes, cables, blister packs; rarely recycled.", "Polichlorek winylu — rury, kable; rzadko poddawany recyklingowi.", "Polyvinylchlorid — Rohre, Kabel.", "Policloruro de vinilo — rara vez reciclado.", "Polychlorure de vinyle — peu recyclable.", "פוליוויניל כלוריד — כמעט אינו ממוחזר.")
        ),
        SafetySymbolItem(
            kind: .safety_rec_04_ldpe, family: .recycling, levels: [.hard, .ultimate, .godlike],
            names: ssLoc("04 LDPE (Soft Films / Bags)", "04 LDPE (folia / torby)", "04 LDPE (Folien / Tüten)", "04 LDPE (bolsas suaves)", "04 LDPE (sacs souples)", "04 LDPE (שקיות וניילון)"),
            notes: ssLoc("Low-density polyethylene — grocery bags and shrink wrap.", "Polietylen niskiej gęstości — reklamówki i folie.", "Polyethylen niedriger Dichte — Folien.", "Polietileno de baja densidad — envolturas.", "Polyéthylène basse densité — films souples.", "פוליאתילן בצפיפות נמוכה — שקיות ועטיפות.")
        ),
        SafetySymbolItem(
            kind: .safety_rec_05_pp, family: .recycling, levels: [.medium, .hard, .ultimate],
            names: ssLoc("05 PP (Polypropylene)", "05 PP (polipropylen)", "05 PP (Polypropylen)", "05 PP (polipropileno)", "05 PP (polypropylène)", "05 PP (פוליפרופילן)"),
            notes: ssLoc("Heat-resistant plastic — yogurt tubs, bottle caps, containers.", "Odporny na ciepło — kubki po jogurtach, nakrętki.", "Hitzebeständig — Joghurtbecher, Deckel.", "Resistente al calor — envases de yogur.", "Résistant à la chaleur — pots de yaourt.", "עמיד בחום — גביעי יוגורט ופקקים.")
        ),
        SafetySymbolItem(
            kind: .safety_rec_06_ps, family: .recycling, levels: [.hard, .ultimate, .godlike],
            names: ssLoc("06 PS (Polystyrene / Foam)", "06 PS (polistyren / styropian)", "06 PS (Polystyrol / Styropor)", "06 PS (poliestireno)", "06 PS (polystyrène)", "06 PS (פוליסטירן / קלקר)"),
            notes: ssLoc("Disposable cups, foam trays; hard to recycle.", "Kubki jednorazowe i tacki styropianowe; trudny recykling.", "Einwegbecher und Schaumverpackung.", "Vasos desechables y espuma; difícil reciclar.", "Barquettes et mousse ; peu recyclable.", "כוסות וקלקר חד-פעמי; קשה למיחזור.")
        ),
        SafetySymbolItem(
            kind: .safety_rec_07_other, family: .recycling, levels: [.hard, .ultimate],
            names: ssLoc("07 OTHER (Mixed Plastics)", "07 OTHER (inne tworzywa)", "07 OTHER (Sonstige Kunststoffe)", "07 OTHER (otros plásticos)", "07 OTHER (autres plastiques)", "07 OTHER (פלסטיק אחר)"),
            notes: ssLoc("Polycarbonate, bioplastics, or multi-layer plastics.", "Poliwęglan, bioplastiki lub tworzywa wielowarstwowe.", "Polycarbonat, Biokunststoffe oder Verbundstoffe.", "Policarbonato o plásticos multicapa.", "Polycarbonate ou plastiques multicouches.", "פוליקרבונט או תערובות פלסטיק.")
        ),
        SafetySymbolItem(
            kind: .safety_rec_20_pap, family: .recycling, levels: [.ultimate, .godlike],
            names: ssLoc("20 PAP (Corrugated Cardboard)", "20 PAP (tektura falista)", "20 PAP (Wellpappe)", "20 PAP (cartón ondulado)", "20 PAP (carton ondulé)", "20 PAP (קרטון גלי)"),
            notes: ssLoc("EU code 20 PAP: shipping boxes and corrugated board.", "Kod UE 20 PAP: pudła wysyłkowe z tektury falistej.", "EU-Code 20 PAP: Versandkartons.", "Código UE 20 PAP: cajas de cartón.", "Code UE 20 PAP : carton ondulé.", "קוד 20 PAP: ארגזי משלוח מקרטון גלי.")
        ),
        SafetySymbolItem(
            kind: .safety_rec_21_pap, family: .recycling, levels: [.ultimate, .godlike],
            names: ssLoc("21 PAP (Paperboard)", "21 PAP (karton / tektura lita)", "21 PAP (Kartonage)", "21 PAP (cartulina)", "21 PAP (carton plat)", "21 PAP (קרטון דק)"),
            notes: ssLoc("EU code 21 PAP: cereal boxes and non-corrugated board.", "Kod UE 21 PAP: pudełka po płatkach i kartoniki.", "EU-Code 21 PAP: Faltschachteln.", "Código UE 21 PAP: cajas finas de cartón.", "Code UE 21 PAP : boîtes de céréales.", "קוד 21 PAP: קופסאות קרטון דקות.")
        ),
        SafetySymbolItem(
            kind: .safety_rec_40_fe, family: .recycling, levels: [.ultimate, .godlike],
            names: ssLoc("40 FE (Steel)", "40 FE (stal)", "40 FE (Stahl / Weißblech)", "40 FE (acero)", "40 FE (acier)", "40 FE (פלדה)"),
            notes: ssLoc("EU code 40 FE: tin cans and steel packaging.", "Kod UE 40 FE: puszki stalowe i konserwy.", "EU-Code 40 FE: Konservendosen.", "Código UE 40 FE: latas de acero.", "Code UE 40 FE : boîtes en acier.", "קוד 40 FE: קופסאות שימורים מפלדה.")
        ),
        SafetySymbolItem(
            kind: .safety_rec_41_alu, family: .recycling, levels: [.ultimate, .godlike],
            names: ssLoc("41 ALU (Aluminum)", "41 ALU (aluminium)", "41 ALU (Aluminium)", "41 ALU (aluminio)", "41 ALU (aluminium)", "41 ALU (אלומיניום)"),
            notes: ssLoc("EU code 41 ALU: drink cans and foil packaging.", "Kod UE 41 ALU: puszki aluminiowe i folia.", "EU-Code 41 ALU: Getränkedosen, Alufolie.", "Código UE 41 ALU: latas y papel aluminio.", "Code UE 41 ALU : canettes et aluminium.", "קוד 41 ALU: פחיות ונייר אלומיניום.")
        ),
        SafetySymbolItem(
            kind: .safety_rec_70_gl, family: .recycling, levels: [.ultimate, .godlike],
            names: ssLoc("70 GL (Clear Glass)", "70 GL (szkło bezbarwne)", "70 GL (Klarglas)", "70 GL (vidrio incoloro)", "70 GL (verre incolore)", "70 GL (זכוכית שקופה)"),
            notes: ssLoc("EU code 70 GL: transparent colorless glass bottles/jars.", "Kod UE 70 GL: bezbarwne słoiki i butelki szklane.", "EU-Code 70 GL: durchsichtige Glasbehälter.", "Código UE 70 GL: frascos transparentes.", "Code UE 70 GL : verre transparent.", "קוד 70 GL: בקבוקים וצנצנות זכוכית שקופה.")
        ),
        SafetySymbolItem(
            kind: .safety_rec_mobius, family: .recycling, levels: [.beginner],
            names: ssLoc("Recyclable (Möbius Loop)", "Nadaje się do recyklingu", "Recycelbar (Möbiusschleife)", "Reciclable (anillo de Möbius)", "Recyclable (ruban de Möbius)", "ניתן למיחזור"),
            notes: ssLoc("Object can be recycled or contains recycled material.", "Produkt można poddać recyklingowi.", "Produkt ist recycelbar.", "El envase puede reciclarse.", "L’emballage est recyclable.", "המוצר ניתן למיחזור.")
        ),
        SafetySymbolItem(
            kind: .safety_rec_weee, family: .recycling, levels: [.beginner, .easy],
            names: ssLoc("Do Not Trash (E-Waste)", "Nie wyrzucać do kosza (elektroodpady)", "Nicht in den Hausmüll (Elektroschrott)", "No tirar a la basura (RAEE)", "Ne pas jeter (DEEE)", "אין להשליך לפח הרגיל"),
            notes: ssLoc("WEEE symbol: dispose of electronics at a recycling center.", "Symbol WEEE: oddaj sprzęt do punktu elektroodpadów.", "WEEE: Elektronik separat entsorgen.", "Símbolo RAEE: reciclar electrónica.", "DEEE : déposer en point de collecte.", "פסולת אלקטרונית — יש למחזר בנפרד.")
        ),
        SafetySymbolItem(
            kind: .safety_rec_tidy_man, family: .recycling, levels: [.beginner],
            names: ssLoc("Dispose Properly (Tidy Man)", "Wyrzuć do kosza", "In den Abfall werfen", "Tirar a la papelera", "Jeter à la poubelle", "השלך לפח האשפה"),
            notes: ssLoc("Reminder to put waste in a bin and not litter.", "Przypomnienie o wyrzucaniu śmieci do kosza.", "Bitte Müll richtig entsorgen.", "Recordatorio de no arrojar basura al suelo.", "Rappel de ne pas jeter par terre.", "תזכורת להשליך אשפה לפח.")
        ),
        SafetySymbolItem(
            kind: .safety_rec_green_dot, family: .recycling, levels: [.medium, .godlike],
            names: ssLoc("Green Dot (Producer Fee)", "Zielony Punkt (opłata producenta)", "Grüner Punkt (Finanzierungszeichen)", "Punto Verde (financiación)", "Point Vert (contribution)", "הנקודה הירוקה (מימון מיחזור)"),
            notes: ssLoc("Manufacturer funds recycling system; does NOT guarantee recyclability.", "Producent opłacił system odzysku — nie oznacza automatycznie recyklingu.", "Hersteller finanziert Recycling — nicht zwingend recycelbar.", "Financia el reciclaje; no garantiza que sea reciclable.", "Contribution financière, pas une garantie de recyclage.", "היצרן שילם למימון מיחזור — לא מבטיח שניתן למיחזור.")
        ),
        SafetySymbolItem(
            kind: .safety_rec_food_safe, family: .recycling, levels: [.easy, .medium],
            names: ssLoc("Food-Safe Material", "Do kontaktu z żywnością", "Lebensmittelecht", "Apto para alimentos", "Contact alimentaire", "מאושר למגע עם מזון"),
            notes: ssLoc("Safe for food and drinks (glass & fork icon).", "Bezpieczny w kontakcie z jedzeniem i napojami.", "Für Kontakt mit Lebensmitteln geeignet.", "Material seguro para alimentos.", "Sûr pour les aliments.", "בטוח למגע עם מזון ומשקאות.")
        ),
        SafetySymbolItem(
            kind: .safety_rec_pao_12m, family: .recycling, levels: [.medium],
            names: ssLoc("Use Within 12 Months After Opening", "Zużyć w 12 mies. po otwarciu", "12 Monate nach Öffnen haltbar", "Usar en 12 meses tras abrir", "12 mois après ouverture", "לשימוש עד 12 חודשים מהפתיחה"),
            notes: ssLoc("Period After Opening (PAO) on cosmetics and creams.", "Oznaczenie PAO na kosmetykach po otwarciu opakowania.", "PAO-Symbol auf Kosmetikprodukten.", "Símbolo PAO en cosméticos.", "Symbole PAO sur les cosmétiques.", "סימון תוקף לאחר פתיחה בקוסמטיקה.")
        ),
        SafetySymbolItem(
            kind: .safety_rec_compostable, family: .recycling, levels: [.hard],
            names: ssLoc("Compostable (Seedling)", "Kompostowalne", "Kompostierbar", "Compostable", "Compostable", "מתכלה לקומפוסט"),
            notes: ssLoc("Certified to break down in industrial composting.", "Biodegradowalne w warunkach kompostowania.", "Zerfällt in Kompostieranlagen.", "Se biodegrada en compostaje.", "Se décompose en compost.", "מתפרק בתנאי קומפוסט.")
        ),

        // ── 7. Laundry: Wash & Bleach (12) ───────────────────────────────────
        SafetySymbolItem(
            kind: .safety_lw_normal, family: .laundryWash, levels: [.beginner],
            names: ssLoc("Machine Wash", "Pranie w pralce", "Maschinenwäsche", "Lavar a máquina", "Lavage en machine", "כביסה במכונה"),
            notes: ssLoc("Safe for standard machine washing.", "Można prać w standardowym programie.", "Normale Maschinenwäsche erlaubt.", "Apto para lavado normal.", "Lavage normal en machine.", "מתאים לכביסה רגילה במכונה.")
        ),
        SafetySymbolItem(
            kind: .safety_lw_30, family: .laundryWash, levels: [.easy],
            names: ssLoc("Wash Cold / 30°C", "Prać w maks. 30°C", "Waschen max. 30°C", "Lavar máx. 30°C", "Laver max 30°C", "כביסה עד 30°C"),
            notes: ssLoc("Maximum water temperature 30°C (cold wash).", "Maksymalna temperatura wody 30°C.", "Höchsttemperatur 30°C.", "Temperatura máxima 30°C.", "Température maximale 30°C.", "טמפרטורת מים מרבית 30°C.")
        ),
        SafetySymbolItem(
            kind: .safety_lw_40, family: .laundryWash, levels: [.easy],
            names: ssLoc("Wash Warm / 40°C", "Prać w maks. 40°C", "Waschen max. 40°C", "Lavar máx. 40°C", "Laver max 40°C", "כביסה עד 40°C"),
            notes: ssLoc("Maximum water temperature 40°C (warm wash).", "Maksymalna temperatura wody 40°C.", "Höchsttemperatur 40°C.", "Temperatura máxima 40°C.", "Température maximale 40°C.", "טמפרטורת מים מרבית 40°C.")
        ),
        SafetySymbolItem(
            kind: .safety_lw_60, family: .laundryWash, levels: [.easy, .medium],
            names: ssLoc("Wash Hot / 60°C", "Prać w maks. 60°C", "Waschen max. 60°C", "Lavar máx. 60°C", "Laver max 60°C", "כביסה עד 60°C"),
            notes: ssLoc("Common for towels, sheets, and sturdy cotton.", "Typowe dla ręczników, pościeli i bawełny.", "Geeignet für Handtücher und Baumwolle.", "Ideal para toallas y sábanas.", "Pour serviettes et coton.", "מתאים למגבות ומצעים.")
        ),
        SafetySymbolItem(
            kind: .safety_lw_95, family: .laundryWash, levels: [.medium],
            names: ssLoc("Boil Wash / 95°C", "Pranie w 95°C", "Kochwäsche 95°C", "Lavar a 95°C", "Laver à 95°C", "כביסה בהרתחה 95°C"),
            notes: ssLoc("Sanitizing boil wash for heavy white cotton.", "Pranie dezynfekujące dla białej bawełny.", "Hygienewäsche für weiße Baumwolle.", "Lavado muy caliente para algodón blanco.", "Lavage très chaud pour coton blanc.", "כביסה לחיטוי כותנה לבנה.")
        ),
        SafetySymbolItem(
            kind: .safety_lw_gentle, family: .laundryWash, levels: [.medium, .godlike],
            names: ssLoc("Gentle Cycle (1 Bar)", "Program delikatny (1 kreska)", "Schonwaschgang (1 Strich)", "Ciclo suave (1 línea)", "Cycle délicat (1 barre)", "כביסה עדינה (קו אחד)"),
            notes: ssLoc("One line under the tub means mild agitation and spin.", "Jedna kreska pod miską oznacza łagodniejsze pranie.", "Ein Strich: schonend waschen.", "Una línea: ciclo suave.", "Une barre : cycle modéré.", "קו אחד מתחת לגיגית: סחיטה עדינה.")
        ),
        SafetySymbolItem(
            kind: .safety_lw_delicate, family: .laundryWash, levels: [.medium, .hard, .godlike],
            names: ssLoc("Very Delicate Cycle (2 Bars)", "Bardzo delikatne (2 kreski)", "Feinwaschgang (2 Striche)", "Muy delicado (2 líneas)", "Très délicat (2 barres)", "עדין מאוד (2 קווים)"),
            notes: ssLoc("Two lines under the tub: minimal spin, wool/silk cycle.", "Dwie kreski pod miską: tryb do wełny i jedwabiu.", "Zwei Striche: extra schonend.", "Dos líneas: ciclo muy delicado.", "Deux barres : très fragile.", "שני קווים: תוכנית צמר/משי.")
        ),
        SafetySymbolItem(
            kind: .safety_lw_hand, family: .laundryWash, levels: [.beginner, .easy],
            names: ssLoc("Hand Wash Only", "Prać tylko ręcznie", "Nur Handwäsche", "Lavar solo a mano", "Lavage à la main", "כביסה ביד בלבד"),
            notes: ssLoc("Wash gently by hand in cool water; no machine.", "Prać delikatnie ręcznie w chłodnej wodzie.", "Nur vorsichtig von Hand waschen.", "No usar lavadora.", "Ne pas mettre en machine.", "יש לכבס ביד במים קרים.")
        ),
        SafetySymbolItem(
            kind: .safety_lw_no_wash, family: .laundryWash, levels: [.beginner],
            names: ssLoc("Do Not Wash", "Nie prać", "Nicht waschen", "No lavar", "Ne pas laver", "אין לכבס"),
            notes: ssLoc("Water may shrink, stain, or ruin the garment.", "Kontakt z wodą może zniszczyć ubranie.", "Darf nicht gewaschen werden.", "No sumergir en agua.", "Lavage interdit.", "אסור לכבס במים.")
        ),
        SafetySymbolItem(
            kind: .safety_lb_any, family: .laundryWash, levels: [.easy],
            names: ssLoc("Any Bleach Allowed", "Dozwolone wybielanie", "Bleichen erlaubt", "Permitido lejía", "Blanchiment autorisé", "מותר להלבין"),
            notes: ssLoc("Open triangle means chlorine or oxygen bleach is safe.", "Pusty trójkąt: można użyć dowolnego wybielacza.", "Leeres Dreieck: alle Bleichmittel erlaubt.", "Triángulo vacío: cualquier blanqueador.", "Triangle vide : tout blanchiment.", "משולש ריק: מותר כל מלבין.")
        ),
        SafetySymbolItem(
            kind: .safety_lb_non_chlorine, family: .laundryWash, levels: [.medium, .godlike],
            names: ssLoc("Non-Chlorine Bleach Only", "Tylko wybielacz bez chloru", "Nur Sauerstoffbleiche", "Solo lejía sin cloro", "Blanchiment sans chlore", "מלבין ללא כלור בלבד"),
            notes: ssLoc("Striped triangle: oxygen/color-safe bleach only.", "Trójkąt w paski: tylko bezpieczny wybielacz tlenowy.", "Gestreiftes Dreieck: kein Chlor.", "Triángulo rayado: solo oxígeno activo.", "Triangle rayé : sans chlore.", "משולש עם פסים: ללא כלור.")
        ),
        SafetySymbolItem(
            kind: .safety_lb_no_bleach, family: .laundryWash, levels: [.beginner],
            names: ssLoc("Do Not Bleach", "Nie wybielać", "Nicht bleichen", "No usar lejía", "Ne pas blanchir", "אין להלבין"),
            notes: ssLoc("Crossed triangle: bleach damages colors or fibers.", "Przekreślony trójkąt: zakaz wybielania.", "Durchgestrichenes Dreieck: keine Bleiche.", "No utilizar blanqueadores.", "Blanchiment interdit.", "משולש מחוק: אסור להלבין.")
        ),

        // ── 8. Laundry: Drying (9) ───────────────────────────────────────────
        SafetySymbolItem(
            kind: .safety_ld_tumble, family: .laundryDry, levels: [.easy],
            names: ssLoc("Tumble Dry Allowed", "Można suszyć w suszarce", "Trocknergeeignet", "Secadora permitida", "Sèche-linge autorisé", "מותר לייבש במייבש"),
            notes: ssLoc("Square with circle: machine drying is safe.", "Kwadrat z kołem: dozwolone suszenie bębnowe.", "Quadrat mit Kreis: Trockner erlaubt.", "Apto para secadora.", "Séchage tambour permis.", "ריבוע עם עיגול: מותר במייבש.")
        ),
        SafetySymbolItem(
            kind: .safety_ld_tumble_low, family: .laundryDry, levels: [.medium, .godlike],
            names: ssLoc("Tumble Dry Low (1 Dot)", "Suszyć w niskiej temp. (1 kropka)", "Schontrocknen (1 Punkt)", "Secadora baja (1 punto)", "Séchage doux (1 point)", "ייבוש במייבש חום נמוך"),
            notes: ssLoc("One dot inside the circle means low heat.", "Jedna kropka w kole: niska temperatura suszenia.", "Ein Punkt: niedrige Temperatur.", "Un punto: temperatura baja.", "Un point : basse température.", "נקודה אחת: טמפרטורה נמוכה.")
        ),
        SafetySymbolItem(
            kind: .safety_ld_tumble_normal, family: .laundryDry, levels: [.medium, .godlike],
            names: ssLoc("Tumble Dry Normal (2 Dots)", "Suszyć w normalnej temp. (2 kropki)", "Normal trocken (2 Punkte)", "Secadora normal (2 puntos)", "Séchage normal (2 points)", "ייבוש במייבש חום רגיל"),
            notes: ssLoc("Two dots inside the circle mean medium/normal heat.", "Dwie kropki w kole: standardowa temperatura.", "Zwei Punkte: normale Temperatur.", "Dos puntos: temperatura normal.", "Deux points : température normale.", "שתי נקודות: טמפרטורה רגילה.")
        ),
        SafetySymbolItem(
            kind: .safety_ld_no_tumble, family: .laundryDry, levels: [.easy, .medium],
            names: ssLoc("Do Not Tumble Dry", "Nie suszyć w suszarce", "Nicht trocknergeeignet", "No usar secadora", "Ne pas sécher au tambour", "אין לייבש במייבש"),
            notes: ssLoc("Crossed circle inside square: air dry instead.", "Przekreślona suszarka: suszyć na powietrzu.", "An der Luft trocknen.", "Secar al aire libre.", "Sécher à l’air libre.", "יש לייבש באוויר.")
        ),
        SafetySymbolItem(
            kind: .safety_ld_line, family: .laundryDry, levels: [.medium, .ultimate, .godlike],
            names: ssLoc("Line Dry", "Suszyć na sznurze", "Auf der Leine trocknen", "Secar colgado", "Sécher sur fil", "לייבש בתלייה"),
            notes: ssLoc("Curved line at top of square: hang vertically.", "Łuk u góry kwadratu: powieś na sznurku lub wieszaku.", "Bogen oben: hängend trocknen.", "Curva superior: colgar vertical.", "Courbe en haut : suspendre.", "קשת למעלה: ייבוש בתלייה.")
        ),
        SafetySymbolItem(
            kind: .safety_ld_flat, family: .laundryDry, levels: [.medium, .hard, .ultimate, .godlike],
            names: ssLoc("Dry Flat", "Suszyć na płasko", "Liegend trocknen", "Secar en horizontal", "Sécher à plat", "לייבש בשכיבה"),
            notes: ssLoc("Horizontal bar: lay flat on a towel to avoid stretching.", "Pozioma kreska: susz na płasko (np. swetry).", "Waagerechter Strich: für Strickwaren.", "Línea horizontal: evita deformaciones.", "Barre horizontale : pour la laine.", "קו אופקי: ייבוש שטוח לסריגים.")
        ),
        SafetySymbolItem(
            kind: .safety_ld_drip, family: .laundryDry, levels: [.hard, .ultimate, .godlike],
            names: ssLoc("Drip Dry", "Suszyć w pozycji ociekającej", "Tropfnass trocknen", "Secar sin escurrir", "Sécher sans essorer", "לייבש בטפטוף"),
            notes: ssLoc("Three vertical lines: hang wet without wringing.", "Trzy pionowe kreski: powieś mokre bez wyżymania.", "Drei senkrechte Striche: nass aufhängen.", "Tres líneas verticales: colgar mojado.", "Trois barres verticales : non essoré.", "שלושה קווים אנכיים: לתלות רטוב.")
        ),
        SafetySymbolItem(
            kind: .safety_ld_shade, family: .laundryDry, levels: [.hard, .ultimate, .godlike],
            names: ssLoc("Dry in Shade", "Suszyć w cieniu", "Im Schatten trocknen", "Secar a la sombra", "Sécher à l’ombre", "לייבש בצל"),
            notes: ssLoc("Diagonal lines in top-left corner: avoid direct sun.", "Skosy w lewym górnym rogu: chronić przed słońcem.", "Schräge Linien links oben: keine direkte Sonne.", "Líneas diagonales: evitar el sol.", "Traits obliques : éviter le soleil.", "קווים אלכסוניים בפינה: לא בשמש ישירה.")
        ),
        SafetySymbolItem(
            kind: .safety_ld_no_wring, family: .laundryDry, levels: [.medium],
            names: ssLoc("Do Not Wring", "Nie wyżymać", "Nicht auswringen", "No retorcer", "Ne pas tordre", "אין לסחוט בסיבוב"),
            notes: ssLoc("Crossed twisted cloth: squeeze gently in a towel.", "Przekreślona tkanina: nie skręcaj materiału.", "Stoff nicht verdrehen.", "No escurrir retorciendo.", "Presser doucement sans tordre.", "אין לעקם או לסחוט חזק.")
        ),

        // ── 9. Laundry: Iron & Dry Clean (10) ────────────────────────────────
        SafetySymbolItem(
            kind: .safety_li_low, family: .laundryIronClean, levels: [.beginner, .easy],
            names: ssLoc("Iron Low (110°C)", "Prasować nisko (110°C)", "Bügeln niedrig (110°C)", "Plancha baja (110°C)", "Repasser doux (110°C)", "גיהוץ נמוך (110°C)"),
            notes: ssLoc("One dot: nylon, silk, or delicate synthetics.", "Jedna kropka: jedwab, nylon, delikatne tkaniny.", "Ein Punkt: Seide und Synthetik.", "Un punto: tejidos delicados.", "Un point : soie et synthétique.", "נקודה אחת: משי ובדים עדינים.")
        ),
        SafetySymbolItem(
            kind: .safety_li_med, family: .laundryIronClean, levels: [.easy],
            names: ssLoc("Iron Medium (150°C)", "Prasować średnio (150°C)", "Bügeln mittel (150°C)", "Plancha media (150°C)", "Repasser moyen (150°C)", "גיהוץ בינוני (150°C)"),
            notes: ssLoc("Two dots: wool and polyester blends.", "Dwie kropki: wełna i mieszanki poliestrowe.", "Zwei Punkte: Wolle und Polyester.", "Dos puntos: lana y poliéster.", "Deux points : laine et polyester.", "שתי נקודות: צמר ופוליאסטר.")
        ),
        SafetySymbolItem(
            kind: .safety_li_high, family: .laundryIronClean, levels: [.beginner],
            names: ssLoc("Iron High (200°C)", "Prasować wysoko (200°C)", "Bügeln heiß (200°C)", "Plancha alta (200°C)", "Repasser chaud (200°C)", "גיהוץ גבוה (200°C)"),
            notes: ssLoc("Three dots: heavy cotton and linen.", "Trzy kropki: gruba bawełna i len.", "Drei Punkte: Baumwolle und Leinen.", "Tres puntos: algodón y lino.", "Trois points : coton et lin.", "שלוש נקודות: כותנה ופשתן.")
        ),
        SafetySymbolItem(
            kind: .safety_li_no_iron, family: .laundryIronClean, levels: [.beginner],
            names: ssLoc("Do Not Iron", "Nie prasować", "Nicht bügeln", "No planchar", "Ne pas repasser", "אין לגהץ"),
            notes: ssLoc("Heat may melt, scorch, or ruin prints/fabric.", "Wysoka temperatura może stopić lub spalić materiał.", "Hitze beschädigt den Stoff.", "El calor puede dañar la prenda.", "Repassage interdit.", "החום עלול להרוס את הבד.")
        ),
        SafetySymbolItem(
            kind: .safety_li_no_steam, family: .laundryIronClean, levels: [.medium, .godlike],
            names: ssLoc("Do Not Steam", "Nie używać pary", "Kein Dampf", "No usar vapor", "Sans vapeur", "אין לגהץ בקיטור"),
            notes: ssLoc("Iron dry only; steam jets may mark fabric.", "Prasuj na sucho bez pary.", "Trocken bügeln ohne Dampf.", "Planchar en seco sin vapor.", "Repasser à sec uniquement.", "גיהוץ יבש בלבד ללא אדים.")
        ),
        SafetySymbolItem(
            kind: .safety_lc_any_a, family: .laundryIronClean, levels: [.hard, .ultimate, .godlike],
            names: ssLoc("Dry Clean: Any Solvent (A)", "Pranie chem.: dowolny (A)", "Reinigung: alle Lösemittel (A)", "Limpieza seco: todo (A)", "Nettoyage à sec : tout (A)", "ניקוי יבש: כל ממס (A)"),
            notes: ssLoc("Circle A: professional dry cleaning with any solvent.", "Koło A: czyszczenie dowolnym rozpuszczalnikiem.", "Kreis A: alle üblichen Lösemittel.", "Círculo A: cualquier solvente.", "Cercle A : tout solvant.", "עיגול A: כל ממס לניקוי יבש.")
        ),
        SafetySymbolItem(
            kind: .safety_lc_p, family: .laundryIronClean, levels: [.hard, .ultimate, .godlike],
            names: ssLoc("Dry Clean: Perchloroethylene (P)", "Pranie chem.: tetrachloretylen (P)", "Reinigung: Perchlorethylen (P)", "Limpieza seco: perc (P)", "Nettoyage à sec : perc (P)", "ניקוי יבש: ממס P"),
            notes: ssLoc("Circle P: standard dry cleaning (no trichloroethylene).", "Koło P: standardowe czyszczenie chemiczne.", "Kreis P: Standard-Reinigung.", "Círculo P: limpieza con percloroetileno.", "Cercle P : perchloréthylène.", "עיגול P: ניקוי יבש תקני.")
        ),
        SafetySymbolItem(
            kind: .safety_lc_f, family: .laundryIronClean, levels: [.hard, .ultimate, .godlike],
            names: ssLoc("Dry Clean: Hydrocarbons (F)", "Pranie chem.: węglowodory (F)", "Reinigung: Kohlenwasserstoff (F)", "Limpieza seco: hidrocarburo (F)", "Nettoyage à sec : hydrocarbure (F)", "ניקוי יבש: ממס F"),
            notes: ssLoc("Circle F: gentle hydrocarbon solvent cleaning.", "Koło F: delikatne czyszczenie węglowodorami.", "Kreis F: schonende Lösemittel.", "Círculo F: solvente suave.", "Cercle F : solvant doux.", "עיגול F: ניקוי עדין בממס.")
        ),
        SafetySymbolItem(
            kind: .safety_lc_wet_w, family: .laundryIronClean, levels: [.hard, .ultimate, .godlike],
            names: ssLoc("Professional Wet Clean (W)", "Czyszczenie na mokro (W)", "Professionelle Nassreinigung (W)", "Limpieza en húmedo (W)", "Nettoyage à l’eau (W)", "ניקוי רטוב מקצועי (W)"),
            notes: ssLoc("Circle W: specialized professional wet cleaning.", "Koło W: profesjonalne czyszczenie na mokro.", "Kreis W: Fachbetrieb Nassreinigung.", "Círculo W: limpieza húmeda profesional.", "Cercle W : aqua-nettoyage.", "עיגול W: ניקוי רטוב מקצועי.")
        ),
        SafetySymbolItem(
            kind: .safety_lc_no_dryclean, family: .laundryIronClean, levels: [.easy],
            names: ssLoc("Do Not Dry Clean", "Nie czyścić chemicznie", "Nicht chemisch reinigen", "No lavar en seco", "Pas de nettoyage à sec", "אין לבצע ניקוי יבש"),
            notes: ssLoc("Crossed circle: chemical solvents damage this item.", "Przekreślone koło: zakaz prania chemicznego.", "Keine chemische Reinigung.", "Prohibido limpieza en seco.", "Nettoyage à sec interdit.", "עיגול מחוק: אסור ניקוי יבש.")
        ),

        // ── 10. Shipping & Electronics (15) ──────────────────────────────────
        SafetySymbolItem(
            kind: .safety_sh_fragile, family: .shippingElectronics, levels: [.beginner],
            names: ssLoc("Fragile (Handle with Care)", "Ostrożnie — szkło / kruche", "Zerbrechlich", "Frágil", "Fragile", "שביר (לטפל בזהירות)"),
            notes: ssLoc("ISO 780: cracked wine glass indicates delicate contents.", "ISO 780: pęknięty kieliszek oznacza kruchą zawartość.", "ISO 780: Inhalt ist bruchempfindlich.", "ISO 780: contenido delicado.", "ISO 780 : contenu cassant.", "ISO 780: תכולה שבירה ועדינה.")
        ),
        SafetySymbolItem(
            kind: .safety_sh_this_way_up, family: .shippingElectronics, levels: [.beginner],
            names: ssLoc("This Way Up", "Góra / nie przewracać", "Diese Seite oben", "Este lado arriba", "Haut (ce côté vers le haut)", "צד זה למעלה"),
            notes: ssLoc("ISO 780: keep arrows pointing upright during transport.", "ISO 780: przewoź strzałkami skierowanymi do góry.", "ISO 780: aufrecht transportieren.", "ISO 780: mantener en posición vertical.", "ISO 780 : transporter debout.", "ISO 780: לשמור עומד לכיוון החצים.")
        ),
        SafetySymbolItem(
            kind: .safety_sh_keep_dry, family: .shippingElectronics, levels: [.beginner],
            names: ssLoc("Keep Dry", "Chronić przed wilgocią", "Vor Nässe schützen", "Mantener seco", "Craint l’humidité", "לשמור יבש"),
            notes: ssLoc("ISO 780: umbrella icon protects against rain/moisture.", "ISO 780: parasol oznacza ochronę przed deszczem.", "ISO 780: vor Regen und Feuchte schützen.", "ISO 780: proteger de la lluvia.", "ISO 780 : protéger de la pluie.", "ISO 780: להגן מגשם ורטיבות.")
        ),
        SafetySymbolItem(
            kind: .safety_sh_keep_sun, family: .shippingElectronics, levels: [.hard],
            names: ssLoc("Keep Away from Sunlight", "Chronić przed słońcem", "Vor Sonne schützen", "Proteger del sol", "Protéger du soleil", "להרחיק משמש וחום"),
            notes: ssLoc("ISO 780: avoid direct sunlight and excessive heat.", "ISO 780: unikaj słońca i przegrzania.", "ISO 780: direkte Sonneneinstrahlung meiden.", "ISO 780: evitar calor y sol directo.", "ISO 780 : éviter chaleur et soleil.", "ISO 780: להרחיק מאור שמש ישיר.")
        ),
        SafetySymbolItem(
            kind: .safety_sh_no_hooks, family: .shippingElectronics, levels: [.hard, .ultimate],
            names: ssLoc("Use No Hooks", "Nie używać haków", "Keine Handhaken verwenden", "No usar ganchos", "Ne pas utiliser de crochets", "אין להשתמש בווים"),
            notes: ssLoc("ISO 780: hooks will pierce and damage the package.", "ISO 780: haki mogą przebić opakowanie.", "ISO 780: Haken beschädigen die Verpackung.", "ISO 780: los ganchos dañan el paquete.", "ISO 780 : ne pas percer le colis.", "ISO 780: ווים יפגעו באריזה.")
        ),
        SafetySymbolItem(
            kind: .safety_sh_center_gravity, family: .shippingElectronics, levels: [.ultimate, .godlike],
            names: ssLoc("Center of Gravity", "Środek ciężkości", "Schwerpunkt", "Centro de gravedad", "Centre de gravité", "מרכז הכובד"),
            notes: ssLoc("ISO 780: marks exact balance point for lifting heavy cargo.", "ISO 780: wyznacza punkt podnoszenia ciężkiej przesyłki.", "ISO 780: Gleichgewichtspunkt beim Heben.", "ISO 780: punto de equilibrio para carga.", "ISO 780 : point d’équilibre du colis.", "ISO 780: נקודת האיזון להרמה.")
        ),
        SafetySymbolItem(
            kind: .safety_el_ce, family: .shippingElectronics, levels: [.easy],
            names: ssLoc("CE Conformity Mark", "Znak zgodności CE", "CE-Kennzeichnung", "Marca CE", "Marquage CE", "סימון תאימות CE"),
            notes: ssLoc("Declares product meets EU safety and health rules.", "Deklaracja zgodności z normami Unii Europejskiej.", "Konformität mit EU-Sicherheitsnormen.", "Cumple normativas de seguridad de la UE.", "Conforme aux normes de l’UE.", "עמידה בתקני בטיחות אירופאיים.")
        ),
        SafetySymbolItem(
            kind: .safety_el_double_insulated, family: .shippingElectronics, levels: [.hard, .ultimate, .godlike],
            names: ssLoc("Double Insulated (Class II)", "Klasa II (podwójna izolacja)", "Schutzklasse II (doppelt isoliert)", "Doble aislamiento (Clase II)", "Double isolation (Classe II)", "בידוד כפול (דרגה II)"),
            notes: ssLoc("Square inside square: no earth ground wire required.", "Kwadrat w kwadracie: nie wymaga uziemienia.", "Quadrat im Quadrat: keine Erdung nötig.", "No requiere toma de tierra.", "Pas besoin de prise de terre.", "ריבוע בתוך ריבוע: ללא צורך בהארקה.")
        ),
        SafetySymbolItem(
            kind: .safety_el_indoor, family: .shippingElectronics, levels: [.easy],
            names: ssLoc("Indoor Use Only", "Tylko do użytku wewnątrz", "Nur für Innenräume", "Solo uso interior", "Usage intérieur uniquement", "לשימוש פנימי בלבד"),
            notes: ssLoc("House icon: keep away from outdoor rain or dampness.", "Ikona domu: nie stosować na zewnątrz.", "Nicht im Freien verwenden.", "No apto para exteriores.", "Ne pas utiliser dehors.", "אין להשתמש מחוץ למבנה.")
        ),
        SafetySymbolItem(
            kind: .safety_el_dc, family: .shippingElectronics, levels: [.medium, .hard, .godlike],
            names: ssLoc("Direct Current (DC)", "Prąd stały (DC)", "Gleichstrom (DC)", "Corriente continua (CC)", "Courant continu (CC)", "זרם ישר (DC)"),
            notes: ssLoc("IEC 60417: solid line over dashed line.", "IEC 60417: linia ciągła nad przerywaną.", "IEC 60417: durchgezogene über gestrichelter Linie.", "IEC 60417: línea continua sobre discontinua.", "IEC 60417 : ligne pleine sur pointillés.", "IEC 60417: קו רציף מעל מקווקו.")
        ),
        SafetySymbolItem(
            kind: .safety_el_ac, family: .shippingElectronics, levels: [.medium, .godlike],
            names: ssLoc("Alternating Current (AC)", "Prąd przemienny (AC)", "Wechselstrom (AC)", "Corriente alterna (CA)", "Courant alternatif (CA)", "זרם חילופין (AC)"),
            notes: ssLoc("IEC 60417: sine wave symbol (~).", "IEC 60417: symbol sinusoidy (~).", "IEC 60417: Wellensymbol (~).", "IEC 60417: símbolo de onda (~).", "IEC 60417 : onde sinusoïdale (~).", "IEC 60417: סמל גל סינוס (~).")
        ),
        SafetySymbolItem(
            kind: .safety_el_earth, family: .shippingElectronics, levels: [.hard, .ultimate, .godlike],
            names: ssLoc("Protective Earth / Ground", "Uziemienie ochronne", "Schutzleiter / Erde", "Toma de tierra", "Terre de protection", "הארקת הגנה"),
            notes: ssLoc("IEC 60417: terminal connecting chassis to ground.", "IEC 60417: zacisk przewodu uziemiającego.", "IEC 60417: Anschluss für Schutzleiter.", "IEC 60417: conexión de seguridad a tierra.", "IEC 60417 : raccordement à la terre.", "IEC 60417: חיבור בטיחות להארקה.")
        ),
        SafetySymbolItem(
            kind: .safety_el_standby, family: .shippingElectronics, levels: [.beginner],
            names: ssLoc("Power / Standby", "Zasilanie / czuwanie", "Ein / Standby", "Encendido / Espera", "Marche / Veille", "הפעלה / המתנה"),
            notes: ssLoc("IEC 5009: vertical bar inside open circle toggles power.", "IEC 5009: przycisk włączania lub trybu czuwania.", "IEC 5009: Schalter für Ein/Standby.", "IEC 5009: botón de encendido.", "IEC 5009 : bouton veille/marche.", "IEC 5009: כפתור הפעלה והמתנה.")
        ),
        SafetySymbolItem(
            kind: .safety_el_under_3, family: .shippingElectronics, levels: [.beginner],
            names: ssLoc("Not for Under 3 Years", "Nie dla dzieci poniżej 3 lat", "Nicht für Kinder unter 3 Jahren", "No apto menores de 3 años", "Interdit moins de 3 ans", "לא לילדים מתחת לגיל 3"),
            notes: ssLoc("EU toy warning: small parts may pose choking hazard.", "Ostrzeżenie: małe elementy grożą zadławieniem.", "Erstickungsgefahr durch Kleinteile.", "Riesgo de asfixia por piezas pequeñas.", "Risque d’étouffement (petites pièces).", "סכנת חנק מחלקים קטנים.")
        ),
        SafetySymbolItem(
            kind: .safety_el_estimated, family: .shippingElectronics, levels: [.hard],
            names: ssLoc("Estimated Weight / Volume (℮)", "Znak e (szacowana ilość)", "e-Zeichen (Schätzzeichen)", "Signo e (cantidad estimada)", "Signe e (quantité estimée)", "סימון ℮ (כמות משוערת)"),
            notes: ssLoc("EU metrology mark verifying average net package fill.", "Znak UE potwierdzający średnią masę lub objętość.", "EU-Zeichen für mittlere Füllmenge.", "Marca UE de llenado promedio.", "Marque UE de remplissage moyen.", "סימון אירופאי לדיוק מילוי ממוצע.")
        )
    ]

    var allSafetySymbolItems: [SafetySymbolItem] {
        Self.safetyCatalog
    }

    func safetySymbolsPool(for level: GameLevel) -> [SafetySymbolItem] {
        Self.safetyCatalog.filter { $0.levels.contains(level) }
    }

    private func safetyMaxTime(for level: GameLevel) -> Double {
        switch level {
        case .beginner: return 12
        case .easy: return 14
        case .medium: return 16
        case .hard: return 18
        case .ultimate: return 20
        case .godlike: return 22
        }
    }

    func generateSafetySymbols(level: GameLevel, maxTime: Double) -> Question {
        let pool = safetySymbolsPool(for: level)
        guard let item = pool.randomElement() ?? Self.safetyCatalog.first else {
            return Question(text: "!", options: ["A", "B", "C", "D"], correctIndex: 0, maxTime: maxTime)
        }
        return makeSafetySymbolQuestion(from: item, level: level, maxTime: safetyMaxTime(for: level))
    }

    func makeSafetySymbolQuestion(from item: SafetySymbolItem, level: GameLevel, maxTime: Double) -> Question {
        let timeLimit = safetyMaxTime(for: level)

        // Godlike: ~28% multi-select visual options by family
        if level == .godlike && Int.random(in: 0..<100) < 28 {
            return makeSafetyMultiSelectQuestion(seedItem: item, maxTime: timeLimit)
        }

        // Hard / Ultimate / Godlike: ~35% reverse visual-option questions
        let useReverseVisual = (level.rawValue >= GameLevel.hard.rawValue) && (Int.random(in: 0..<100) < 35)

        let chosen = pickSafetyOptions(for: item, level: level)
        let correctIndex = chosen.firstIndex(where: { $0.key == item.key }) ?? 0
        let options = chosen.map { localizedSafetyName(for: $0) }

        if useReverseVisual {
            return Question(
                itemKey: item.key,
                text: localizedSafetyName(for: item),
                subtext: safetyLocalized("safety_subtext_pick_symbol", fallback: "Which symbol matches this meaning?"),
                options: options,
                correctIndex: correctIndex,
                maxTime: timeLimit,
                optionVisuals: chosen.map { .symbol(name: $0.kind.rawValue, colorName: nil) }
            )
        } else {
            let promptSub = safetyLocalized("safety_subtext_meaning", fallback: "What does this symbol mean?")
            return Question(
                itemKey: item.key,
                text: promptSub,
                subtext: promptSub,
                options: options,
                correctIndex: correctIndex,
                maxTime: timeLimit,
                promptSymbolName: item.kind.rawValue
            )
        }
    }

    private func pickSafetyOptions(for target: SafetySymbolItem, level: GameLevel) -> [SafetySymbolItem] {
        let targetName = localizedSafetyName(for: target)
        var usedNames: Set<String> = [targetName]
        var picked: [SafetySymbolItem] = [target]

        let sameFamily = Self.safetyCatalog.filter { $0.family == target.family && $0.key != target.key }.shuffled()
        let otherFamily = Self.safetyCatalog.filter { $0.family != target.family && $0.key != target.key }.shuffled()

        let orderedCandidates: [SafetySymbolItem]
        switch level {
        case .beginner, .easy:
            let sameTake = Array(sameFamily.prefix(1))
            let otherTake = Array(otherFamily.prefix(8))
            orderedCandidates = sameTake + otherTake + sameFamily.dropFirst()
        case .medium, .hard, .ultimate, .godlike:
            orderedCandidates = sameFamily + otherFamily
        }

        for cand in orderedCandidates {
            let name = localizedSafetyName(for: cand)
            if !usedNames.contains(name) {
                usedNames.insert(name)
                picked.append(cand)
                if picked.count == 4 { break }
            }
        }
        picked.shuffle()
        return picked
    }

    private func makeSafetyMultiSelectQuestion(seedItem: SafetySymbolItem, maxTime: Double) -> Question {
        let eligibleFamilies = SafetySymbolFamily.allCases.filter { fam in
            Self.safetyCatalog.filter { $0.family == fam }.count >= 5
        }
        let targetFamily = eligibleFamilies.contains(seedItem.family)
            ? seedItem.family
            : (eligibleFamilies.randomElement() ?? .ghs)

        let familyItems = Self.safetyCatalog.filter { $0.family == targetFamily }.shuffled()
        let otherItems = Self.safetyCatalog.filter { $0.family != targetFamily }.shuffled()
        let correctCount = Int.random(in: 1...3)

        var chosen = Array(familyItems.prefix(correctCount)) + Array(otherItems.prefix(4 - correctCount))
        chosen.shuffle()

        var correctIndices = Set<Int>()
        for (idx, item) in chosen.enumerated() {
            if item.family == targetFamily {
                correctIndices.insert(idx)
            }
        }

        let familyTitle = localizedSafetyFamily(targetFamily)
        let promptText = safetyFormat("safety_subtext_multiselect_format", fallback: "Select all: %@", familyTitle)

        return Question(
            itemKey: seedItem.key,
            text: familyTitle,
            subtext: promptText,
            options: chosen.map { localizedSafetyName(for: $0) },
            correctIndex: correctIndices.min() ?? 0,
            maxTime: maxTime,
            interactionMode: .multiSelect(correctIndices: correctIndices),
            optionVisuals: chosen.map { .symbol(name: $0.kind.rawValue, colorName: nil) }
        )
    }
}
