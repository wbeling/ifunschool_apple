import Foundation

// MARK: - Geography: Seas, Oceans & Coastlines (49)

struct SeaInfo {
    let key: String
    let names: [String: String]
    let region: String
    let coastalCountries: [String]
    let decoyCountries: [String]
    let ambiguousCountries: [String]
    let level: GameLevel

    init(
        key: String,
        names: [String: String],
        region: String,
        coastalCountries: [String],
        decoyCountries: [String],
        ambiguousCountries: [String] = [],
        level: GameLevel
    ) {
        self.key = key
        self.names = names
        self.region = region
        self.coastalCountries = coastalCountries
        self.decoyCountries = decoyCountries
        self.ambiguousCountries = ambiguousCountries
        self.level = level
    }
}

extension QuestionGenerator {

    var allSeaItems: [SeaInfo] {
        Self.seaStorage
    }

    func seaByKey(_ key: String) -> SeaInfo? {
        Self.seaStorage.first { $0.key == key }
    }

    func seasCountriesPool(for level: GameLevel) -> [SeaInfo] {
        Self.seaStorage.filter { $0.level == level }
    }

    func localizedSeaName(for sea: SeaInfo) -> String {
        let lang = currentPreferredLanguageCode()
        return sea.names[lang] ?? sea.names["en"] ?? sea.key
    }

    func localizedSeaRegion(for region: String) -> String {
        switch region {
        case "global": return NSLocalizedString("sea_region_global", comment: "Global")
        case "arctic": return NSLocalizedString("sea_region_arctic", comment: "Arctic")
        case "europe": return NSLocalizedString("river_region_europe", comment: "Europe")
        case "americas": return NSLocalizedString("river_region_americas", comment: "Americas")
        case "asia": return NSLocalizedString("river_region_asia", comment: "Asia")
        case "africa": return NSLocalizedString("river_region_africa", comment: "Africa")
        case "oceania": return NSLocalizedString("river_region_oceania", comment: "Oceania")
        default: return region.capitalized
        }
    }

    private static let landlockedFallback: [String] = [
        "Austria", "Switzerland", "Hungary", "Czech Republic", "Slovakia", "Belarus",
        "Moldova", "Serbia", "Macedonia", "Kosovo", "Luxembourg", "Liechtenstein",
        "Andorra", "San Marino", "Vatican City", "Bolivia", "Paraguay", "Afghanistan",
        "Mongolia", "Nepal", "Bhutan", "Laos", "Armenia", "Kazakhstan", "Uzbekistan",
        "Kyrgyzstan", "Tajikistan", "Turkmenistan", "Azerbaijan", "Ethiopia", "Uganda",
        "Rwanda", "Burundi", "Zambia", "Zimbabwe", "Botswana", "Malawi", "Lesotho",
        "Swaziland", "Mali", "Niger", "Chad", "Burkina Faso", "Central African Republic"
    ]

    private static let seaStorage: [SeaInfo] = [
        // MARK: - Beginner (15)
        SeaInfo(
            key: "sea_atlantic_ocean",
            names: ["en": "Atlantic Ocean", "pl": "Ocean Atlantycki", "de": "Atlantischer Ozean", "es": "Océano Atlántico", "fr": "Océan Atlantique", "he": "האוקיינוס האטלנטי"],
            region: "global",
            coastalCountries: [
                "United States", "Canada", "Mexico", "Cuba", "Haiti", "Dominican Republic", "Jamaica", "Bahamas",
                "Antigua and Barbuda", "Barbados", "Dominica", "Grenada", "Saint Kitts and Nevis", "Saint Lucia",
                "Saint Vincent and the Grenadines", "Trinidad and Tobago", "Belize", "Guatemala", "Honduras",
                "Nicaragua", "Costa Rica", "Panama", "Colombia", "Venezuela", "Guyana", "Suriname", "Brazil",
                "Uruguay", "Argentina", "Iceland", "Norway", "United Kingdom", "Ireland", "France", "Spain",
                "Portugal", "Morocco", "Western Sahara", "Mauritania", "Senegal", "Gambia", "Guinea-Bissau",
                "Guinea", "Sierra Leone", "Liberia", "Cote d'Ivoire", "Ghana", "Togo", "Benin", "Nigeria",
                "Cameroon", "Equatorial Guinea", "Gabon", "Republic of the Congo", "Democratic Republic of the Congo",
                "Angola", "Namibia", "South Africa", "Cape Verde", "Sao Tome and Principe",
                "Denmark", "Germany", "Netherlands", "Belgium", "Chile"
            ],
            decoyCountries: [
                "Switzerland", "Austria", "Czech Republic", "Slovakia", "Hungary", "Poland", "Ukraine", "Belarus",
                "Bolivia", "Paraguay", "Ethiopia", "Uganda", "Japan", "Australia", "India", "Thailand", "Vietnam",
                "Egypt", "Saudi Arabia", "Kenya", "Kazakhstan", "Mongolia", "Nepal", "Italy", "Greece"
            ],
            ambiguousCountries: ["Sweden", "Russia", "Finland", "Estonia", "Latvia", "Lithuania"],
            level: .beginner
        ),
        SeaInfo(
            key: "sea_pacific_ocean",
            names: ["en": "Pacific Ocean", "pl": "Ocean Spokojny", "de": "Pazifischer Ozean", "es": "Océano Pacífico", "fr": "Océan Pacifique", "he": "האוקיינוס השקט"],
            region: "global",
            coastalCountries: [
                "United States", "Canada", "Mexico", "Guatemala", "El Salvador", "Honduras", "Nicaragua",
                "Costa Rica", "Panama", "Colombia", "Ecuador", "Peru", "Chile", "Russia", "Japan",
                "North Korea", "South Korea", "People's Republic of China", "Republic of China", "Philippines",
                "Vietnam", "Cambodia", "Thailand", "Malaysia", "Singapore", "Indonesia", "Brunei", "East Timor",
                "Papua New Guinea", "Australia", "New Zealand", "Fiji", "Samoa", "Tonga", "Vanuatu",
                "Solomon Islands", "Palau", "Federated States of Micronesia", "Marshall Islands", "Kiribati",
                "Nauru", "Tuvalu"
            ],
            decoyCountries: [
                "Brazil", "Argentina", "Uruguay", "Paraguay", "Bolivia", "Venezuela", "France", "Spain", "Portugal",
                "United Kingdom", "Germany", "Poland", "Italy", "Egypt", "South Africa", "Nigeria", "India",
                "Pakistan", "Saudi Arabia", "Mongolia", "Kazakhstan", "Nepal", "Laos", "Switzerland"
            ],
            ambiguousCountries: ["Myanmar", "France", "United Kingdom"],
            level: .beginner
        ),
        SeaInfo(
            key: "sea_indian_ocean",
            names: ["en": "Indian Ocean", "pl": "Ocean Indyjski", "de": "Indischer Ozean", "es": "Océano Índico", "fr": "Océan Indien", "he": "האוקיינוס ההודי"],
            region: "global",
            coastalCountries: [
                "South Africa", "Mozambique", "Tanzania", "Kenya", "Somalia", "Somaliland", "Djibouti", "Eritrea",
                "Sudan", "Egypt", "Israel", "Jordan", "Saudi Arabia", "Yemen", "Oman", "United Arab Emirates",
                "Qatar", "Bahrain", "Kuwait", "Iraq", "Iran", "Pakistan", "India", "Sri Lanka", "Maldives",
                "Bangladesh", "Myanmar", "Thailand", "Malaysia", "Singapore", "Indonesia", "East Timor",
                "Australia", "Madagascar", "Comoros", "Mauritius", "Seychelles"
            ],
            decoyCountries: [
                "Brazil", "Argentina", "United States", "Canada", "Mexico", "Japan", "South Korea", "Philippines",
                "Vietnam", "People's Republic of China", "Nigeria", "Morocco", "Ghana", "Angola", "Namibia",
                "Ethiopia", "Uganda", "Zimbabwe", "Zambia", "Nepal", "Bhutan", "Afghanistan", "Kazakhstan",
                "New Zealand", "Papua New Guinea"
            ],
            ambiguousCountries: ["France", "United Kingdom"],
            level: .beginner
        ),
        SeaInfo(
            key: "sea_arctic_ocean",
            names: ["en": "Arctic Ocean", "pl": "Ocean Arktyczny", "de": "Arktischer Ozean", "es": "Océano Ártico", "fr": "Océan Arctique", "he": "אוקיינוס הקרח הצפוני"],
            region: "arctic",
            coastalCountries: ["Russia", "Canada", "United States", "Norway", "Denmark", "Iceland"],
            decoyCountries: [
                "Sweden", "Finland", "United Kingdom", "Germany", "Poland", "Estonia", "Latvia", "Lithuania",
                "Ireland", "Japan", "Mongolia", "Kazakhstan", "Belarus", "Ukraine", "Switzerland", "Austria"
            ],
            level: .beginner
        ),
        SeaInfo(
            key: "sea_mediterranean",
            names: ["en": "Mediterranean Sea", "pl": "Morze Śródziemne", "de": "Mittelmeer", "es": "Mar Mediterráneo", "fr": "Mer Méditerranée", "he": "הים התיכון"],
            region: "europe",
            coastalCountries: [
                "Spain", "France", "Monaco", "Italy", "Slovenia", "Croatia", "Bosnia and Herzegovina",
                "Montenegro", "Albania", "Greece", "Turkey", "Syria", "Lebanon", "Israel", "Palestine",
                "Egypt", "Libya", "Tunisia", "Algeria", "Morocco", "Cyprus", "Malta",
                "Turkish Republic of Northern Cyprus"
            ],
            decoyCountries: [
                "Portugal", "Switzerland", "Austria", "Hungary", "Serbia", "Macedonia", "Bulgaria", "Romania",
                "Ukraine", "Georgia", "Jordan", "Iraq", "Saudi Arabia", "Yemen", "Poland", "Germany",
                "United Kingdom", "Iran", "Sudan", "Mauritania"
            ],
            ambiguousCountries: ["United Kingdom"],
            level: .beginner
        ),
        SeaInfo(
            key: "sea_baltic",
            names: ["en": "Baltic Sea", "pl": "Morze Bałtyckie", "de": "Ostsee", "es": "Mar Báltico", "fr": "Mer Baltique", "he": "הים הבלטי"],
            region: "europe",
            coastalCountries: ["Poland", "Germany", "Denmark", "Sweden", "Finland", "Russia", "Estonia", "Latvia", "Lithuania"],
            decoyCountries: [
                "Norway", "Belarus", "Ukraine", "Czech Republic", "Slovakia", "Netherlands", "Belgium",
                "United Kingdom", "Iceland", "Hungary", "Austria", "Switzerland", "Romania"
            ],
            level: .beginner
        ),
        SeaInfo(
            key: "sea_north_sea",
            names: ["en": "North Sea", "pl": "Morze Północne", "de": "Nordsee", "es": "Mar del Norte", "fr": "Mer du Nord", "he": "הים הצפוני"],
            region: "europe",
            coastalCountries: ["United Kingdom", "Norway", "Denmark", "Germany", "Netherlands", "Belgium", "France"],
            decoyCountries: [
                "Ireland", "Sweden", "Finland", "Poland", "Iceland", "Spain", "Portugal", "Luxembourg",
                "Switzerland", "Austria", "Czech Republic", "Estonia", "Latvia"
            ],
            level: .beginner
        ),
        SeaInfo(
            key: "sea_black_sea",
            names: ["en": "Black Sea", "pl": "Morze Czarne", "de": "Schwarzes Meer", "es": "Mar Negro", "fr": "Mer Noire", "he": "הים השחור"],
            region: "europe",
            coastalCountries: ["Bulgaria", "Romania", "Ukraine", "Russia", "Georgia", "Turkey", "Abkhazia"],
            decoyCountries: [
                "Greece", "Moldova", "Serbia", "Hungary", "Slovakia", "Poland", "Belarus", "Armenia",
                "Azerbaijan", "Iran", "Iraq", "Syria", "Cyprus", "Croatia", "Kazakhstan"
            ],
            level: .beginner
        ),
        SeaInfo(
            key: "sea_red_sea",
            names: ["en": "Red Sea", "pl": "Morze Czerwone", "de": "Rotes Meer", "es": "Mar Rojo", "fr": "Mer Rouge", "he": "ים סוף"],
            region: "africa",
            coastalCountries: ["Egypt", "Sudan", "Eritrea", "Djibouti", "Yemen", "Saudi Arabia", "Jordan", "Israel"],
            decoyCountries: [
                "Ethiopia", "Somalia", "Oman", "United Arab Emirates", "Iraq", "Iran", "Syria", "Lebanon",
                "Libya", "Tunisia", "Kenya", "Qatar", "Kuwait", "Bahrain", "Turkey"
            ],
            level: .beginner
        ),
        SeaInfo(
            key: "sea_caribbean",
            names: ["en": "Caribbean Sea", "pl": "Morze Karaibskie", "de": "Karibisches Meer", "es": "Mar Caribe", "fr": "Mer des Caraïbes", "he": "הים הקריבי"],
            region: "americas",
            coastalCountries: [
                "Cuba", "Jamaica", "Haiti", "Dominican Republic", "Antigua and Barbuda", "Dominica", "Grenada",
                "Saint Kitts and Nevis", "Saint Lucia", "Saint Vincent and the Grenadines", "Trinidad and Tobago",
                "Barbados", "Mexico", "Belize", "Guatemala", "Honduras", "Nicaragua", "Costa Rica", "Panama",
                "Colombia", "Venezuela"
            ],
            decoyCountries: [
                "El Salvador", "Ecuador", "Peru", "Brazil", "Guyana", "Suriname", "Chile", "Argentina",
                "Bolivia", "Paraguay", "Uruguay", "Canada", "Bahamas"
            ],
            ambiguousCountries: ["United States", "United Kingdom", "France", "Netherlands"],
            level: .beginner
        ),
        SeaInfo(
            key: "sea_arabian_sea",
            names: ["en": "Arabian Sea", "pl": "Morze Arabskie", "de": "Arabisches Meer", "es": "Mar Arábigo", "fr": "Mer d'Arabie", "he": "הים הערבי"],
            region: "asia",
            coastalCountries: ["India", "Pakistan", "Iran", "Oman", "Yemen", "Somalia", "Maldives"],
            decoyCountries: [
                "Saudi Arabia", "United Arab Emirates", "Qatar", "Bahrain", "Kuwait", "Iraq", "Afghanistan",
                "Sri Lanka", "Bangladesh", "Myanmar", "Thailand", "Egypt", "Sudan", "Kenya", "Tanzania"
            ],
            level: .beginner
        ),
        SeaInfo(
            key: "sea_gulf_of_mexico",
            names: ["en": "Gulf of Mexico", "pl": "Zatoka Meksykańska", "de": "Golf von Mexiko", "es": "Golfo de México", "fr": "Golfe du Mexique", "he": "מפרץ מקסיקו"],
            region: "americas",
            coastalCountries: ["United States", "Mexico", "Cuba"],
            decoyCountries: [
                "Canada", "Bahamas", "Jamaica", "Haiti", "Dominican Republic", "Belize", "Guatemala",
                "Honduras", "Nicaragua", "Costa Rica", "Panama", "Colombia", "Venezuela"
            ],
            level: .beginner
        ),
        SeaInfo(
            key: "sea_caspian",
            names: ["en": "Caspian Sea", "pl": "Morze Kaspijskie", "de": "Kaspisches Meer", "es": "Mar Caspio", "fr": "Mer Caspienne", "he": "הים הכספי"],
            region: "asia",
            coastalCountries: ["Russia", "Kazakhstan", "Turkmenistan", "Iran", "Azerbaijan"],
            decoyCountries: [
                "Uzbekistan", "Georgia", "Armenia", "Turkey", "Ukraine", "Iraq", "Afghanistan",
                "Kyrgyzstan", "Tajikistan", "Pakistan", "Mongolia", "Belarus", "Romania"
            ],
            level: .beginner
        ),
        SeaInfo(
            key: "sea_dead_sea",
            names: ["en": "Dead Sea", "pl": "Morze Martwe", "de": "Totes Meer", "es": "Mar Muerto", "fr": "Mer Morte", "he": "ים המלח"],
            region: "asia",
            coastalCountries: ["Israel", "Jordan", "Palestine"],
            decoyCountries: [
                "Egypt", "Syria", "Lebanon", "Saudi Arabia", "Iraq", "Cyprus", "Turkey", "Iran", "Kuwait", "Yemen"
            ],
            level: .beginner
        ),
        SeaInfo(
            key: "sea_english_channel",
            names: ["en": "English Channel", "pl": "Kanał La Manche", "de": "Ärmelkanal", "es": "Canal de la Mancha", "fr": "La Manche", "he": "תעלת למאנש"],
            region: "europe",
            coastalCountries: ["United Kingdom", "France"],
            decoyCountries: [
                "Belgium", "Netherlands", "Ireland", "Spain", "Portugal", "Denmark", "Germany", "Norway", "Luxembourg"
            ],
            level: .beginner
        ),

        // MARK: - Easy (15)
        SeaInfo(
            key: "sea_adriatic",
            names: ["en": "Adriatic Sea", "pl": "Morze Adriatyckie", "de": "Adriatisches Meer", "es": "Mar Adriático", "fr": "Mer Adriatique", "he": "הים האדריאטי"],
            region: "europe",
            coastalCountries: ["Italy", "Slovenia", "Croatia", "Bosnia and Herzegovina", "Montenegro", "Albania"],
            decoyCountries: [
                "Greece", "Serbia", "Hungary", "Austria", "Switzerland", "France", "Malta",
                "Macedonia", "Bulgaria", "Romania", "Slovakia", "Czech Republic", "Turkey"
            ],
            level: .easy
        ),
        SeaInfo(
            key: "sea_aegean",
            names: ["en": "Aegean Sea", "pl": "Morze Egejskie", "de": "Ägäisches Meer", "es": "Mar Egeo", "fr": "Mer Égée", "he": "הים האגאי"],
            region: "europe",
            coastalCountries: ["Greece", "Turkey"],
            decoyCountries: [
                "Bulgaria", "Albania", "Macedonia", "Cyprus", "Italy", "Croatia", "Montenegro",
                "Egypt", "Syria", "Lebanon", "Romania", "Serbia", "Malta"
            ],
            level: .easy
        ),
        SeaInfo(
            key: "sea_norwegian",
            names: ["en": "Norwegian Sea", "pl": "Morze Norweskie", "de": "Norwegisches Meer", "es": "Mar de Noruega", "fr": "Mer de Norvège", "he": "הים הנורווגי"],
            region: "europe",
            coastalCountries: ["Norway", "Iceland", "United Kingdom"],
            decoyCountries: [
                "Sweden", "Finland", "Denmark", "Ireland", "Germany", "Netherlands", "Russia", "Canada", "Belgium", "France"
            ],
            level: .easy
        ),
        SeaInfo(
            key: "sea_irish",
            names: ["en": "Irish Sea", "pl": "Morze Irlandzkie", "de": "Irische See", "es": "Mar de Irlanda", "fr": "Mer d'Irlande", "he": "הים האירי"],
            region: "europe",
            coastalCountries: ["Ireland", "United Kingdom"],
            decoyCountries: [
                "France", "Iceland", "Belgium", "Netherlands", "Norway", "Denmark", "Spain", "Portugal", "Germany"
            ],
            level: .easy
        ),
        SeaInfo(
            key: "sea_bay_of_biscay",
            names: ["en": "Bay of Biscay", "pl": "Zatoka Biskajska", "de": "Golf von Biskaya", "es": "Golfo de Vizcaya", "fr": "Golfe de Gascogne", "he": "מפרץ ביסקאיה"],
            region: "europe",
            coastalCountries: ["France", "Spain"],
            decoyCountries: [
                "Portugal", "United Kingdom", "Ireland", "Andorra", "Italy", "Belgium", "Netherlands", "Morocco", "Switzerland"
            ],
            level: .easy
        ),
        SeaInfo(
            key: "sea_persian_gulf",
            names: ["en": "Persian Gulf", "pl": "Zatoka Perska", "de": "Persischer Golf", "es": "Golfo Pérsico", "fr": "Golfe Persique", "he": "המפרץ הפרסי"],
            region: "asia",
            coastalCountries: ["Iran", "Iraq", "Kuwait", "Saudi Arabia", "Bahrain", "Qatar", "United Arab Emirates", "Oman"],
            decoyCountries: [
                "Yemen", "Jordan", "Israel", "Syria", "Turkey", "Pakistan", "Afghanistan",
                "Turkmenistan", "Azerbaijan", "Egypt", "Lebanon", "India"
            ],
            level: .easy
        ),
        SeaInfo(
            key: "sea_bay_of_bengal",
            names: ["en": "Bay of Bengal", "pl": "Zatoka Bengalska", "de": "Golf von Bengalen", "es": "Bahía de Bengala", "fr": "Golfe du Bengale", "he": "מפרץ בנגל"],
            region: "asia",
            coastalCountries: ["India", "Bangladesh", "Myanmar", "Sri Lanka", "Thailand", "Indonesia"],
            decoyCountries: [
                "Nepal", "Bhutan", "Pakistan", "Maldives", "Malaysia", "Vietnam", "Cambodia",
                "Laos", "People's Republic of China", "Philippines", "Singapore", "Oman"
            ],
            level: .easy
        ),
        SeaInfo(
            key: "sea_south_china",
            names: ["en": "South China Sea", "pl": "Morze Południowochińskie", "de": "Südchinesisches Meer", "es": "Mar de la China Meridional", "fr": "Mer de Chine méridionale", "he": "ים סין הדרומי"],
            region: "asia",
            coastalCountries: ["People's Republic of China", "Republic of China", "Vietnam", "Philippines", "Malaysia", "Brunei", "Indonesia", "Cambodia", "Thailand", "Singapore"],
            decoyCountries: [
                "Laos", "Myanmar", "Japan", "South Korea", "North Korea", "India", "Bangladesh",
                "Sri Lanka", "Australia", "Papua New Guinea", "East Timor", "Mongolia"
            ],
            level: .easy
        ),
        SeaInfo(
            key: "sea_of_japan",
            names: ["en": "Sea of Japan", "pl": "Morze Japońskie", "de": "Japanisches Meer", "es": "Mar de Japón", "fr": "Mer du Japon", "he": "ים יפן"],
            region: "asia",
            coastalCountries: ["Japan", "South Korea", "North Korea", "Russia"],
            decoyCountries: [
                "People's Republic of China", "Republic of China", "Mongolia", "Philippines",
                "Vietnam", "United States", "Canada", "Indonesia", "Thailand"
            ],
            level: .easy
        ),
        SeaInfo(
            key: "sea_coral",
            names: ["en": "Coral Sea", "pl": "Morze Koralowe", "de": "Korallenmeer", "es": "Mar del Coral", "fr": "Mer de Corail", "he": "ים האלמוגים"],
            region: "oceania",
            coastalCountries: ["Australia", "Papua New Guinea", "Solomon Islands", "Vanuatu"],
            decoyCountries: [
                "New Zealand", "Fiji", "Indonesia", "East Timor", "Philippines", "Samoa",
                "Tonga", "Palau", "Japan", "Marshall Islands", "Kiribati"
            ],
            ambiguousCountries: ["France"],
            level: .easy
        ),
        SeaInfo(
            key: "sea_tasman",
            names: ["en": "Tasman Sea", "pl": "Morze Tasmana", "de": "Tasmansee", "es": "Mar de Tasmania", "fr": "Mer de Tasman", "he": "ים טסמן"],
            region: "oceania",
            coastalCountries: ["Australia", "New Zealand"],
            decoyCountries: [
                "Papua New Guinea", "Indonesia", "Fiji", "Vanuatu", "Solomon Islands",
                "Samoa", "Tonga", "East Timor", "Philippines", "Chile"
            ],
            level: .easy
        ),
        SeaInfo(
            key: "sea_bering",
            names: ["en": "Bering Sea", "pl": "Morze Beringa", "de": "Beringmeer", "es": "Mar de Bering", "fr": "Mer de Béring", "he": "ים ברינג"],
            region: "arctic",
            coastalCountries: ["Russia", "United States"],
            decoyCountries: [
                "Canada", "Japan", "Norway", "Iceland", "Denmark", "South Korea", "North Korea", "People's Republic of China", "Mongolia"
            ],
            level: .easy
        ),
        SeaInfo(
            key: "sea_hudson_bay",
            names: ["en": "Hudson Bay", "pl": "Zatoka Hudsona", "de": "Hudson Bay", "es": "Bahía de Hudson", "fr": "Baie d'Hudson", "he": "מפרץ הדסון"],
            region: "americas",
            coastalCountries: ["Canada"],
            decoyCountries: [
                "United States", "Denmark", "Iceland", "Norway", "Russia", "Mexico", "United Kingdom", "Ireland"
            ],
            level: .easy
        ),
        SeaInfo(
            key: "sea_gulf_of_california",
            names: ["en": "Gulf of California", "pl": "Zatoka Kalifornijska", "de": "Golf von Kalifornien", "es": "Golfo de California", "fr": "Golfe de Californie", "he": "מפרץ קליפורניה"],
            region: "americas",
            coastalCountries: ["Mexico"],
            decoyCountries: [
                "United States", "Canada", "Guatemala", "Belize", "El Salvador", "Honduras", "Nicaragua", "Costa Rica", "Cuba", "Panama"
            ],
            level: .easy
        ),
        SeaInfo(
            key: "sea_tyrrhenian",
            names: ["en": "Tyrrhenian Sea", "pl": "Morze Tyrreńskie", "de": "Tyrrhenisches Meer", "es": "Mar Tirreno", "fr": "Mer Tyrrhénienne", "he": "הים הטירני"],
            region: "europe",
            coastalCountries: ["Italy", "France"],
            decoyCountries: [
                "Spain", "Malta", "Tunisia", "Croatia", "Slovenia", "Greece", "Albania",
                "Montenegro", "Monaco", "Algeria", "Libya", "Switzerland"
            ],
            level: .easy
        ),

        // MARK: - Medium (15)
        SeaInfo(
            key: "sea_ionian",
            names: ["en": "Ionian Sea", "pl": "Morze Jońskie", "de": "Ionisches Meer", "es": "Mar Jónico", "fr": "Mer Ionienne", "he": "הים היוני"],
            region: "europe",
            coastalCountries: ["Italy", "Greece", "Albania"],
            decoyCountries: [
                "Croatia", "Montenegro", "Bosnia and Herzegovina", "Slovenia", "Malta",
                "Turkey", "Tunisia", "Libya", "Cyprus", "Macedonia", "Bulgaria", "Serbia"
            ],
            level: .medium
        ),
        SeaInfo(
            key: "sea_barents",
            names: ["en": "Barents Sea", "pl": "Morze Barentsa", "de": "Barentssee", "es": "Mar de Barents", "fr": "Mer de Barents", "he": "ים ברנץ"],
            region: "arctic",
            coastalCountries: ["Norway", "Russia"],
            decoyCountries: [
                "Finland", "Sweden", "Iceland", "Denmark", "United Kingdom", "Canada", "United States", "Estonia", "Latvia"
            ],
            level: .medium
        ),
        SeaInfo(
            key: "sea_of_azov",
            names: ["en": "Sea of Azov", "pl": "Morze Azowskie", "de": "Asowsches Meer", "es": "Mar de Azov", "fr": "Mer d'Azov", "he": "ים אזוב"],
            region: "europe",
            coastalCountries: ["Ukraine", "Russia"],
            decoyCountries: [
                "Georgia", "Romania", "Bulgaria", "Turkey", "Belarus", "Moldova", "Kazakhstan", "Armenia", "Azerbaijan", "Poland"
            ],
            level: .medium
        ),
        SeaInfo(
            key: "sea_yellow",
            names: ["en": "Yellow Sea", "pl": "Morze Żółte", "de": "Gelbes Meer", "es": "Mar Amarillo", "fr": "Mer Jaune", "he": "הים הצהוב"],
            region: "asia",
            coastalCountries: ["People's Republic of China", "North Korea", "South Korea"],
            decoyCountries: [
                "Japan", "Republic of China", "Russia", "Vietnam", "Philippines", "Mongolia", "Thailand", "Indonesia", "Malaysia"
            ],
            level: .medium
        ),
        SeaInfo(
            key: "sea_east_china",
            names: ["en": "East China Sea", "pl": "Morze Wschodniochińskie", "de": "Ostchinesisches Meer", "es": "Mar de la China Oriental", "fr": "Mer de Chine orientale", "he": "ים סין המזרחי"],
            region: "asia",
            coastalCountries: ["People's Republic of China", "Japan", "Republic of China", "South Korea"],
            decoyCountries: [
                "North Korea", "Philippines", "Vietnam", "Russia", "Mongolia", "Malaysia", "Indonesia", "Thailand", "Brunei"
            ],
            level: .medium
        ),
        SeaInfo(
            key: "sea_andaman",
            names: ["en": "Andaman Sea", "pl": "Morze Andamańskie", "de": "Andamanensee", "es": "Mar de Andamán", "fr": "Mer d'Andaman", "he": "ים אנדמן"],
            region: "asia",
            coastalCountries: ["Myanmar", "Thailand", "India", "Malaysia", "Indonesia"],
            decoyCountries: [
                "Bangladesh", "Sri Lanka", "Cambodia", "Vietnam", "Laos", "Singapore",
                "Philippines", "People's Republic of China", "Maldives", "Brunei", "Nepal"
            ],
            level: .medium
        ),
        SeaInfo(
            key: "sea_gulf_of_thailand",
            names: ["en": "Gulf of Thailand", "pl": "Zatoka Tajlandzka", "de": "Golf von Thailand", "es": "Golfo de Tailandia", "fr": "Golfe de Thaïlande", "he": "מפרץ תאילנד"],
            region: "asia",
            coastalCountries: ["Thailand", "Cambodia", "Vietnam", "Malaysia"],
            decoyCountries: [
                "Laos", "Myanmar", "Singapore", "Indonesia", "Brunei", "Philippines",
                "People's Republic of China", "Bangladesh", "India", "East Timor"
            ],
            level: .medium
        ),
        SeaInfo(
            key: "sea_gulf_of_aden",
            names: ["en": "Gulf of Aden", "pl": "Zatoka Adeńska", "de": "Golf von Aden", "es": "Golfo de Adén", "fr": "Golfe d'Aden", "he": "מפרץ עדן"],
            region: "africa",
            coastalCountries: ["Yemen", "Somalia", "Somaliland", "Djibouti"],
            decoyCountries: [
                "Oman", "Saudi Arabia", "Eritrea", "Ethiopia", "Sudan", "Egypt", "Kenya",
                "United Arab Emirates", "Qatar", "Jordan", "Israel"
            ],
            level: .medium
        ),
        SeaInfo(
            key: "sea_gulf_of_oman",
            names: ["en": "Gulf of Oman", "pl": "Zatoka Omańska", "de": "Golf von Oman", "es": "Golfo de Omán", "fr": "Golfe d'Oman", "he": "מפרץ עומאן"],
            region: "asia",
            coastalCountries: ["Oman", "Iran", "United Arab Emirates", "Pakistan"],
            decoyCountries: [
                "Yemen", "Saudi Arabia", "Qatar", "Bahrain", "Kuwait", "Iraq", "India", "Afghanistan", "Somalia"
            ],
            level: .medium
        ),
        SeaInfo(
            key: "sea_gulf_of_guinea",
            names: ["en": "Gulf of Guinea", "pl": "Zatoka Gwinejska", "de": "Golf von Guinea", "es": "Golfo de Guinea", "fr": "Golfe de Guinée", "he": "מפרץ גינאה"],
            region: "africa",
            coastalCountries: ["Liberia", "Cote d'Ivoire", "Ghana", "Togo", "Benin", "Nigeria", "Cameroon", "Equatorial Guinea", "Gabon", "Sao Tome and Principe"],
            decoyCountries: [
                "Guinea", "Guinea-Bissau", "Senegal", "Gambia", "Sierra Leone", "Angola",
                "Democratic Republic of the Congo", "Republic of the Congo", "Mali", "Niger", "Chad", "Burkina Faso"
            ],
            level: .medium
        ),
        SeaInfo(
            key: "sea_mozambique_channel",
            names: ["en": "Mozambique Channel", "pl": "Kanał Mozambicki", "de": "Straße von Mosambik", "es": "Canal de Mozambique", "fr": "Canal du Mozambique", "he": "תעלת מוזמביק"],
            region: "africa",
            coastalCountries: ["Mozambique", "Madagascar", "Comoros"],
            decoyCountries: [
                "South Africa", "Tanzania", "Kenya", "Zimbabwe", "Malawi", "Zambia",
                "Mauritius", "Seychelles", "Somalia", "Angola", "Namibia", "Botswana"
            ],
            ambiguousCountries: ["France"],
            level: .medium
        ),
        SeaInfo(
            key: "sea_philippine",
            names: ["en": "Philippine Sea", "pl": "Morze Filipińskie", "de": "Philippinensee", "es": "Mar de Filipinas", "fr": "Mer des Philippines", "he": "ים הפיליפינים"],
            region: "asia",
            coastalCountries: ["Philippines", "Japan", "Republic of China", "Palau", "Federated States of Micronesia"],
            decoyCountries: [
                "People's Republic of China", "Vietnam", "Indonesia", "Malaysia", "Brunei",
                "South Korea", "North Korea", "Papua New Guinea", "Australia", "Thailand"
            ],
            ambiguousCountries: ["United States"],
            level: .medium
        ),
        SeaInfo(
            key: "sea_java",
            names: ["en": "Java Sea", "pl": "Morze Jawajskie", "de": "Javasee", "es": "Mar de Java", "fr": "Mer de Java", "he": "ים ג'אווה"],
            region: "asia",
            coastalCountries: ["Indonesia"],
            decoyCountries: [
                "Malaysia", "Singapore", "Brunei", "Philippines", "East Timor", "Australia",
                "Papua New Guinea", "Thailand", "Vietnam", "Cambodia"
            ],
            level: .medium
        ),
        SeaInfo(
            key: "sea_of_okhotsk",
            names: ["en": "Sea of Okhotsk", "pl": "Morze Ochockie", "de": "Ochotskisches Meer", "es": "Mar de Ojotsk", "fr": "Mer d'Okhotsk", "he": "ים אוחוצק"],
            region: "asia",
            coastalCountries: ["Russia", "Japan"],
            decoyCountries: [
                "People's Republic of China", "South Korea", "North Korea", "United States",
                "Canada", "Mongolia", "Kazakhstan", "Philippines", "Republic of China"
            ],
            level: .medium
        ),
        SeaInfo(
            key: "sea_gulf_of_alaska",
            names: ["en": "Gulf of Alaska", "pl": "Zatoka Alaska", "de": "Golf von Alaska", "es": "Golfo de Alaska", "fr": "Golfe d'Alaska", "he": "מפרץ אלסקה"],
            region: "americas",
            coastalCountries: ["United States", "Canada"],
            decoyCountries: [
                "Russia", "Mexico", "Japan", "Iceland", "Norway", "Denmark", "United Kingdom"
            ],
            level: .medium
        ),

        // MARK: - Hard (15)
        SeaInfo(
            key: "sea_ligurian",
            names: ["en": "Ligurian Sea", "pl": "Morze Liguryjskie", "de": "Ligurisches Meer", "es": "Mar de Liguria", "fr": "Mer Ligure", "he": "הים הליגורי"],
            region: "europe",
            coastalCountries: ["Italy", "France", "Monaco"],
            decoyCountries: [
                "Spain", "Switzerland", "Austria", "Slovenia", "Croatia", "Malta",
                "Tunisia", "Andorra", "Greece", "San Marino"
            ],
            level: .hard
        ),
        SeaInfo(
            key: "sea_alboran",
            names: ["en": "Alboran Sea", "pl": "Morze Alborańskie", "de": "Alborán-Meer", "es": "Mar de Alborán", "fr": "Mer d'Alboran", "he": "ים אלבוראן"],
            region: "europe",
            coastalCountries: ["Spain", "Morocco", "Algeria"],
            decoyCountries: [
                "Portugal", "France", "Tunisia", "Italy", "Libya", "Mauritania", "Western Sahara", "Andorra"
            ],
            ambiguousCountries: ["United Kingdom"],
            level: .hard
        ),
        SeaInfo(
            key: "sea_balearic",
            names: ["en": "Balearic Sea", "pl": "Morze Balearskie", "de": "Balearisches Meer", "es": "Mar Balear", "fr": "Mer des Baléares", "he": "הים הבלארי"],
            region: "europe",
            coastalCountries: ["Spain"],
            decoyCountries: [
                "France", "Italy", "Portugal", "Morocco", "Algeria", "Tunisia", "Andorra", "Monaco", "Malta"
            ],
            level: .hard
        ),
        SeaInfo(
            key: "sea_celtic",
            names: ["en": "Celtic Sea", "pl": "Morze Celtyckie", "de": "Keltische See", "es": "Mar Celta", "fr": "Mer Celtique", "he": "הים הקלטי"],
            region: "europe",
            coastalCountries: ["Ireland", "United Kingdom", "France"],
            decoyCountries: [
                "Spain", "Portugal", "Belgium", "Netherlands", "Denmark", "Norway", "Iceland", "Germany"
            ],
            level: .hard
        ),
        SeaInfo(
            key: "sea_gulf_of_bothnia",
            names: ["en": "Gulf of Bothnia", "pl": "Zatoka Botnicka", "de": "Bottnischer Meerbusen", "es": "Golfo de Botnia", "fr": "Golfe de Botnie", "he": "מפרץ בוטניה"],
            region: "europe",
            coastalCountries: ["Sweden", "Finland"],
            decoyCountries: [
                "Norway", "Russia", "Estonia", "Latvia", "Lithuania", "Denmark", "Poland", "Germany", "Iceland"
            ],
            level: .hard
        ),
        SeaInfo(
            key: "sea_gulf_of_finland",
            names: ["en": "Gulf of Finland", "pl": "Zatoka Fińska", "de": "Finnischer Meerbusen", "es": "Golfo de Finlandia", "fr": "Golfe de Finlande", "he": "מפרץ פינלנד"],
            region: "europe",
            coastalCountries: ["Finland", "Russia", "Estonia"],
            decoyCountries: [
                "Sweden", "Latvia", "Lithuania", "Norway", "Poland", "Belarus", "Denmark", "Germany"
            ],
            level: .hard
        ),
        SeaInfo(
            key: "sea_of_marmara",
            names: ["en": "Sea of Marmara", "pl": "Morze Marmara", "de": "Marmarameer", "es": "Mar de Mármara", "fr": "Mer de Marmara", "he": "ים מרמרה"],
            region: "europe",
            coastalCountries: ["Turkey"],
            decoyCountries: [
                "Greece", "Bulgaria", "Romania", "Ukraine", "Georgia", "Cyprus", "Syria", "Russia", "Macedonia", "Albania"
            ],
            level: .hard
        ),
        SeaInfo(
            key: "sea_of_crete",
            names: ["en": "Sea of Crete", "pl": "Morze Kreteńskie", "de": "Kretisches Meer", "es": "Mar de Creta", "fr": "Mer de Crète", "he": "ים כרתים"],
            region: "europe",
            coastalCountries: ["Greece"],
            decoyCountries: [
                "Turkey", "Cyprus", "Egypt", "Libya", "Italy", "Malta", "Albania", "Bulgaria", "Lebanon", "Israel"
            ],
            level: .hard
        ),
        SeaInfo(
            key: "sea_levantine",
            names: ["en": "Levantine Sea", "pl": "Morze Lewantyńskie", "de": "Levantinisches Meer", "es": "Mar Levantino", "fr": "Mer du Levant", "he": "הים הלבנטיני"],
            region: "asia",
            coastalCountries: ["Turkey", "Syria", "Lebanon", "Israel", "Palestine", "Egypt", "Cyprus", "Turkish Republic of Northern Cyprus", "Greece"],
            decoyCountries: [
                "Jordan", "Iraq", "Saudi Arabia", "Libya", "Tunisia", "Iran", "Bulgaria", "Albania", "Italy", "Yemen"
            ],
            level: .hard
        ),
        SeaInfo(
            key: "sea_gulf_of_aqaba",
            names: ["en": "Gulf of Aqaba", "pl": "Zatoka Akaba", "de": "Golf von Akaba", "es": "Golfo de Aqaba", "fr": "Golfe d'Aqaba", "he": "מפרץ אילת"],
            region: "asia",
            coastalCountries: ["Israel", "Jordan", "Egypt", "Saudi Arabia"],
            decoyCountries: [
                "Palestine", "Lebanon", "Syria", "Iraq", "Yemen", "Sudan", "Eritrea", "Cyprus", "Kuwait", "Oman"
            ],
            level: .hard
        ),
        SeaInfo(
            key: "sea_celebes",
            names: ["en": "Celebes Sea", "pl": "Morze Celebes", "de": "Celebessee", "es": "Mar de Célebes", "fr": "Mer de Célèbes", "he": "ים סלבס"],
            region: "asia",
            coastalCountries: ["Indonesia", "Malaysia", "Philippines"],
            decoyCountries: [
                "Brunei", "East Timor", "Papua New Guinea", "Australia", "Vietnam", "Singapore", "Thailand", "Palau", "Cambodia"
            ],
            level: .hard
        ),
        SeaInfo(
            key: "sea_arafura",
            names: ["en": "Arafura Sea", "pl": "Morze Arafura", "de": "Arafurasee", "es": "Mar de Arafura", "fr": "Mer d'Arafura", "he": "ים אראפורה"],
            region: "oceania",
            coastalCountries: ["Australia", "Indonesia", "Papua New Guinea"],
            decoyCountries: [
                "East Timor", "New Zealand", "Philippines", "Malaysia", "Solomon Islands", "Vanuatu", "Fiji", "Palau", "Singapore"
            ],
            level: .hard
        ),
        SeaInfo(
            key: "sea_timor",
            names: ["en": "Timor Sea", "pl": "Morze Timor", "de": "Timorsee", "es": "Mar de Timor", "fr": "Mer de Timor", "he": "ים טימור"],
            region: "oceania",
            coastalCountries: ["East Timor", "Indonesia", "Australia"],
            decoyCountries: [
                "Papua New Guinea", "Malaysia", "Philippines", "New Zealand", "Singapore", "Brunei", "Vietnam", "Solomon Islands"
            ],
            level: .hard
        ),
        SeaInfo(
            key: "sea_gulf_of_st_lawrence",
            names: ["en": "Gulf of St. Lawrence", "pl": "Zatoka Świętego Wawrzyńca", "de": "Sankt-Lorenz-Golf", "es": "Golfo de San Lorenzo", "fr": "Golfe du Saint-Laurent", "he": "מפרץ סנט לורנס"],
            region: "americas",
            coastalCountries: ["Canada"],
            decoyCountries: [
                "United States", "Iceland", "Denmark", "Mexico", "Cuba", "Norway", "Ireland", "United Kingdom"
            ],
            ambiguousCountries: ["France"],
            level: .hard
        ),
        SeaInfo(
            key: "sea_strait_of_gibraltar",
            names: ["en": "Strait of Gibraltar", "pl": "Cieśnina Gibraltarska", "de": "Straße von Gibraltar", "es": "Estrecho de Gibraltar", "fr": "Détroit de Gibraltar", "he": "מצר גיברלטר"],
            region: "europe",
            coastalCountries: ["Spain", "Morocco"],
            decoyCountries: [
                "Portugal", "Algeria", "Tunisia", "France", "Italy", "Mauritania", "Western Sahara", "Andorra"
            ],
            ambiguousCountries: ["United Kingdom"],
            level: .hard
        ),

        // MARK: - Ultimate (15)
        SeaInfo(
            key: "sea_kara",
            names: ["en": "Kara Sea", "pl": "Morze Karskie", "de": "Karasee", "es": "Mar de Kara", "fr": "Mer de Kara", "he": "ים קארה"],
            region: "arctic",
            coastalCountries: ["Russia"],
            decoyCountries: ["Norway", "Finland", "Kazakhstan", "Mongolia", "Canada", "United States", "Iceland", "Denmark", "Sweden"],
            level: .ultimate
        ),
        SeaInfo(
            key: "sea_laptev",
            names: ["en": "Laptev Sea", "pl": "Morze Łaptiewów", "de": "Laptewsee", "es": "Mar de Láptev", "fr": "Mer des Laptev", "he": "ים לפטב"],
            region: "arctic",
            coastalCountries: ["Russia"],
            decoyCountries: ["Canada", "United States", "Norway", "Japan", "Mongolia", "Kazakhstan", "People's Republic of China", "Finland"],
            level: .ultimate
        ),
        SeaInfo(
            key: "sea_east_siberian",
            names: ["en": "East Siberian Sea", "pl": "Morze Wschodniosyberyjskie", "de": "Ostsibirische See", "es": "Mar de Siberia Oriental", "fr": "Mer de Sibérie orientale", "he": "ים סיביר המזרחי"],
            region: "arctic",
            coastalCountries: ["Russia"],
            decoyCountries: ["United States", "Canada", "Japan", "Norway", "People's Republic of China", "Mongolia", "South Korea", "North Korea"],
            level: .ultimate
        ),
        SeaInfo(
            key: "sea_chukchi",
            names: ["en": "Chukchi Sea", "pl": "Morze Czukockie", "de": "Tschuktschensee", "es": "Mar de Chukchi", "fr": "Mer des Tchouktches", "he": "ים צ'וקצ'י"],
            region: "arctic",
            coastalCountries: ["Russia", "United States"],
            decoyCountries: ["Canada", "Japan", "Norway", "Iceland", "Denmark", "Mongolia", "People's Republic of China"],
            level: .ultimate
        ),
        SeaInfo(
            key: "sea_beaufort",
            names: ["en": "Beaufort Sea", "pl": "Morze Beauforta", "de": "Beaufortsee", "es": "Mar de Beaufort", "fr": "Mer de Beaufort", "he": "ים בופור"],
            region: "arctic",
            coastalCountries: ["Canada", "United States"],
            decoyCountries: ["Russia", "Denmark", "Iceland", "Norway", "United Kingdom", "Sweden", "Finland"],
            level: .ultimate
        ),
        SeaInfo(
            key: "sea_greenland",
            names: ["en": "Greenland Sea", "pl": "Morze Grenlandzkie", "de": "Grönlandsee", "es": "Mar de Groenlandia", "fr": "Mer du Groenland", "he": "ים גרינלנד"],
            region: "arctic",
            coastalCountries: ["Denmark", "Iceland", "Norway"],
            decoyCountries: ["Canada", "United States", "Russia", "United Kingdom", "Sweden", "Finland", "Ireland"],
            level: .ultimate
        ),
        SeaInfo(
            key: "sea_baffin_bay",
            names: ["en": "Baffin Bay", "pl": "Zatoka Baffina", "de": "Baffinbai", "es": "Bahía de Baffin", "fr": "Baie de Baffin", "he": "מפרץ באפין"],
            region: "arctic",
            coastalCountries: ["Canada", "Denmark"],
            decoyCountries: ["United States", "Iceland", "Norway", "Russia", "United Kingdom", "Ireland", "Sweden"],
            level: .ultimate
        ),
        SeaInfo(
            key: "sea_labrador",
            names: ["en": "Labrador Sea", "pl": "Morze Labradorskie", "de": "Labradorsee", "es": "Mar de Labrador", "fr": "Mer du Labrador", "he": "ים לברדור"],
            region: "americas",
            coastalCountries: ["Canada", "Denmark"],
            decoyCountries: ["United States", "Iceland", "Norway", "United Kingdom", "Ireland", "Russia", "France"],
            level: .ultimate
        ),
        SeaInfo(
            key: "sea_sulu",
            names: ["en": "Sulu Sea", "pl": "Morze Sulu", "de": "Sulusee", "es": "Mar de Joló", "fr": "Mer de Sulu", "he": "ים סולו"],
            region: "asia",
            coastalCountries: ["Philippines", "Malaysia"],
            decoyCountries: ["Indonesia", "Brunei", "Vietnam", "Thailand", "Singapore", "Republic of China", "People's Republic of China", "East Timor", "Palau"],
            level: .ultimate
        ),
        SeaInfo(
            key: "sea_banda",
            names: ["en": "Banda Sea", "pl": "Morze Banda", "de": "Bandasee", "es": "Mar de Banda", "fr": "Mer de Banda", "he": "ים בנדה"],
            region: "asia",
            coastalCountries: ["Indonesia", "East Timor"],
            decoyCountries: ["Australia", "Papua New Guinea", "Philippines", "Malaysia", "Brunei", "Singapore", "Solomon Islands", "Palau"],
            level: .ultimate
        ),
        SeaInfo(
            key: "sea_flores",
            names: ["en": "Flores Sea", "pl": "Morze Flores", "de": "Floressee", "es": "Mar de Flores", "fr": "Mer de Flores", "he": "ים פלורס"],
            region: "asia",
            coastalCountries: ["Indonesia"],
            decoyCountries: ["East Timor", "Australia", "Malaysia", "Philippines", "Papua New Guinea", "Brunei", "Singapore", "Vietnam"],
            level: .ultimate
        ),
        SeaInfo(
            key: "sea_molucca",
            names: ["en": "Molucca Sea", "pl": "Morze Moluckie", "de": "Molukkensee", "es": "Mar de las Molucas", "fr": "Mer des Moluques", "he": "ים מלוקה"],
            region: "asia",
            coastalCountries: ["Indonesia"],
            decoyCountries: ["Philippines", "Malaysia", "East Timor", "Papua New Guinea", "Australia", "Palau", "Brunei", "Singapore"],
            level: .ultimate
        ),
        SeaInfo(
            key: "sea_bismarck",
            names: ["en": "Bismarck Sea", "pl": "Morze Bismarcka", "de": "Bismarcksee", "es": "Mar de Bismarck", "fr": "Mer de Bismarck", "he": "ים ביסמרק"],
            region: "oceania",
            coastalCountries: ["Papua New Guinea"],
            decoyCountries: ["Indonesia", "Australia", "Solomon Islands", "Vanuatu", "Fiji", "Palau", "Federated States of Micronesia", "Philippines", "East Timor"],
            level: .ultimate
        ),
        SeaInfo(
            key: "sea_solomon",
            names: ["en": "Solomon Sea", "pl": "Morze Salomona", "de": "Salomonensee", "es": "Mar de Salomón", "fr": "Mer des Salomon", "he": "ים שלמה"],
            region: "oceania",
            coastalCountries: ["Papua New Guinea", "Solomon Islands"],
            decoyCountries: ["Australia", "Vanuatu", "Fiji", "Indonesia", "New Zealand", "Nauru", "Kiribati", "Palau", "East Timor"],
            level: .ultimate
        ),
        SeaInfo(
            key: "sea_strait_of_malacca",
            names: ["en": "Strait of Malacca", "pl": "Cieśnina Malakka", "de": "Straße von Malakka", "es": "Estrecho de Malaca", "fr": "Détroit de Malacca", "he": "מצר מלאקה"],
            region: "asia",
            coastalCountries: ["Malaysia", "Indonesia", "Singapore", "Thailand"],
            decoyCountries: [
                "Brunei", "Vietnam", "Cambodia", "Myanmar", "Philippines", "Laos", "India", "Sri Lanka", "Bangladesh", "East Timor"
            ],
            level: .ultimate
        ),

        // MARK: - Godlike (15)
        SeaInfo(
            key: "sea_white",
            names: ["en": "White Sea", "pl": "Morze Białe", "de": "Weißes Meer", "es": "Mar Blanco", "fr": "Mer Blanche", "he": "הים הלבן"],
            region: "europe",
            coastalCountries: ["Russia"],
            decoyCountries: ["Finland", "Norway", "Sweden", "Estonia", "Latvia", "Lithuania", "Belarus", "Poland", "Iceland"],
            level: .godlike
        ),
        SeaInfo(
            key: "sea_pechora",
            names: ["en": "Pechora Sea", "pl": "Morze Peczorskie", "de": "Petschorasee", "es": "Mar de Pechora", "fr": "Mer de Petchora", "he": "ים פצ'ורה"],
            region: "arctic",
            coastalCountries: ["Russia"],
            decoyCountries: ["Norway", "Finland", "Sweden", "Kazakhstan", "Estonia", "Latvia", "Belarus", "Iceland"],
            level: .godlike
        ),
        SeaInfo(
            key: "sea_wadden",
            names: ["en": "Wadden Sea", "pl": "Morze Wattowe", "de": "Wattenmeer", "es": "Mar de Frisia", "fr": "Mer des Wadden", "he": "ים ואדן"],
            region: "europe",
            coastalCountries: ["Netherlands", "Germany", "Denmark"],
            decoyCountries: ["Belgium", "United Kingdom", "Norway", "Sweden", "France", "Poland", "Luxembourg", "Ireland"],
            level: .godlike
        ),
        SeaInfo(
            key: "sea_kattegat",
            names: ["en": "Kattegat", "pl": "Kattegat", "de": "Kattegat", "es": "Kattegat", "fr": "Kattegat", "he": "קטגט"],
            region: "europe",
            coastalCountries: ["Denmark", "Sweden"],
            decoyCountries: ["Norway", "Germany", "Poland", "Finland", "Netherlands", "United Kingdom", "Estonia", "Latvia"],
            level: .godlike
        ),
        SeaInfo(
            key: "sea_skagerrak",
            names: ["en": "Skagerrak", "pl": "Skagerrak", "de": "Skagerrak", "es": "Skagerrak", "fr": "Skagerrak", "he": "סקאגראק"],
            region: "europe",
            coastalCountries: ["Norway", "Denmark", "Sweden"],
            decoyCountries: ["Germany", "Netherlands", "United Kingdom", "Finland", "Belgium", "Poland", "Iceland"],
            level: .godlike
        ),
        SeaInfo(
            key: "sea_gulf_of_riga",
            names: ["en": "Gulf of Riga", "pl": "Zatoka Ryska", "de": "Rigaischer Meerbusen", "es": "Golfo de Riga", "fr": "Golfe de Riga", "he": "מפרץ ריגה"],
            region: "europe",
            coastalCountries: ["Latvia", "Estonia"],
            decoyCountries: ["Lithuania", "Russia", "Finland", "Sweden", "Poland", "Belarus", "Denmark", "Germany"],
            level: .godlike
        ),
        SeaInfo(
            key: "sea_gulf_of_tonkin",
            names: ["en": "Gulf of Tonkin", "pl": "Zatoka Tonkińska", "de": "Golf von Tonkin", "es": "Golfo de Tonkín", "fr": "Golfe du Tonkin", "he": "מפרץ טונקין"],
            region: "asia",
            coastalCountries: ["Vietnam", "People's Republic of China"],
            decoyCountries: ["Laos", "Cambodia", "Thailand", "Malaysia", "Philippines", "Republic of China", "Myanmar", "Brunei"],
            level: .godlike
        ),
        SeaInfo(
            key: "sea_bohai",
            names: ["en": "Bohai Sea", "pl": "Zatoka Pohaj", "de": "Bohai-Meer", "es": "Mar de Bohai", "fr": "Mer de Bohai", "he": "ים בוהאי"],
            region: "asia",
            coastalCountries: ["People's Republic of China"],
            decoyCountries: ["North Korea", "South Korea", "Japan", "Republic of China", "Russia", "Mongolia", "Vietnam", "Philippines"],
            level: .godlike
        ),
        SeaInfo(
            key: "sea_savu",
            names: ["en": "Savu Sea", "pl": "Morze Sawu", "de": "Sawusee", "es": "Mar de Savu", "fr": "Mer de Savu", "he": "ים סבו"],
            region: "asia",
            coastalCountries: ["Indonesia", "East Timor"],
            decoyCountries: ["Australia", "Papua New Guinea", "Philippines", "Malaysia", "Brunei", "Singapore", "Vietnam", "Solomon Islands"],
            level: .godlike
        ),
        SeaInfo(
            key: "sea_halmahera",
            names: ["en": "Halmahera Sea", "pl": "Morze Halmahera", "de": "Halmaherasee", "es": "Mar de Halmahera", "fr": "Mer d'Halmahera", "he": "ים הלמהרה"],
            region: "asia",
            coastalCountries: ["Indonesia"],
            decoyCountries: ["Papua New Guinea", "Philippines", "Palau", "East Timor", "Australia", "Malaysia", "Brunei", "Singapore"],
            level: .godlike
        ),
        SeaInfo(
            key: "sea_ceram",
            names: ["en": "Ceram Sea", "pl": "Morze Seram", "de": "Seramsee", "es": "Mar de Ceram", "fr": "Mer de Céram", "he": "ים סראם"],
            region: "asia",
            coastalCountries: ["Indonesia"],
            decoyCountries: ["Papua New Guinea", "East Timor", "Australia", "Philippines", "Malaysia", "Palau", "Solomon Islands", "Brunei"],
            level: .godlike
        ),
        SeaInfo(
            key: "sea_laccadive",
            names: ["en": "Laccadive Sea", "pl": "Morze Lakkadiwskie", "de": "Lakkadivensee", "es": "Mar de Laquedivas", "fr": "Mer des Laquedives", "he": "ים לקדיב"],
            region: "asia",
            coastalCountries: ["India", "Sri Lanka", "Maldives"],
            decoyCountries: ["Pakistan", "Bangladesh", "Myanmar", "Oman", "Yemen", "Thailand", "Indonesia", "Iran", "Nepal"],
            level: .godlike
        ),
        SeaInfo(
            key: "sea_gulf_of_sidra",
            names: ["en": "Gulf of Sidra", "pl": "Wielka Syrta", "de": "Große Syrte", "es": "Golfo de Sidra", "fr": "Golfe de Syrte", "he": "מפרץ סידרה"],
            region: "africa",
            coastalCountries: ["Libya"],
            decoyCountries: ["Tunisia", "Egypt", "Algeria", "Malta", "Italy", "Greece", "Morocco", "Sudan", "Chad", "Niger"],
            level: .godlike
        ),
        SeaInfo(
            key: "sea_gulf_of_venezuela",
            names: ["en": "Gulf of Venezuela", "pl": "Zatoka Wenezuelska", "de": "Golf von Venezuela", "es": "Golfo de Venezuela", "fr": "Golfe du Venezuela", "he": "מפרץ ונצואלה"],
            region: "americas",
            coastalCountries: ["Venezuela", "Colombia"],
            decoyCountries: ["Trinidad and Tobago", "Guyana", "Brazil", "Panama", "Costa Rica", "Ecuador", "Dominican Republic", "Jamaica", "Cuba"],
            ambiguousCountries: ["Netherlands"],
            level: .godlike
        ),
        SeaInfo(
            key: "sea_gulf_of_panama",
            names: ["en": "Gulf of Panama", "pl": "Zatoka Panamska", "de": "Golf von Panama", "es": "Golfo de Panamá", "fr": "Golfe de Panama", "he": "מפרץ פנמה"],
            region: "americas",
            coastalCountries: ["Panama"],
            decoyCountries: ["Colombia", "Costa Rica", "Ecuador", "Nicaragua", "Honduras", "El Salvador", "Venezuela", "Guatemala", "Peru", "Mexico"],
            level: .godlike
        )
    ]

    // MARK: - 49. Seas, Oceans & Coastlines Generator

    func generateSeasCountries(level: GameLevel, maxTime: Double) -> Question {
        let pool = seasCountriesPool(for: level)
        let sea = pool.randomElement() ?? Self.seaStorage[0]
        return makeSeasCountriesQuestion(from: sea, maxTime: maxTime)
    }

    func makeSeasCountriesQuestion(from sea: SeaInfo, maxTime: Double) -> Question {
        var seenCoastal = Set<String>()
        let validCoastal = sea.coastalCountries.filter {
            allCountries.contains($0) && seenCoastal.insert($0).inserted
        }
        let excludedSet = Set(validCoastal).union(sea.ambiguousCountries)

        let desiredCorrect: Int
        switch validCoastal.count {
        case 0, 1:
            desiredCorrect = max(1, validCoastal.count)
        case 2:
            desiredCorrect = Int.random(in: 1...2)
        case 3:
            desiredCorrect = Int.random(in: 1...3)
        default:
            desiredCorrect = [1, 2, 2, 3, 3, 4].randomElement() ?? 2
        }

        let chosenCorrect = Array(validCoastal.shuffled().prefix(desiredCorrect))
        let distractorCount = 4 - chosenCorrect.count

        let curatedDecoys = sea.decoyCountries.filter { !excludedSet.contains($0) && allCountries.contains($0) }.shuffled()
        let landlockedPool = Self.landlockedFallback.filter { !excludedSet.contains($0) && allCountries.contains($0) }.shuffled()
        let globalFallback = allCountries.filter { !excludedSet.contains($0) }.shuffled()

        var chosenDistractors: [String] = []
        var usedRaw = Set<String>(chosenCorrect)
        var usedLocalized = Set<String>(chosenCorrect.map { localizedCountryName(for: $0).lowercased() })

        for cand in (curatedDecoys + landlockedPool + globalFallback) {
            if chosenDistractors.count >= distractorCount { break }
            let locLower = localizedCountryName(for: cand).lowercased()
            if !usedRaw.contains(cand) && !usedLocalized.contains(locLower) {
                usedRaw.insert(cand)
                usedLocalized.insert(locLower)
                chosenDistractors.append(cand)
            }
        }

        var combined: [(String, Bool)] = chosenCorrect.map { ($0, true) } + chosenDistractors.map { ($0, false) }
        combined.shuffle()

        let options = combined.map { localizedCountryName(for: $0.0) }
        var correctIndices = Set<Int>()
        for (idx, entry) in combined.enumerated() where entry.1 {
            correctIndices.insert(idx)
        }

        return Question(
            itemKey: sea.key,
            text: localizedSeaName(for: sea),
            subtext: NSLocalizedString("prompt_sea_select_countries", comment: "Select all countries bordering this sea or ocean"),
            options: options,
            correctIndex: correctIndices.sorted().first ?? 0,
            maxTime: maxTime * 1.25,
            interactionMode: .multiSelect(correctIndices: correctIndices)
        )
    }
}
