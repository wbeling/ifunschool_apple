import Foundation

// MARK: - Biology: Cell Biology & Genetics (53)

enum CellGeneticsTopic: String, CaseIterable {
    case organelles
    case dnaRna
    case bloodGenetics
    case cellProcesses

    var names: [String: String] {
        switch self {
        case .organelles: return ["en": "Cell Organelles", "pl": "Organella komórkowe", "de": "Zellorganellen", "es": "Orgánulos celulares", "fr": "Organites cellulaires", "he": "אברוני התא"]
        case .dnaRna: return ["en": "DNA & RNA", "pl": "DNA i RNA", "de": "DNA & RNA", "es": "ADN y ARN", "fr": "ADN et ARN", "he": "DNA ו-RNA"]
        case .bloodGenetics: return ["en": "Genetics & Blood Types", "pl": "Genetyka i grupy krwi", "de": "Genetik & Blutgruppen", "es": "Genética y sangre", "fr": "Génétique et groupes sanguins", "he": "גנטיקה וסוגי דם"]
        case .cellProcesses: return ["en": "Cell Processes", "pl": "Procesy komórkowe", "de": "Zellprozesse", "es": "Procesos celulares", "fr": "Processus cellulaires", "he": "תהליכים תאיים"]
        }
    }
}

enum CellGeneticsMode {
    case singleChoice(correct: [String: String], distractors: [[String: String]])
    case multiSelect(correctOptions: [[String: String]], distractorOptions: [[String: String]])
}

struct CellGeneticsItem {
    let key: String
    let expression: [String: String]
    let prompts: [String: String]
    let subtextKey: String
    let summaryAnswer: [String: String]
    let explanation: [String: String]
    let topic: CellGeneticsTopic
    let mode: CellGeneticsMode
    let level: GameLevel
}

extension QuestionGenerator {

    var allCellGeneticsItems: [CellGeneticsItem] {
        Self.cellGeneticsStorage
    }

    func cellGeneticsByKey(_ key: String) -> CellGeneticsItem? {
        Self.cellGeneticsStorage.first { $0.key == key }
    }

    func cellGeneticsPool(for level: GameLevel) -> [CellGeneticsItem] {
        Self.cellGeneticsStorage.filter { $0.level == level }
    }

    func localizedCellTopic(for topic: CellGeneticsTopic) -> String {
        let lang = currentPreferredLanguageCode()
        return topic.names[lang] ?? topic.names["en"] ?? topic.rawValue.capitalized
    }

    func localizedCellExpression(for item: CellGeneticsItem) -> String {
        let lang = currentPreferredLanguageCode()
        return item.expression[lang] ?? item.expression["en"] ?? item.key
    }

    func localizedCellPrompt(for item: CellGeneticsItem) -> String {
        let lang = currentPreferredLanguageCode()
        return item.prompts[lang] ?? item.prompts["en"] ?? ""
    }

    func localizedCellSummary(for item: CellGeneticsItem) -> String {
        let lang = currentPreferredLanguageCode()
        return item.summaryAnswer[lang] ?? item.summaryAnswer["en"] ?? ""
    }

    func localizedCellExplanation(for item: CellGeneticsItem) -> String {
        let lang = currentPreferredLanguageCode()
        return item.explanation[lang] ?? item.explanation["en"] ?? ""
    }

    func localizedCellDetails(for item: CellGeneticsItem) -> [String] {
        let answerFmt = NSLocalizedString("cell_detail_answer", comment: "Answer: %@")
        let explFmt = NSLocalizedString("cell_detail_explanation", comment: "Explanation: %@")
        return [
            String(format: answerFmt, localizedCellSummary(for: item)),
            String(format: explFmt, localizedCellExplanation(for: item))
        ]
    }

    private static func cLoc(_ en: String, _ pl: String, _ de: String, _ es: String, _ fr: String, _ he: String) -> [String: String] {
        ["en": en, "pl": pl, "de": de, "es": es, "fr": fr, "he": he]
    }

    private static func cAll(_ value: String) -> [String: String] {
        ["en": value, "pl": value, "de": value, "es": value, "fr": value, "he": value]
    }

    private static func ltr(_ value: String) -> String {
        "\u{2066}\(value)\u{2069}"
    }

    private static func cSingle(
        _ id: String,
        _ level: GameLevel,
        _ topic: CellGeneticsTopic,
        _ subtextKey: String,
        expression: [String: String],
        prompt: [String: String],
        correct: [String: String],
        distractors: [[String: String]],
        explanation: [String: String]
    ) -> CellGeneticsItem {
        CellGeneticsItem(
            key: "cell_\(id)",
            expression: expression,
            prompts: prompt,
            subtextKey: subtextKey,
            summaryAnswer: correct,
            explanation: explanation,
            topic: topic,
            mode: .singleChoice(correct: correct, distractors: distractors),
            level: level
        )
    }

    private static func cMulti(
        _ id: String,
        _ level: GameLevel,
        _ topic: CellGeneticsTopic,
        _ subtextKey: String,
        expression: [String: String],
        prompt: [String: String],
        summary: [String: String],
        correct: [[String: String]],
        distractors: [[String: String]],
        explanation: [String: String]
    ) -> CellGeneticsItem {
        CellGeneticsItem(
            key: "cell_\(id)",
            expression: expression,
            prompts: prompt,
            subtextKey: subtextKey,
            summaryAnswer: summary,
            explanation: explanation,
            topic: topic,
            mode: .multiSelect(correctOptions: correct, distractorOptions: distractors),
            level: level
        )
    }

    static let cellGeneticsStorage: [CellGeneticsItem] = [
        // MARK: - Beginner (16)
        cSingle("b01", .beginner, .organelles, "prompt_cell_single",
            expression: cLoc("Nucleus", "Jądro komórkowe", "Zellkern", "Núcleo", "Noyau", "גרעין התא"),
            prompt: cLoc("Which organelle stores DNA and controls the cell?", "Które organellum przechowuje DNA i steruje komórką?", "Welches Organell speichert DNA und steuert die Zelle?", "¿Qué orgánulo guarda el ADN y controla la célula?", "Quel organite stocke l'ADN et contrôle la cellule ?", "איזה אברון מאחסן DNA ושולט בתא?"),
            correct: cLoc("Nucleus", "Jądro komórkowe", "Zellkern", "Núcleo", "Noyau", "גרעין התא"),
            distractors: [
                cLoc("Vacuole", "Wakuola", "Vakuole", "Vacuola", "Vacuole", "חלולית"),
                cLoc("Ribosome", "Rybosom", "Ribosom", "Ribosoma", "Ribosome", "ריבוזום"),
                cLoc("Cell Wall", "Ściana komórkowa", "Zellwand", "Pared celular", "Paroi cellulaire", "דופן התא")
            ],
            explanation: cLoc("The nucleus houses chromosomes and coordinates gene expression.", "Jądro zawiera chromosomy i reguluje pracę genów.", "Der Zellkern enthält Chromosomen und steuert Gene.", "El núcleo alberga cromosomas y regula los genes.", "Le noyau abrite les chromosomes et régule les gènes.", "הגרעין מכיל את הכרומוזומים ומבקר את ביטוי הגנים.")),

        cSingle("b02", .beginner, .organelles, "prompt_cell_single",
            expression: cLoc("Mitochondrion", "Mitochondrium", "Mitochondrium", "Mitocondria", "Mitochondrie", "מיטוכונדריון"),
            prompt: cLoc("Which organelle produces most cellular energy (ATP)?", "Które organellum produkuje większość energii (ATP)?", "Welches Organell erzeugt die meiste Zellenergie (ATP)?", "¿Qué orgánulo produce la mayor parte de la energía (ATP)?", "Quel organite produit la majorité de l'énergie (ATP) ?", "איזה אברון מייצר את רוב האנרגיה בתא (ATP)?"),
            correct: cLoc("Mitochondrion", "Mitochondrium", "Mitochondrium", "Mitocondria", "Mitochondrie", "מיטוכונדריון"),
            distractors: [
                cLoc("Chloroplast", "Chloroplast", "Chloroplast", "Cloroplasto", "Chloroplaste", "כלורופלסט"),
                cLoc("Golgi Apparatus", "Aparat Golgiego", "Golgi-Apparat", "Aparato de Golgi", "Appareil de Golgi", "מערכת גולג'י"),
                cLoc("Cytoplasm", "Cytoplazma", "Zytoplasma", "Citoplasma", "Cytoplasme", "ציטופלזמה")
            ],
            explanation: cLoc("Mitochondria run cellular respiration to generate ATP.", "Mitochondria prowadzą oddychanie komórkowe, tworząc ATP.", "Mitochondrien erzeugen durch Zellatmung ATP.", "Las mitocondrias generan ATP mediante respiración celular.", "Les mitochondries génèrent de l'ATP par respiration cellulaire.", "המיטוכונדריה מפיקה ATP בתהליך הנשימה התאית.")),

        cSingle("b03", .beginner, .organelles, "prompt_cell_single",
            expression: cLoc("Cell Membrane", "Błona komórkowa", "Zellmembran", "Membrana celular", "Membrane cellulaire", "קרום התא"),
            prompt: cLoc("What controls which substances enter and leave the cell?", "Co kontroluje, jakie substancje wchodzą i wychodzą z komórki?", "Was steuert, welche Stoffe in die Zelle ein- und austreten?", "¿Qué controla qué sustancias entran y salen de la célula?", "Qu'est-ce qui contrôle l'entrée et la sortie des substances ?", "מה שולט באילו חומרים נכנסים ויוצאים מהתא?"),
            correct: cLoc("Cell Membrane", "Błona komórkowa", "Zellmembran", "Membrana celular", "Membrane cellulaire", "קרום התא"),
            distractors: [
                cLoc("Nucleus", "Jądro komórkowe", "Zellkern", "Núcleo", "Noyau", "גרעין התא"),
                cLoc("Ribosome", "Rybosom", "Ribosom", "Ribosoma", "Ribosome", "ריבוזום"),
                cLoc("Chromosome", "Chromosom", "Chromosom", "Cromosoma", "Chromosome", "כרומוזום")
            ],
            explanation: cLoc("The phospholipid bilayer is selectively permeable.", "Dwuwarstwa fosfolipidowa jest selektywnie przepuszczalna.", "Die Lipiddoppelschicht ist selektiv durchlässig.", "La bicapa lipídica es selectivamente permeable.", "La bicouche lipidique est sélectivement perméable.", "שכבת הפוספוליפידים הכפולה היא חדירה באופן בררני.")),

        cSingle("b04", .beginner, .organelles, "prompt_cell_single",
            expression: cLoc("Cytoplasm", "Cytoplazma", "Zytoplasma", "Citoplasma", "Cytoplasme", "ציטופלזמה"),
            prompt: cLoc("What is the gel-like fluid that fills the inside of a cell?", "Jak nazywa się żelopodobny płyn wypełniający wnętrze komórki?", "Wie heißt die gelartige Flüssigkeit im Inneren der Zelle?", "¿Cómo se llama el fluido gelatinoso dentro de la célula?", "Quel liquide gélatineux remplit l'intérieur de la cellule ?", "מהו הנוזל הג'לטיני שממלא את פנים התא?"),
            correct: cLoc("Cytoplasm", "Cytoplazma", "Zytoplasma", "Citoplasma", "Cytoplasme", "ציטופלזמה"),
            distractors: [
                cLoc("Cell Wall", "Ściana komórkowa", "Zellwand", "Pared celular", "Paroi cellulaire", "דופן התא"),
                cLoc("Chromatin", "Chromatyna", "Chromatin", "Cromatina", "Chromatine", "כרומטין"),
                cLoc("Enzyme", "Enzym", "Enzym", "Enzima", "Enzyme", "אנזים")
            ],
            explanation: cLoc("Cytoplasm suspends organelles and hosts many metabolic reactions.", "W cytoplazmie zawieszone są organella i zachodzą liczne reakcje.", "Im Zytoplasma liegen Organellen und viele Reaktionen laufen ab.", "El citoplasma sostiene orgánulos y acoge reacciones químicas.", "Le cytoplasme suspend les organites et abrite des réactions.", "הציטופלזמה מחזיקה את האברונים ומתרחשות בה תגובות רבות.")),

        cSingle("b05", .beginner, .organelles, "prompt_cell_single",
            expression: cLoc("Cell Wall", "Ściana komórkowa", "Zellwand", "Pared celular", "Paroi cellulaire", "דופן התא"),
            prompt: cLoc("Which rigid outer layer protects plant cells?", "Która sztywna zewnętrzna warstwa chroni komórki roślinne?", "Welche feste äußere Schicht schützt Pflanzenzellen?", "¿Qué capa externa rígida protege las células vegetales?", "Quelle couche externe rigide protège les cellules végétales ?", "איזו שכבה חיצונית קשיחה מגינה על תאי צמח?"),
            correct: cLoc("Cell Wall", "Ściana komórkowa", "Zellwand", "Pared celular", "Paroi cellulaire", "דופן התא"),
            distractors: [
                cLoc("Cell Membrane", "Błona komórkowa", "Zellmembran", "Membrana celular", "Membrane cellulaire", "קרום התא"),
                cLoc("Cytoplasm", "Cytoplazma", "Zytoplasma", "Citoplasma", "Cytoplasme", "ציטופלזמה"),
                cLoc("Mitochondrion", "Mitochondrium", "Mitochondrium", "Mitocondria", "Mitochondrie", "מיטוכונדריון")
            ],
            explanation: cLoc("Plant cell walls are built mainly of cellulose.", "Ściana komórkowa roślin zbudowana jest głównie z celulozy.", "Pflanzliche Zellwände bestehen vor allem aus Zellulose.", "La pared vegetal está hecha principalmente de celulosa.", "La paroi végétale est surtout composée de cellulose.", "דופן תא הצמח בנויה בעיקר מתאית (צלולוז).")),

        cSingle("b06", .beginner, .organelles, "prompt_cell_single",
            expression: cLoc("Chloroplast", "Chloroplast", "Chloroplast", "Cloroplasto", "Chloroplaste", "כלורופלסט"),
            prompt: cLoc("Which organelle carries out photosynthesis using sunlight?", "Które organellum przeprowadza fotosyntezę?", "Welches Organell führt die Photosynthese durch?", "¿Qué orgánulo realiza la fotosíntesis con luz solar?", "Quel organite réalise la photosynthèse grâce au soleil ?", "איזה אברון מבצע פוטוסינתזה בעזרת אור השמש?"),
            correct: cLoc("Chloroplast", "Chloroplast", "Chloroplast", "Cloroplasto", "Chloroplaste", "כלורופלסט"),
            distractors: [
                cLoc("Mitochondrion", "Mitochondrium", "Mitochondrium", "Mitocondria", "Mitochondrie", "מיטוכונדריון"),
                cLoc("Lysosome", "Lizosom", "Lysosom", "Lisosoma", "Lysosome", "ליזוזום"),
                cLoc("Ribosome", "Rybosom", "Ribosom", "Ribosoma", "Ribosome", "ריבוזום")
            ],
            explanation: cLoc("Chloroplasts contain green chlorophyll to make sugars from light.", "Chloroplasty zawierają chlorofil i wytwarzają cukry ze światła.", "Chloroplasten nutzen Chlorophyll zur Zuckerbildung.", "Los cloroplastos contienen clorofila para producir azúcares.", "Les chloroplastes contiennent de la chlorophylle.", "הכלורופלסטים מכילים כלורופיל ויוצרים סוכר מאור.")),

        cSingle("b07", .beginner, .organelles, "prompt_cell_single",
            expression: cLoc("Vacuole", "Wakuola", "Vakuole", "Vacuola", "Vacuole", "חלולית"),
            prompt: cLoc("Which large fluid-filled sac stores water in plant cells?", "Który duży pęcherzyk magazynuje wodę w komórkach roślin?", "Welcher große Sack speichert Wasser in Pflanzenzellen?", "¿Qué gran saco almacena agua en células vegetales?", "Quel grand sac stocke l'eau dans les cellules végétales ?", "איזה שק גדול מאחסן מים בתאי צמח?"),
            correct: cLoc("Vacuole", "Wakuola", "Vakuole", "Vacuola", "Vacuole", "חלולית"),
            distractors: [
                cLoc("Nucleus", "Jądro komórkowe", "Zellkern", "Núcleo", "Noyau", "גרעין התא"),
                cLoc("Ribosome", "Rybosom", "Ribosom", "Ribosoma", "Ribosome", "ריבוזום"),
                cLoc("Chloroplast", "Chloroplast", "Chloroplast", "Cloroplasto", "Chloroplaste", "כלורופלסט")
            ],
            explanation: cLoc("A plant's central vacuole maintains turgor pressure.", "Wakuola centralna utrzymuje turgor i sztywność rośliny.", "Die Zentralvakuole hält den Turgordruck aufrecht.", "La vacuola central mantiene la turgencia celular.", "La vacuole centrale maintient la pression de turgescence.", "החלולית המרכזית שומרת על לחץ הטורגור בצמח.")),

        cSingle("b08", .beginner, .organelles, "prompt_cell_single",
            expression: cLoc("Ribosome", "Rybosom", "Ribosom", "Ribosoma", "Ribosome", "ריבוזום"),
            prompt: cLoc("Which tiny structure builds proteins from amino acids?", "Która mała struktura buduje białka z aminokwasów?", "Welche kleine Struktur baut Proteine aus Aminosäuren?", "¿Qué pequeña estructura fabrica proteínas?", "Quelle petite structure fabrique les protéines ?", "איזה מבנה קטן בונה חלבונים מחומצות אמינו?"),
            correct: cLoc("Ribosome", "Rybosom", "Ribosom", "Ribosoma", "Ribosome", "ריבוזום"),
            distractors: [
                cLoc("Vacuole", "Wakuola", "Vakuole", "Vacuola", "Vacuole", "חלולית"),
                cLoc("Cell Wall", "Ściana komórkowa", "Zellwand", "Pared celular", "Paroi cellulaire", "דופן התא"),
                cLoc("Mitochondrion", "Mitochondrium", "Mitochondrium", "Mitocondria", "Mitochondrie", "מיטוכונדריון")
            ],
            explanation: cLoc("Ribosomes read mRNA instructions to assemble polypeptide chains.", "Rybosomy odczytują mRNA, łącząc aminokwasy w białka.", "Ribosomen lesen mRNA ab, um Proteine zu bilden.", "Los ribosomas leen el ARNm para ensamblar proteínas.", "Les ribosomes lisent l'ARNm pour assembler les protéines.", "הריבוזומים קוראים mRNA ומרכיבים חלבונים.")),

        cSingle("b09", .beginner, .dnaRna, "prompt_cell_single",
            expression: cAll(ltr("DNA")),
            prompt: cLoc("Which double-helix molecule carries genetic instructions?", "Która cząsteczka o budowie podwójnej helisy niesie informację genetyczną?", "Welches Doppelhelix-Molekül trägt die Erbinformation?", "¿Qué molécula de doble hélice porta la información genética?", "Quelle molécule en double hélice porte l'information génétique ?", "איזו מולקולת סליל כפול נושאת את המידע התורשתי?"),
            correct: cAll(ltr("DNA")),
            distractors: [
                cAll(ltr("ATP")),
                cLoc("Glucose", "Glukoza", "Glukose", "Glucosa", "Glucose", "גלוקוז"),
                cLoc("Lipid", "Lipid", "Lipid", "Lípido", "Lipide", "ליפיד")
            ],
            explanation: cLoc("DNA stores hereditary code in its sequence of bases.", "DNA koduje cechy dziedziczne w kolejności zasad.", "DNA speichert den Erbcode in der Basenfolge.", "El ADN guarda el código hereditario en sus bases.", "L'ADN stocke le code héréditaire dans ses bases.", "ה-DNA שומר את הקוד התורשתי ברצף הבסיסים שלו.")),

        cSingle("b10", .beginner, .dnaRna, "prompt_cell_single",
            expression: cLoc("Chromosome", "Chromosom", "Chromosom", "Cromosoma", "Chromosome", "כרומוזום"),
            prompt: cLoc("What tightly coiled structure packages DNA inside the nucleus?", "Jaka ciasno zwinięta struktura pakuje DNA w jądrze?", "Welche Struktur verpackt DNA im Zellkern?", "¿Qué estructura empaqueta el ADN en el núcleo?", "Quelle structure compacte l'ADN dans le noyau ?", "איזה מבנה ארוז מכיל את ה-DNA בגרעין?"),
            correct: cLoc("Chromosome", "Chromosom", "Chromosom", "Cromosoma", "Chromosome", "כרומוזום"),
            distractors: [
                cLoc("Flagellum", "Wić", "Geißel", "Flagelo", "Flagelle", "שוטון"),
                cLoc("Vacuole", "Wakuola", "Vakuole", "Vacuola", "Vacuole", "חלולית"),
                cLoc("Membrane", "Błona", "Membran", "Membrana", "Membrane", "קרום")
            ],
            explanation: cLoc("Chromosomes allow long DNA strands to divide safely.", "Chromosomy umożliwiają bezpieczny podział długich nici DNA.", "Chromosomen schützen lange DNA-Stränge bei der Teilung.", "Los cromosomas permiten repartir el ADN al dividirse.", "Les chromosomes permettent de répartir l'ADN lors de la division.", "הכרומוזומים מאפשרים חלוקה מסודרת של ה-DNA.")),

        cMulti("b11", .beginner, .organelles, "prompt_cell_multi",
            expression: cLoc("Plant-Only Features", "Cechy roślinne", "Pflanzenzellmerkmale", "Exclusivo vegetal", "Propre au végétal", "ייחודי לתא צמח"),
            prompt: cLoc("Select structures found in plant cells but NOT animal cells:", "Wybierz struktury obecne w komórkach roślinnych, a NIE zwierzęcych:", "Wähle Strukturen nur in Pflanzenzellen (nicht Tierzellen):", "Selecciona lo que está en células vegetales y NO en animales:", "Sélectionnez les éléments présents chez les plantes, pas les animaux :", "בחרו מבנים שנמצאים בתאי צמח אך לא בתאי בעלי חיים:"),
            summary: cLoc("Cell wall, Chloroplast, Central vacuole", "Ściana komórkowa, Chloroplast, Wakuola", "Zellwand, Chloroplast, Vakuole", "Pared, Cloroplasto, Vacuola", "Paroi, Chloroplaste, Vacuole", "דופן התא, כלורופלסט, חלולית"),
            correct: [
                cLoc("Cell Wall", "Ściana komórkowa", "Zellwand", "Pared celular", "Paroi cellulaire", "דופן התא"),
                cLoc("Chloroplast", "Chloroplast", "Chloroplast", "Cloroplasto", "Chloroplaste", "כלורופלסט"),
                cLoc("Large Central Vacuole", "Duża wakuola centralna", "Große Zentralvakuole", "Gran vacuola central", "Grande vacuole centrale", "חלולית מרכזית גדולה")
            ],
            distractors: [
                cLoc("Mitochondrion", "Mitochondrium", "Mitochondrium", "Mitocondria", "Mitochondrie", "מיטוכונדריון"),
                cLoc("Ribosome", "Rybosom", "Ribosom", "Ribosoma", "Ribosome", "ריבוזום")
            ],
            explanation: cLoc("Both plants and animals have mitochondria and ribosomes.", "Zarówno rośliny, jak i zwierzęta mają mitochondria i rybosomy.", "Beide besitzen Mitochondrien und Ribosomen.", "Ambos tipos poseen mitocondrias y ribosomas.", "Les deux possèdent mitochondries et ribosomes.", "גם לצמחים וגם לבעלי חיים יש מיטוכונדריה וריבוזומים.")),

        cMulti("b12", .beginner, .organelles, "prompt_cell_multi",
            expression: cLoc("Shared Organelles", "Wspólne organella", "Gemeinsame Organellen", "Orgánulos comunes", "Organites communs", "אברונים משותפים"),
            prompt: cLoc("Select structures found in BOTH plant and animal cells:", "Wybierz struktury obecne w komórkach roślinnych I zwierzęcych:", "Wähle Strukturen in Pflanzen- UND Tierzellen:", "Selecciona lo presente en células vegetales Y animales:", "Sélectionnez les éléments des cellules végétales ET animales :", "בחרו מבנים המצויים גם בתאי צמח וגם בתאי בעלי חיים:"),
            summary: cLoc("Nucleus, Membrane, Mitochondria", "Jądro, Błona, Mitochondria", "Zellkern, Membran, Mitochondrien", "Núcleo, Membrana, Mitocondrias", "Noyau, Membrane, Mitochondries", "גרעין, קרום, מיטוכונדריה"),
            correct: [
                cLoc("Nucleus", "Jądro komórkowe", "Zellkern", "Núcleo", "Noyau", "גרעין התא"),
                cLoc("Cell Membrane", "Błona komórkowa", "Zellmembran", "Membrana celular", "Membrane cellulaire", "קרום התא"),
                cLoc("Mitochondrion", "Mitochondrium", "Mitochondrium", "Mitocondria", "Mitochondrie", "מיטוכונדריון")
            ],
            distractors: [
                cLoc("Cell Wall", "Ściana komórkowa", "Zellwand", "Pared celular", "Paroi cellulaire", "דופן התא"),
                cLoc("Chloroplast", "Chloroplast", "Chloroplast", "Cloroplasto", "Chloroplaste", "כלורופלסט")
            ],
            explanation: cLoc("Animal cells lack a rigid cell wall and chloroplasts.", "Komórki zwierzęce nie mają ściany komórkowej ani chloroplastów.", "Tierzellen haben weder Zellwand noch Chloroplasten.", "Las células animales carecen de pared y cloroplastos.", "Les cellules animales n'ont ni paroi ni chloroplastes.", "לתאי בעלי חיים אין דופן תא או כלורופלסטים.")),

        cSingle("b13", .beginner, .cellProcesses, "prompt_cell_single",
            expression: cLoc("Unicellular", "Jednokomórkowy", "Einzeller", "Unicelular", "Unicellulaire", "חד-תאי"),
            prompt: cLoc("Which of these is a unicellular organism?", "Który z poniższych jest organizmem jednokomórkowym?", "Welches ist ein einzelliger Organismus?", "¿Cuál de estos es un organismo unicelular?", "Lequel est un organisme unicellulaire ?", "מי מבין אלה הוא אורגניזם חד-תאי?"),
            correct: cLoc("Amoeba", "Ameba", "Amöbe", "Ameba", "Amibe", "אמבה"),
            distractors: [
                cLoc("Oak Tree", "Dąb", "Eiche", "Roble", "Chêne", "אלון"),
                cLoc("Earthworm", "Dżdżownica", "Regenwurm", "Lombriz", "Ver de terre", "שלשול"),
                cLoc("Jellyfish", "Meduza", "Qualle", "Medusa", "Méduse", "מדוזה")
            ],
            explanation: cLoc("An amoeba performs all life functions within one single cell.", "Ameba wykonuje wszystkie funkcje życiowe w jednej komórce.", "Eine Amöbe führt alle Lebensfunktionen in einer Zelle aus.", "La ameba realiza todas sus funciones en una sola célula.", "L'amibe accomplit toutes ses fonctions dans une cellule.", "האמבה מבצעת את כל תפקודי החיים בתא יחיד.")),

        cSingle("b14", .beginner, .organelles, "prompt_cell_single",
            expression: cLoc("Eukaryote", "Eukariont", "Eukaryot", "Eucariota", "Eucaryote", "אוקריוט"),
            prompt: cLoc("Cells WITH a true membrane-bound nucleus are called:", "Komórki Z prawdziwym jądrem komórkowym nazywamy:", "Zellen MIT echtem Zellkern heißen:", "Las células CON núcleo verdadero se llaman:", "Les cellules AVEC un vrai noyau sont appelées :", "תאים בעלי גרעין אמיתי עטוף קרום נקראים:"),
            correct: cLoc("Eukaryotes", "Eukarionty", "Eukaryoten", "Eucariotas", "Eucaryotes", "אוקריוטים"),
            distractors: [
                cLoc("Prokaryotes", "Prokarionty", "Prokaryoten", "Procariotas", "Procaryotes", "פרוקריוטים"),
                cLoc("Viruses", "Wirusy", "Viren", "Virus", "Virus", "נגיפים"),
                cLoc("Prions", "Priony", "Prionen", "Priones", "Prions", "פריונים")
            ],
            explanation: cLoc("Plants, animals, fungi, and protists are all eukaryotic.", "Rośliny, zwierzęta, grzyby i protisty to eukarionty.", "Pflanzen, Tiere, Pilze und Protisten sind Eukaryoten.", "Plantas, animales, hongos y protistas son eucariotas.", "Plantes, animaux, champignons et protistes sont eucaryotes.", "צמחים, בעלי חיים, פטריות ופרוטיסטים הם אוקריוטים.")),

        cSingle("b15", .beginner, .cellProcesses, "prompt_cell_single",
            expression: cLoc("Cell Discovery", "Odkrycie komórki", "Zellentdeckung", "Descubrimiento celular", "Découverte de la cellule", "גילוי התא"),
            prompt: cLoc("Who first coined the term \"cell\" in 1665 after viewing cork?", "Kto w 1665 r. użył terminu „komórka”, oglądając korek?", "Wer prägte 1665 den Begriff „Zelle“ bei Kork?", "¿Quién acuñó el término \"célula\" en 1665 viendo corcho?", "Qui a inventé le terme « cellule » en 1665 avec du liège ?", "מי טבע את המונח \"תא\" ב-1665 כשצפה בשעם?"),
            correct: cAll("Robert Hooke"),
            distractors: [
                cAll("Charles Darwin"),
                cAll("Gregor Mendel"),
                cAll("Louis Pasteur")
            ],
            explanation: cLoc("Cork pores reminded Hooke of small monastic rooms (cellulae).", "Pory w korku przypominały Hooke'owi małe cele klasztorne.", "Die Korkkammern erinnerten Hooke an Mönchszellen.", "Los poros del corcho le recordaron celdas de monasterio.", "Les cavités du liège lui rappelèrent des cellules de moines.", "החללים בשעם הזכירו להוק תאים קטנים במנזר.")),

        cSingle("b16", .beginner, .cellProcesses, "prompt_cell_single",
            expression: cLoc("Unit of Life", "Jednostka życia", "Grundbaustein", "Unidad de vida", "Unité de vie", "יחידת החיים"),
            prompt: cLoc("What is the smallest basic structural unit of all living things?", "Co jest najmniejszą podstawową jednostką wszystkich istot żywych?", "Was ist die kleinste Grundbaustein aller Lebewesen?", "¿Cuál es la unidad básica más pequeña de los seres vivos?", "Quelle est la plus petite unité de base du vivant ?", "מהי היחידה הבסיסית הקטנה ביותר של כל היצורים החיים?"),
            correct: cLoc("Cell", "Komórka", "Zelle", "Célula", "Cellule", "תא"),
            distractors: [
                cLoc("Tissue", "Tkanka", "Gewebe", "Tejido", "Tissu", "רקמה"),
                cLoc("Organ", "Narząd", "Organ", "Órgano", "Organe", "איבר"),
                cLoc("Organism", "Organizm", "Organismus", "Organismo", "Organisme", "אורגניזם")
            ],
            explanation: cLoc("Cell theory states every living organism is made of cells.", "Teoria komórkowa mówi, że każdy organizm składa się z komórek.", "Laut Zelltheorie besteht jedes Lebewesen aus Zellen.", "La teoría celular afirma que todo ser vivo está hecho de células.", "La théorie cellulaire dit que tout être vivant est fait de cellules.", "תורת התא קובעת שכל יצור חי בנוי מתאים.")),

        // MARK: - Easy (16)
        cSingle("e01", .easy, .dnaRna, "prompt_cell_dna_pair",
            expression: cAll(ltr("A — ?")),
            prompt: cLoc("In DNA, which base pairs with Adenine (A)?", "W DNA która zasada łączy się z adeniną (A)?", "Welche Base paart sich in der DNA mit Adenin (A)?", "En el ADN, ¿qué base se empareja con Adenina (A)?", "Dans l'ADN, quelle base s'apparie avec l'Adénine (A) ?", "ב-DNA, איזה בסיס מתחבר לאדנין (A)?"),
            correct: cLoc("Thymine (T)", "Tymina (T)", "Thymin (T)", "Timina (T)", "Thymine (T)", "תימין (T)"),
            distractors: [
                cLoc("Cytosine (C)", "Cytozyna (C)", "Cytosin (C)", "Citosina (C)", "Cytosine (C)", "ציטוזין (C)"),
                cLoc("Guanine (G)", "Guanina (G)", "Guanin (G)", "Guanina (G)", "Guanine (G)", "גואנין (G)"),
                cLoc("Uracil (U)", "Uracyl (U)", "Uracil (U)", "Uracilo (U)", "Uracile (U)", "אורציל (U)")
            ],
            explanation: cLoc("Adenine forms 2 hydrogen bonds with Thymine in DNA.", "Adenina tworzy 2 wiązania wodorowe z tyminą w DNA.", "Adenin bildet 2 Wasserstoffbrücken mit Thymin.", "Adenina forma 2 puentes de hidrógeno con Timina.", "L'adénine forme 2 liaisons hydrogène avec la thymine.", "אדנין יוצר שני קשרי מימן עם תימין ב-DNA.")),

        cSingle("e02", .easy, .dnaRna, "prompt_cell_dna_pair",
            expression: cAll(ltr("C — ?")),
            prompt: cLoc("In DNA, which base pairs with Cytosine (C)?", "W DNA która zasada łączy się z cytozyną (C)?", "Welche Base paart sich in der DNA mit Cytosin (C)?", "En el ADN, ¿qué base se empareja con Citosina (C)?", "Dans l'ADN, quelle base s'apparie avec la Cytosine (C) ?", "ב-DNA, איזה בסיס מתחבר לציטוזין (C)?"),
            correct: cLoc("Guanine (G)", "Guanina (G)", "Guanin (G)", "Guanina (G)", "Guanine (G)", "גואנין (G)"),
            distractors: [
                cLoc("Adenine (A)", "Adenina (A)", "Adenin (A)", "Adenina (A)", "Adénine (A)", "אדנין (A)"),
                cLoc("Thymine (T)", "Tymina (T)", "Thymin (T)", "Timina (T)", "Thymine (T)", "תימין (T)"),
                cLoc("Uracil (U)", "Uracyl (U)", "Uracil (U)", "Uracilo (U)", "Uracile (U)", "אורציל (U)")
            ],
            explanation: cLoc("Cytosine forms 3 hydrogen bonds with Guanine.", "Cytozyna tworzy 3 wiązania wodorowe z guaniną.", "Cytosin bildet 3 Wasserstoffbrücken mit Guanin.", "Citosina forma 3 puentes de hidrógeno con Guanina.", "La cytosine forme 3 liaisons hydrogène avec la guanine.", "ציטוזין יוצר שלושה קשרי מימן עם גואנין.")),

        cSingle("e03", .easy, .dnaRna, "prompt_cell_dna_pair",
            expression: cAll(ltr("ATCG")),
            prompt: cLoc("Find the complementary DNA strand:", "Podaj komplementarną nić DNA:", "Gib den komplementären DNA-Strang an:", "Halla la hebra complementaria de ADN:", "Trouvez le brin d'ADN complémentaire :", "מצאו את גדיל ה-DNA המשלים:"),
            correct: cAll(ltr("TAGC")),
            distractors: [
                cAll(ltr("UAGC")),
                cAll(ltr("ATCG")),
                cAll(ltr("TCGA"))
            ],
            explanation: cLoc("Pairing rule: A↔T and C↔G.", "Zasada parowania: A↔T oraz C↔G.", "Paarungsregel: A↔T und C↔G.", "Regla: A↔T y C↔G.", "Règle : A↔T et C↔G.", "כלל הזיווג: A↔T ו-C↔G.")),

        cSingle("e04", .easy, .dnaRna, "prompt_cell_dna_pair",
            expression: cAll(ltr("GCTA")),
            prompt: cLoc("Find the complementary DNA strand:", "Podaj komplementarną nić DNA:", "Gib den komplementären DNA-Strang an:", "Halla la hebra complementaria de ADN:", "Trouvez le brin d'ADN complémentaire :", "מצאו את גדיל ה-DNA המשלים:"),
            correct: cAll(ltr("CGAT")),
            distractors: [
                cAll(ltr("CGAU")),
                cAll(ltr("GCTA")),
                cAll(ltr("GTCA"))
            ],
            explanation: cLoc("G→C, C→G, T→A, A→T gives CGAT.", "G→C, C→G, T→A, A→T daje CGAT.", "G→C, C→G, T→A, A→T ergibt CGAT.", "G→C, C→G, T→A, A→T da CGAT.", "G→C, C→G, T→A, A→T donne CGAT.", "G→C, C→G, T→A, A→T נותן CGAT.")),

        cSingle("e05", .easy, .dnaRna, "prompt_cell_dna_pair",
            expression: cAll(ltr("TTAG")),
            prompt: cLoc("Find the complementary DNA strand:", "Podaj komplementarną nić DNA:", "Gib den komplementären DNA-Strang an:", "Halla la hebra complementaria de ADN:", "Trouvez le brin d'ADN complémentaire :", "מצאו את גדיל ה-DNA המשלים:"),
            correct: cAll(ltr("AATC")),
            distractors: [
                cAll(ltr("AAUC")),
                cAll(ltr("AATG")),
                cAll(ltr("TTAC"))
            ],
            explanation: cLoc("T→A, T→A, A→T, G→C gives AATC.", "T→A, T→A, A→T, G→C daje AATC.", "T→A, T→A, A→T, G→C ergibt AATC.", "T→A, T→A, A→T, G→C da AATC.", "T→A, T→A, A→T, G→C donne AATC.", "T→A, T→A, A→T, G→C נותן AATC.")),

        cMulti("e06", .easy, .dnaRna, "prompt_cell_multi",
            expression: cLoc("DNA Bases", "Zasady DNA", "DNA-Basen", "Bases del ADN", "Bases de l'ADN", "בסיסי DNA"),
            prompt: cLoc("Select the nitrogenous bases found in DNA:", "Wybierz zasady azotowe występujące w DNA:", "Wähle die Basen in der DNA:", "Selecciona las bases nitrogenadas del ADN:", "Sélectionnez les bases azotées de l'ADN :", "בחרו את הבסיסים החנקניים הנמצאים ב-DNA:"),
            summary: cAll(ltr("A, T, C, G")),
            correct: [
                cLoc("Adenine (A)", "Adenina (A)", "Adenin (A)", "Adenina (A)", "Adénine (A)", "אדנין (A)"),
                cLoc("Thymine (T)", "Tymina (T)", "Thymin (T)", "Timina (T)", "Thymine (T)", "תימין (T)"),
                cLoc("Cytosine (C)", "Cytozyna (C)", "Cytosin (C)", "Citosina (C)", "Cytosine (C)", "ציטוזין (C)"),
                cLoc("Guanine (G)", "Guanina (G)", "Guanin (G)", "Guanina (G)", "Guanine (G)", "גואנין (G)")
            ],
            distractors: [
                cLoc("Uracil (U)", "Uracyl (U)", "Uracil (U)", "Uracilo (U)", "Uracile (U)", "אורציל (U)"),
                cLoc("Ribose", "Ryboza", "Ribose", "Ribosa", "Ribose", "ריבוז")
            ],
            explanation: cLoc("DNA uses A, T, C, G; Uracil replaces Thymine in RNA.", "DNA ma A, T, C, G; w RNA zamiast tyminy jest uracyl.", "DNA nutzt A, T, C, G; RNA nutzt Uracil statt Thymin.", "ADN usa A, T, C, G; ARN reemplaza Timina por Uracilo.", "L'ADN utilise A, T, C, G ; l'ARN remplace T par U.", "DNA מכיל A, T, C, G; ב-RNA יש אורציל במקום תימין.")),

        cSingle("e07", .easy, .bloodGenetics, "prompt_cell_single",
            expression: cLoc("Human Chromosomes", "Chromosomy człowieka", "Menschliche Chromosomen", "Cromosomas humanos", "Chromosomes humains", "כרומוזומים באדם"),
            prompt: cLoc("How many chromosomes are in a typical human body cell?", "Ile chromosomów ma typowa komórka ciała człowieka?", "Wie viele Chromosomen hat eine menschliche Körperzelle?", "¿Cuántos cromosomas tiene una célula corporal humana?", "Combien de chromosomes compte une cellule corporelle humaine ?", "כמה כרומוזומים יש בתא גוף אנושי טיפוסי?"),
            correct: cAll("46"),
            distractors: [cAll("23"), cAll("44"), cAll("48")],
            explanation: cLoc("Humans have 46 chromosomes arranged in 23 pairs.", "Człowiek ma 46 chromosomów ułożonych w 23 pary.", "Der Mensch hat 46 Chromosomen in 23 Paaren.", "El ser humano tiene 46 cromosomas en 23 pares.", "L'humain a 46 chromosomes répartis en 23 paires.", "לאדם יש 46 כרומוזומים המסודרים ב-23 זוגות.")),

        cSingle("e08", .easy, .bloodGenetics, "prompt_cell_single",
            expression: cLoc("Sex Chromosomes", "Chromosomy płci", "Geschlechtschromosomen", "Cromosomas sexuales", "Chromosomes sexuels", "כרומוזומי מין"),
            prompt: cLoc("Which sex chromosome pair is typical for biological females?", "Która para chromosomów płci jest typowa dla kobiet?", "Welches Paar ist typisch für biologisch weibliche Menschen?", "¿Qué par sexual es típico en mujeres biológicas?", "Quelle paire sexuelle est typique chez la femme ?", "איזה זוג כרומוזומי מין אופייני לנקבה?"),
            correct: cAll(ltr("XX")),
            distractors: [cAll(ltr("XY")), cAll(ltr("YY")), cAll(ltr("XO"))],
            explanation: cLoc("Females typically inherit one X from each parent (XX).", "Kobiety dziedziczą po jednym chromosomie X od każdego rodzica.", "Frauen erben typischerweise je ein X von jedem Elternteil.", "Las mujeres heredan un X de cada progenitor (XX).", "Les femmes héritent d'un X de chaque parent (XX).", "נקבות יורשות כרומוזום X אחד מכל הורה (XX).")),

        cSingle("e09", .easy, .bloodGenetics, "prompt_cell_single",
            expression: cLoc("Sex Chromosomes", "Chromosomy płci", "Geschlechtschromosomen", "Cromosomas sexuales", "Chromosomes sexuels", "כרומוזומי מין"),
            prompt: cLoc("Which sex chromosome pair is typical for biological males?", "Która para chromosomów płci jest typowa dla mężczyzn?", "Welches Paar ist typisch für biologisch männliche Menschen?", "¿Qué par sexual es típico en hombres biológicos?", "Quelle paire sexuelle est typique chez l'homme ?", "איזה זוג כרומוזומי מין אופייני לזכר?"),
            correct: cAll(ltr("XY")),
            distractors: [cAll(ltr("XX")), cAll(ltr("YY")), cAll(ltr("XZ"))],
            explanation: cLoc("Males typically inherit X from the mother and Y from the father.", "Mężczyźni dziedziczą X od matki i Y od ojca.", "Männer erben X von der Mutter und Y vom Vater.", "Los hombres heredan X de la madre e Y del padre.", "Les hommes héritent X de la mère et Y du père.", "זכרים יורשים X מהאם ו-Y מהאב.")),

        cSingle("e10", .easy, .organelles, "prompt_cell_single",
            expression: cLoc("Lysosome", "Lizosom", "Lysosom", "Lisosoma", "Lysosome", "ליזוזום"),
            prompt: cLoc("Which organelle uses enzymes to digest waste and old parts?", "Które organellum trawi odpady i zużyte części komórki?", "Welches Organell baut Abfall mit Enzymen ab?", "¿Qué orgánulo digiere desechos con enzimas?", "Quel organite digère les déchets avec des enzymes ?", "איזה אברון מפרק פסולת בעזרת אנזימים?"),
            correct: cLoc("Lysosome", "Lizosom", "Lysosom", "Lisosoma", "Lysosome", "ליזוזום"),
            distractors: [
                cLoc("Ribosome", "Rybosom", "Ribosom", "Ribosoma", "Ribosome", "ריבוזום"),
                cLoc("Golgi Apparatus", "Aparat Golgiego", "Golgi-Apparat", "Aparato de Golgi", "Appareil de Golgi", "מערכת גולג'י"),
                cLoc("Centriole", "Centriola", "Zentriol", "Centriolo", "Centriole", "צנטריול")
            ],
            explanation: cLoc("Lysosomes act as the cell's acidic recycling center.", "Lizosomy działają jak kwaśne centrum recyklingu komórki.", "Lysosomen sind das Recyclingzentrum der Zelle.", "Los lisosomas son el centro de reciclaje celular.", "Les lysosomes sont le centre de recyclage de la cellule.", "הליזוזומים הם מרכז המחזור החומצי של התא.")),

        cSingle("e11", .easy, .organelles, "prompt_cell_single",
            expression: cLoc("Golgi Apparatus", "Aparat Golgiego", "Golgi-Apparat", "Aparato de Golgi", "Appareil de Golgi", "מערכת גולג'י"),
            prompt: cLoc("Which organelle modifies, sorts, and packages proteins?", "Które organellum modyfikuje, sortuje i pakuje białka?", "Welches Organell modifiziert und verpackt Proteine?", "¿Qué orgánulo modifica, ordena y empaqueta proteínas?", "Quel organite modifie, trie et emballe les protéines ?", "איזה אברון מעבד, ממיין ואורז חלבונים?"),
            correct: cLoc("Golgi Apparatus", "Aparat Golgiego", "Golgi-Apparat", "Aparato de Golgi", "Appareil de Golgi", "מערכת גולג'י"),
            distractors: [
                cLoc("Lysosome", "Lizosom", "Lysosom", "Lisosoma", "Lysosome", "ליזוזום"),
                cLoc("Vacuole", "Wakuola", "Vakuole", "Vacuola", "Vacuole", "חלולית"),
                cLoc("Mitochondrion", "Mitochondrium", "Mitochondrium", "Mitocondria", "Mitochondrie", "מיטוכונדריון")
            ],
            explanation: cLoc("The Golgi apparatus acts like the cell's post office.", "Aparat Golgiego działa jak komórkowa poczta.", "Der Golgi-Apparat ist die Poststelle der Zelle.", "El aparato de Golgi es la oficina postal celular.", "L'appareil de Golgi est le bureau de poste cellulaire.", "מערכת גולג'י פועלת כמו סניף הדואר של התא.")),

        cSingle("e12", .easy, .organelles, "prompt_cell_single",
            expression: cLoc("Endoplasmic Reticulum", "Retikulum endoplazmatyczne", "Endoplasmatisches Retikulum", "Retículo endoplásmico", "Réticulum endoplasmique", "רשתית תוך-פלזמית"),
            prompt: cLoc("Which membrane network folds proteins and makes lipids?", "Która sieć błon fałduje białka i wytwarza lipidy?", "Welches Membranetz faltet Proteine und bildet Lipide?", "¿Qué red de membranas pliega proteínas y crea lípidos?", "Quel réseau replie les protéines et produit des lipides ?", "איזו רשת קרומים מקפלת חלבונים ומייצרת שומנים?"),
            correct: cLoc("Endoplasmic Reticulum", "Retikulum endoplazmatyczne", "Endoplasmatisches Retikulum", "Retículo endoplásmico", "Réticulum endoplasmique", "רשתית תוך-פלזמית"),
            distractors: [
                cLoc("Cell Wall", "Ściana komórkowa", "Zellwand", "Pared celular", "Paroi cellulaire", "דופן התא"),
                cLoc("Nucleolus", "Jąderko", "Nukleolus", "Nucléolo", "Nucléole", "גרעינון"),
                cLoc("Flagellum", "Wić", "Geißel", "Flagelo", "Flagelle", "שוטון")
            ],
            explanation: cLoc("Rough ER has ribosomes for proteins; smooth ER makes lipids.", "Szorstkie ER ma rybosomy; gładkie ER tworzy lipidy.", "Raues ER trägt Ribosomen; glattes ER bildet Lipide.", "RE rugoso tiene ribosomas; RE liso fabrica lípidos.", "RE rugueux porte des ribosomes ; RE lisse fait des lipides.", "הרשתית המחוספסת נושאת ריבוזומים; החלקה מייצרת שומנים.")),

        cSingle("e13", .easy, .organelles, "prompt_cell_single",
            expression: cLoc("Flagellum", "Wić", "Geißel", "Flagelo", "Flagelle", "שוטון"),
            prompt: cLoc("Which whip-like tail helps cells such as sperm swim?", "Który biczowaty ogonek pozwala komórkom płynąć?", "Welcher peitschenartige Fortsatz ermöglicht Bewegung?", "¿Qué cola en forma de látigo permite nadar a la célula?", "Quel appendice en fouet permet à la cellule de nager ?", "איזה זנב דמוי שוט מאפשר לתאים לשחות?"),
            correct: cLoc("Flagellum", "Wić", "Geißel", "Flagelo", "Flagelle", "שוטון"),
            distractors: [
                cLoc("Ribosome", "Rybosom", "Ribosom", "Ribosoma", "Ribosome", "ריבוזום"),
                cLoc("Vacuole", "Wakuola", "Vakuole", "Vacuola", "Vacuole", "חלולית"),
                cLoc("Lysosome", "Lizosom", "Lysosom", "Lisosoma", "Lysosome", "ליזוזום")
            ],
            explanation: cLoc("Many bacteria and sperm cells use flagella for propulsion.", "Wiele bakterii i plemników porusza się dzięki wiciom.", "Viele Bakterien und Spermien bewegen sich per Geißel.", "Muchas bacterias y espermatozoides nadan con flagelos.", "Beaucoup de bactéries et spermatozoïdes nagent via un flagelle.", "חיידקים רבים ותאי זרע נעים באמצעות שוטונים.")),

        cSingle("e14", .easy, .cellProcesses, "prompt_cell_single",
            expression: cLoc("Diffusion", "Dyfuzja", "Diffusion", "Difusión", "Diffusion", "דיפוזיה"),
            prompt: cLoc("Molecules spreading from high to low concentration without energy:", "Ruch cząsteczek od wyższego do niższego stężenia bez energii:", "Teilchenbewegung von hoher zu niedriger Konzentration:", "Movimiento de moléculas de mayor a menor concentración:", "Déplacement de molécules du plus au moins concentré :", "תנועת מולקולות מריכוז גבוה לנמוך ללא אנרגיה:"),
            correct: cLoc("Diffusion", "Dyfuzja", "Diffusion", "Difusión", "Diffusion", "דיפוזיה"),
            distractors: [
                cLoc("Active Transport", "Transport aktywny", "Aktiver Transport", "Transporte activo", "Transport actif", "הובלה פעילה"),
                cLoc("Mitosis", "Mitoza", "Mitose", "Mitosis", "Mitose", "מיטוזה"),
                cLoc("Endocytosis", "Endocytoza", "Endozytose", "Endocitosis", "Endocytose", "אנדוציטוזה")
            ],
            explanation: cLoc("Diffusion is passive and driven by random thermal motion.", "Dyfuzja jest bierna i napędzana ruchem cieplnym cząsteczek.", "Diffusion ist passiv und erfordert kein ATP.", "La difusión es pasiva y no consume ATP.", "La diffusion est passive et ne consomme pas d'ATP.", "דיפוזיה היא תהליך פסיבי שאינו דורש אנרגיה.")),

        cSingle("e15", .easy, .cellProcesses, "prompt_cell_single",
            expression: cLoc("Osmosis", "Osmoza", "Osmose", "Ósmosis", "Osmose", "אוסמוזה"),
            prompt: cLoc("Passive movement of water across a semipermeable membrane:", "Bierny przepływ wody przez błonę półprzepuszczalną:", "Passiver Wasserfluss durch eine semipermeable Membran:", "Paso pasivo de agua por una membrana semipermeable:", "Passage passif d'eau à travers une membrane semi-perméable :", "תנועה פסיבית של מים דרך קרום בררני:"),
            correct: cLoc("Osmosis", "Osmoza", "Osmose", "Ósmosis", "Osmose", "אוסמוזה"),
            distractors: [
                cLoc("Diffusion", "Dyfuzja", "Diffusion", "Difusión", "Diffusion", "דיפוזיה"),
                cLoc("Meiosis", "Mejoza", "Meiose", "Meiosis", "Méiose", "מיוזה"),
                cLoc("Exocytosis", "Egzocytoza", "Exozytose", "Exocitosis", "Exocytose", "אקסוציטוזה")
            ],
            explanation: cLoc("Osmosis moves water toward higher solute concentration.", "Woda płynie w stronę wyższego stężenia substancji rozpuszczonej.", "Wasser strömt zur höheren Teilchenkonzentration.", "El agua va hacia donde hay más soluto.", "L'eau se déplace vers le milieu le plus concentré.", "המים נעים אל עבר ריכוז המומסים הגבוה יותר.")),

        cSingle("e16", .easy, .bloodGenetics, "prompt_cell_single",
            expression: cLoc("Dominant Allele", "Allel dominujący", "Dominantes Allel", "Alelo dominante", "Allèle dominant", "אלל דומיננטי"),
            prompt: cLoc("An allele expressed even when only ONE copy is present:", "Allel ujawniający się nawet przy jednej kopii:", "Ein Allel, das schon bei einer Kopie sichtbar wird:", "Un alelo que se expresa con una sola copia:", "Un allèle qui s'exprime dès une seule copie :", "אלל שמתבטא גם כשיש ממנו רק עותק אחד:"),
            correct: cLoc("Dominant Allele", "Allel dominujący", "Dominantes Allel", "Alelo dominante", "Allèle dominant", "אלל דומיננטי"),
            distractors: [
                cLoc("Recessive Allele", "Allel recesywny", "Rezessives Allel", "Alelo recesivo", "Allèle récessif", "אלל רצסיבי"),
                cLoc("Mutation", "Mutacja", "Mutation", "Mutación", "Mutation", "מוטציה"),
                cLoc("Gamete", "Gameta", "Gamet", "Gameto", "Gamète", "גמטה")
            ],
            explanation: cLoc("A recessive allele only shows when two copies are inherited.", "Allel recesywny ujawnia się tylko w dwóch kopiach.", "Ein rezessives Allel wirkt erst bei zwei Kopien.", "El recesivo solo se expresa en homocigosis.", "Le récessif ne s'exprime qu'en deux exemplaires.", "אלל רצסיבי מתבטא רק כאשר יש שני עותקים שלו.")),

        // MARK: - Medium (16)
        cSingle("m01", .medium, .dnaRna, "prompt_cell_dna_pair",
            expression: cAll(ltr("DNA: ATG → mRNA?")),
            prompt: cLoc("Transcribe this DNA template into mRNA:", "Przepisz tę matrycę DNA na mRNA:", "Schreibe diese DNA-Vorlage in mRNA um:", "Transcribe este molde de ADN a ARNm:", "Transcrivez ce brin d'ADN en ARNm :", "שעתקו תבנית DNA זו ל-mRNA:"),
            correct: cAll(ltr("UAC")),
            distractors: [cAll(ltr("TAC")), cAll(ltr("AUG")), cAll(ltr("UAG"))],
            explanation: cLoc("In RNA, A pairs with U (no Thymine): A→U, T→A, G→C.", "W RNA A łączy się z U: A→U, T→A, G→C.", "In RNA paart sich A mit U: A→U, T→A, G→C.", "En ARN, A se une a U: A→U, T→A, G→C.", "Dans l'ARN, A s'apparie à U : A→U, T→A, G→C.", "ב-RNA, A מתחבר ל-U: A→U, T→A, G→C.")),

        cSingle("m02", .medium, .dnaRna, "prompt_cell_dna_pair",
            expression: cAll(ltr("DNA: CGA → mRNA?")),
            prompt: cLoc("Transcribe this DNA template into mRNA:", "Przepisz tę matrycę DNA na mRNA:", "Schreibe diese DNA-Vorlage in mRNA um:", "Transcribe este molde de ADN a ARNm:", "Transcrivez ce brin d'ADN en ARNm :", "שעתקו תבנית DNA זו ל-mRNA:"),
            correct: cAll(ltr("GCU")),
            distractors: [cAll(ltr("GCT")), cAll(ltr("CGA")), cAll(ltr("CGU"))],
            explanation: cLoc("C→G, G→C, A→U yields mRNA codon GCU.", "C→G, G→C, A→U daje kodon mRNA GCU.", "C→G, G→C, A→U ergibt das Codon GCU.", "C→G, G→C, A→U produce GCU.", "C→G, G→C, A→U donne GCU.", "C→G, G→C, A→U יוצר את הקודון GCU.")),

        cSingle("m03", .medium, .dnaRna, "prompt_cell_dna_pair",
            expression: cAll(ltr("DNA: TAC → mRNA?")),
            prompt: cLoc("Transcribe this DNA template into mRNA:", "Przepisz tę matrycę DNA na mRNA:", "Schreibe diese DNA-Vorlage in mRNA um:", "Transcribe este molde de ADN a ARNm:", "Transcrivez ce brin d'ADN en ARNm :", "שעתקו תבנית DNA זו ל-mRNA:"),
            correct: cAll(ltr("AUG")),
            distractors: [cAll(ltr("ATG")), cAll(ltr("UAC")), cAll(ltr("UAG"))],
            explanation: cLoc("DNA TAC transcribes into the start codon AUG.", "DNA TAC przepisuje się na kodon startowy AUG.", "DNA TAC wird zum Startcodon AUG.", "ADN TAC se transcribe al codón de inicio AUG.", "ADN TAC se transcrit en codon start AUG.", "הרצף TAC משועתק לקודון ההתחלה AUG.")),

        cMulti("m04", .medium, .dnaRna, "prompt_cell_multi",
            expression: cLoc("RNA Bases", "Zasady RNA", "RNA-Basen", "Bases del ARN", "Bases de l'ARN", "בסיסי RNA"),
            prompt: cLoc("Select the nitrogenous bases found in RNA:", "Wybierz zasady azotowe występujące w RNA:", "Wähle die Basen in der RNA:", "Selecciona las bases nitrogenadas del ARN:", "Sélectionnez les bases azotées de l'ARN :", "בחרו את הבסיסים החנקניים הנמצאים ב-RNA:"),
            summary: cAll(ltr("A, U, C, G")),
            correct: [
                cLoc("Adenine (A)", "Adenina (A)", "Adenin (A)", "Adenina (A)", "Adénine (A)", "אדנין (A)"),
                cLoc("Uracil (U)", "Uracyl (U)", "Uracil (U)", "Uracilo (U)", "Uracile (U)", "אורציל (U)"),
                cLoc("Cytosine (C)", "Cytozyna (C)", "Cytosin (C)", "Citosina (C)", "Cytosine (C)", "ציטוזין (C)"),
                cLoc("Guanine (G)", "Guanina (G)", "Guanin (G)", "Guanina (G)", "Guanine (G)", "גואנין (G)")
            ],
            distractors: [
                cLoc("Thymine (T)", "Tymina (T)", "Thymin (T)", "Timina (T)", "Thymine (T)", "תימין (T)"),
                cLoc("Deoxyribose", "Deoksyryboza", "Desoxyribose", "Desoxirribosa", "Désoxyribose", "דאוקסיריבוז")
            ],
            explanation: cLoc("RNA contains Uracil instead of Thymine and uses ribose sugar.", "RNA zawiera uracyl zamiast tyminy i cukier rybozę.", "RNA enthält Uracil statt Thymin und den Zucker Ribose.", "ARN contiene Uracilo en lugar de Timina y ribosa.", "L'ARN contient de l'uracile au lieu de thymine.", "RNA מכיל אורציל במקום תימין וסוכר ריבוז.")),

        cSingle("m05", .medium, .cellProcesses, "prompt_cell_single",
            expression: cLoc("Mitosis", "Mitoza", "Mitose", "Mitosis", "Mitose", "מיטוזה"),
            prompt: cLoc("Division producing 2 genetically identical diploid cells:", "Podział dający 2 identyczne genetycznie komórki diploidalne:", "Teilung mit 2 genetisch identischen diploiden Zellen:", "División que produce 2 células diploides idénticas:", "Division donnant 2 cellules diploïdes identiques :", "חלוקה היוצרת 2 תאים דיפלואידיים זהים גנטית:"),
            correct: cLoc("Mitosis", "Mitoza", "Mitose", "Mitosis", "Mitose", "מיטוזה"),
            distractors: [
                cLoc("Meiosis", "Mejoza", "Meiose", "Meiosis", "Méiose", "מיוזה"),
                cLoc("Osmosis", "Osmoza", "Osmose", "Ósmosis", "Osmose", "אוסמוזה"),
                cLoc("Translation", "Translacja", "Translation", "Traducción", "Traduction", "תרגום")
            ],
            explanation: cLoc("Mitosis handles growth and tissue repair.", "Mitoza odpowiada za wzrost i regenerację tkanek.", "Mitose dient dem Wachstum und der Reparatur.", "La mitosis permite el crecimiento y reparación.", "La mitose assure croissance et réparation.", "מיטוזה אחראית לגדילה ותיקון רקמות.")),

        cSingle("m06", .medium, .cellProcesses, "prompt_cell_single",
            expression: cLoc("Meiosis", "Mejoza", "Meiose", "Meiosis", "Méiose", "מיוזה"),
            prompt: cLoc("Division producing 4 unique haploid gametes (sperm/egg):", "Podział dający 4 różne haploidalne gamety:", "Teilung mit 4 verschiedenen haploiden Keimzellen:", "División que produce 4 gametos haploides distintos:", "Division donnant 4 gamètes haploïdes uniques :", "חלוקה היוצרת 4 תאי מין הפלואידיים שונים:"),
            correct: cLoc("Meiosis", "Mejoza", "Meiose", "Meiosis", "Méiose", "מיוזה"),
            distractors: [
                cLoc("Mitosis", "Mitoza", "Mitose", "Mitosis", "Mitose", "מיטוזה"),
                cLoc("Binary Fission", "Podział bezpośredni", "Zweiteilung", "Fisión binaria", "Fission binaire", "חלוקה בינארית"),
                cLoc("Diffusion", "Dyfuzja", "Diffusion", "Difusión", "Diffusion", "דיפוזיה")
            ],
            explanation: cLoc("Meiosis halves chromosome count and enables genetic diversity.", "Mejoza zmniejsza liczbę chromosomów o połowę.", "Meiose halbiert die Chromosomenzahl.", "La meiosis reduce a la mitad los cromosomas.", "La méiose réduit de moitié le nombre de chromosomes.", "מיוזה מפחיתה את מספר הכרומוזומים בחצי.")),

        cSingle("m07", .medium, .bloodGenetics, "prompt_cell_single",
            expression: cLoc("Gamete Chromosomes", "Chromosomy gamety", "Keimzell-Chromosomen", "Cromosomas en gameto", "Chromosomes des gamètes", "כרומוזומים בגמטה"),
            prompt: cLoc("How many chromosomes are in a normal human sperm or egg?", "Ile chromosomów ma prawidłowa ludzka komórka jajowa lub plemnik?", "Wie viele Chromosomen hat eine menschliche Ei- oder Samenzelle?", "¿Cuántos cromosomas tiene un óvulo o espermatozoide humano?", "Combien de chromosomes a un ovule ou spermatozoïde humain ?", "כמה כרומוזומים יש בתא זרע או ביצית תקינים?"),
            correct: cAll("23"),
            distractors: [cAll("46"), cAll("22"), cAll("44")],
            explanation: cLoc("Gametes are haploid (n=23); fertilization restores 46.", "Gamety są haploidalne (n=23); zapłodnienie odtwarza 46.", "Keimzellen sind haploid (n=23); Befruchtung ergibt 46.", "Los gametos son haploides (n=23); al unirse suman 46.", "Les gamètes sont haploïdes (n=23) ; la fécondation donne 46.", "גמטות הן הפלואידיות (23); ההפריה משחזרת 46.")),

        cMulti("m08", .medium, .bloodGenetics, "prompt_cell_blood",
            expression: cLoc("Recipient: \(ltr("A+"))", "Biorca: \(ltr("A+"))", "Empfänger: \(ltr("A+"))", "Receptor: \(ltr("A+"))", "Receveur : \(ltr("A+"))", "מקבל: \(ltr("A+"))"),
            prompt: cLoc("Select red blood cell donors compatible with \(ltr("A+")) :", "Wybierz dawców krwinek czerwonych zgodnych z \(ltr("A+")) :", "Wähle passende Blutspender (Erythrozyten) für \(ltr("A+")) :", "Selecciona donantes de glóbulos rojos para \(ltr("A+")) :", "Sélectionnez les donneurs de globules rouges pour \(ltr("A+")) :", "בחרו תורמי כדוריות דם אדומות המתאימים ל-\(ltr("A+")) :"),
            summary: cAll(ltr("A+, A−, O+, O−")),
            correct: [cAll(ltr("A+")), cAll(ltr("A−")), cAll(ltr("O+")), cAll(ltr("O−"))],
            distractors: [cAll(ltr("B+")), cAll(ltr("AB+"))],
            explanation: cLoc("A+ can receive A or O red cells, Rh+ or Rh−.", "A+ może przyjąć krew A lub O, Rh+ lub Rh−.", "A+ verträgt A oder O sowie Rh+ und Rh−.", "A+ acepta sangre A u O, Rh+ o Rh−.", "A+ accepte les groupes A ou O, Rh+ ou Rh−.", "בעלי A+ יכולים לקבל דם A או O, חיובי או שלילי.")),

        cMulti("m09", .medium, .bloodGenetics, "prompt_cell_blood",
            expression: cLoc("Recipient: \(ltr("B−"))", "Biorca: \(ltr("B−"))", "Empfänger: \(ltr("B−"))", "Receptor: \(ltr("B−"))", "Receveur : \(ltr("B−"))", "מקבל: \(ltr("B−"))"),
            prompt: cLoc("Select red blood cell donors compatible with \(ltr("B−")) :", "Wybierz dawców krwinek czerwonych zgodnych z \(ltr("B−")) :", "Wähle passende Blutspender (Erythrozyten) für \(ltr("B−")) :", "Selecciona donantes de glóbulos rojos para \(ltr("B−")) :", "Sélectionnez les donneurs de globules rouges pour \(ltr("B−")) :", "בחרו תורמי כדוריות דם אדומות המתאימים ל-\(ltr("B−")) :"),
            summary: cAll(ltr("B−, O−")),
            correct: [cAll(ltr("B−")), cAll(ltr("O−"))],
            distractors: [cAll(ltr("B+")), cAll(ltr("O+")), cAll(ltr("A−")), cAll(ltr("AB−"))],
            explanation: cLoc("Rh− recipients require Rh− red cells; B accepts B or O.", "Biorca Rh− wymaga Rh−; grupa B przyjmuje B lub O.", "Rh− benötigt Rh−; Blutgruppe B verträgt B oder O.", "Rh− exige Rh−; el grupo B acepta B u O.", "Rh− exige Rh− ; le groupe B accepte B ou O.", "מקבלים עם Rh− צריכים Rh−; קבוצת B מקבלת B או O.")),

        cSingle("m10", .medium, .bloodGenetics, "prompt_cell_blood",
            expression: cLoc("Universal Donor", "Uniwersalny dawca", "Universalspender", "Donante universal", "Donneur universel", "תורם אוניברסלי"),
            prompt: cLoc("Which blood type is the universal red blood cell donor?", "Która grupa krwi jest uniwersalnym dawcą erytrocytów?", "Welche Blutgruppe ist der universelle Erythrozytenspender?", "¿Qué grupo sanguíneo es el donante universal de glóbulos rojos?", "Quel groupe est le donneur universel de globules rouges ?", "איזה סוג דם הוא התורם האוניברסלי של כדוריות אדומות?"),
            correct: cAll(ltr("O−")),
            distractors: [cAll(ltr("AB+")), cAll(ltr("O+")), cAll(ltr("AB−"))],
            explanation: cLoc("O− cells lack A, B, and Rh surface antigens.", "Krwinki O− nie mają antygenów A, B ani Rh.", "O− hat weder A-, B- noch Rh-Antigene.", "O− carece de antígenos A, B y Rh.", "O− n'a ni antigènes A, B ni Rh.", "לתאי O− אין אנטיגנים מסוג A, B או Rh.")),

        cSingle("m11", .medium, .bloodGenetics, "prompt_cell_blood",
            expression: cLoc("Universal Recipient", "Uniwersalny biorca", "Universalempfänger", "Receptor universal", "Receveur universel", "מקבל אוניברסלי"),
            prompt: cLoc("Which blood type is the universal red blood cell recipient?", "Która grupa krwi jest uniwersalnym biorcą erytrocytów?", "Welche Blutgruppe ist der universelle Empfänger?", "¿Qué grupo sanguíneo es el receptor universal de glóbulos rojos?", "Quel groupe est le receveur universel de globules rouges ?", "איזה סוג דם הוא המקבל האוניברסלי של כדוריות אדומות?"),
            correct: cAll(ltr("AB+")),
            distractors: [cAll(ltr("O−")), cAll(ltr("AB−")), cAll(ltr("A+"))],
            explanation: cLoc("AB+ plasma lacks anti-A, anti-B, and anti-Rh antibodies.", "Osocze AB+ nie zawiera przeciwciał anty-A, anty-B ani anty-Rh.", "AB+ hat keine Antikörper gegen A, B oder Rh.", "El plasma AB+ no tiene anticuerpos anti-A, anti-B ni anti-Rh.", "Le plasma AB+ n'a pas d'anticorps anti-A, B ou Rh.", "בפלזמה של AB+ אין נוגדנים כנגד A, B או Rh.")),

        cSingle("m12", .medium, .bloodGenetics, "prompt_cell_single",
            expression: cAll(ltr("Aa × Aa")),
            prompt: cLoc("In a monohybrid cross \(ltr("Aa × Aa")), what % show the dominant trait?", "W krzyżówce \(ltr("Aa × Aa")) jaki % wykaże cechę dominującą?", "Wie viel % zeigen bei \(ltr("Aa × Aa")) das dominante Merkmal?", "En \(ltr("Aa × Aa")), ¿qué % muestra el rasgo dominante?", "Dans \(ltr("Aa × Aa")), quel % exprime le trait dominant ?", "בהכלאה \(ltr("Aa × Aa")), מהו האחוז שיבטא את התכונה הדומיננטית?"),
            correct: cAll(ltr("75%")),
            distractors: [cAll(ltr("25%")), cAll(ltr("50%")), cAll(ltr("100%"))],
            explanation: cLoc("Offspring genotypes: 1 AA, 2 Aa (dominant = 3/4), 1 aa.", "Genotypy potomstwa: 1 AA, 2 Aa (3/4 dominujące), 1 aa.", "Ergebnis: 1 AA, 2 Aa (3/4 dominant), 1 aa.", "Genotipos: 1 AA, 2 Aa (3/4 dominante), 1 aa.", "Génotypes : 1 AA, 2 Aa (3/4 dominant), 1 aa.", "הגנוטיפים: 1 AA, 2 Aa (3/4 דומיננטי), 1 aa.")),

        cSingle("m13", .medium, .bloodGenetics, "prompt_cell_single",
            expression: cLoc("Phenotype", "Fenotyp", "Phänotyp", "Fenotipo", "Phénotype", "פנוטיפ"),
            prompt: cLoc("What term describes an organism's observable physical traits?", "Jaki termin opisuje widoczne cechy fizyczne organizmu?", "Welcher Begriff beschreibt sichtbare Merkmale?", "¿Qué término describe los rasgos físicos observables?", "Quel terme décrit les traits physiques observables ?", "איזה מונח מתאר את התכונות הפיזיות הנראות של אורגניזם?"),
            correct: cLoc("Phenotype", "Fenotyp", "Phänotyp", "Fenotipo", "Phénotype", "פנוטיפ"),
            distractors: [
                cLoc("Genotype", "Genotyp", "Genotyp", "Genotipo", "Génotype", "גנוטיפ"),
                cLoc("Karyotype", "Kariotyp", "Karyotyp", "Cariotipo", "Caryotype", "קריוטיפ"),
                cLoc("Allele", "Allel", "Allel", "Alelo", "Allèle", "אלל")
            ],
            explanation: cLoc("Phenotype results from genotype plus environmental effects.", "Fenotyp zależy od genotypu oraz wpływu środowiska.", "Der Phänotyp entsteht aus Genotyp und Umwelt.", "El fenotipo surge del genotipo y del entorno.", "Le phénotype résulte du génotype et de l'environnement.", "הפנוטיפ נובע מהגנוטיפ ומהשפעות הסביבה.")),

        cSingle("m14", .medium, .bloodGenetics, "prompt_cell_single",
            expression: cLoc("Homozygous", "Homozygota", "Homozygot", "Homocigoto", "Homozygote", "הומוזיגוט"),
            prompt: cLoc("Having two identical alleles (\(ltr("AA")) or \(ltr("aa"))) is called:", "Posiadanie dwóch takich samych alleli (\(ltr("AA")) lub \(ltr("aa"))): ", "Zwei gleiche Allele (\(ltr("AA")) oder \(ltr("aa"))) nennt man:", "Tener dos alelos iguales (\(ltr("AA")) o \(ltr("aa"))) se llama:", "Avoir deux allèles identiques (\(ltr("AA")) ou \(ltr("aa"))) se dit :", "קיום שני אללים זהים (\(ltr("AA")) או \(ltr("aa"))) נקרא:"),
            correct: cLoc("Homozygous", "Homozygota", "Homozygot", "Homocigoto", "Homozygote", "הומוזיגוט"),
            distractors: [
                cLoc("Heterozygous", "Heterozygota", "Heterozygot", "Heterocigoto", "Hétérozygote", "הטרוזיגוט"),
                cLoc("Haploid", "Haploid", "Haploid", "Haploide", "Haploïde", "הפלואיד"),
                cLoc("Codominant", "Kodominujący", "Kodominant", "Codominante", "Codominant", "קודומיננטי")
            ],
            explanation: cLoc("Heterozygous means two different alleles (Aa).", "Heterozygota oznacza dwa różne allele (Aa).", "Heterozygot bedeutet zwei verschiedene Allele (Aa).", "Heterocigoto implica dos alelos distintos (Aa).", "Hétérozygote signifie deux allèles différents (Aa).", "הטרוזיגוט פירושו שני אללים שונים (Aa).")),

        cSingle("m15", .medium, .organelles, "prompt_cell_single",
            expression: cLoc("Cytoskeleton", "Cytoszkielet", "Zytoskelett", "Citoesqueleto", "Cytosquelette", "שלד התא"),
            prompt: cLoc("Which protein filament network gives cells shape and internal tracks?", "Która sieć włókien białkowych nadaje komórce kształt?", "Welches Proteinnetz gibt der Zelle Form und Halt?", "¿Qué red proteica da forma y sostiene la célula?", "Quel réseau protéique donne sa forme à la cellule ?", "איזו רשת סיבי חלבון מעניקה לתא צורה ויציבות?"),
            correct: cLoc("Cytoskeleton", "Cytoszkielet", "Zytoskelett", "Citoesqueleto", "Cytosquelette", "שלד התא"),
            distractors: [
                cLoc("Cell Wall", "Ściana komórkowa", "Zellwand", "Pared celular", "Paroi cellulaire", "דופן התא"),
                cLoc("Chromatin", "Chromatyna", "Chromatin", "Cromatina", "Chromatine", "כרומטין"),
                cLoc("Cytoplasm", "Cytoplazma", "Zytoplasma", "Citoplasma", "Cytoplasme", "ציטופלזמה")
            ],
            explanation: cLoc("Made of microtubules, actin filaments, and intermediate filaments.", "Tworzą go mikrotubule, filamenty aktynowe i pośrednie.", "Besteht aus Mikrotubuli, Aktin- und Intermediärfilamenten.", "Formado por microtúbulos y filamentos de actina.", "Formé de microtubules et filaments d'actine.", "מורכב ממיקרוטובולים, סיבי אקטין וסיבי ביניים.")),

        cSingle("m16", .medium, .organelles, "prompt_cell_single",
            expression: cLoc("Peroxisome", "Peroksysom", "Peroxisom", "Peroxisoma", "Peroxysome", "פרוקסיזום"),
            prompt: cLoc("Which organelle breaks down hydrogen peroxide (\(ltr("H₂O₂"))) safely?", "Które organellum bezpiecznie rozkłada nadtlenek wodoru (\(ltr("H₂O₂")))?", "Welches Organell baut Wasserstoffperoxid (\(ltr("H₂O₂"))) ab?", "¿Qué orgánulo descompone el peróxido de hidrógeno (\(ltr("H₂O₂")))?", "Quel organite décompose le peroxyde d'hydrogène (\(ltr("H₂O₂"))) ?", "איזה אברון מפרק מי חמצן (\(ltr("H₂O₂"))) בבטחה?"),
            correct: cLoc("Peroxisome", "Peroksysom", "Peroxisom", "Peroxisoma", "Peroxysome", "פרוקסיזום"),
            distractors: [
                cLoc("Ribosome", "Rybosom", "Ribosom", "Ribosoma", "Ribosome", "ריבוזום"),
                cLoc("Nucleolus", "Jąderko", "Nukleolus", "Nucléolo", "Nucléole", "גרעינון"),
                cLoc("Centriole", "Centriola", "Zentriol", "Centriolo", "Centriole", "צנטריול")
            ],
            explanation: cLoc("Peroxisomes use catalase to turn H₂O₂ into water and oxygen.", "Peroksysomy używają katalazy do rozkładu H₂O₂.", "Peroxisomen nutzen Katalase für diesen Abbau.", "Los peroxisomas usan la enzima catalasa.", "Les peroxysomes utilisent l'enzyme catalase.", "פרוקסיזומים משתמשים באנזים קטלאז לפירוק מי חמצן.")),

        // MARK: - Hard (16)
        cSingle("h01", .hard, .dnaRna, "prompt_cell_single",
            expression: cLoc("Start Codon", "Kodon startowy", "Startcodon", "Codón de inicio", "Codon start", "קודון התחלה"),
            prompt: cLoc("Which mRNA codon signals the start of translation (Methionine)?", "Który kodon mRNA rozpoczyna translację (metionina)?", "Welches mRNA-Codon startet die Translation?", "¿Qué codón de ARNm inicia la traducción?", "Quel codon d'ARNm démarre la traduction ?", "איזה קודון mRNA מסמן את תחילת התרגום?"),
            correct: cAll(ltr("AUG")),
            distractors: [cAll(ltr("UAA")), cAll(ltr("UAG")), cAll(ltr("UGA"))],
            explanation: cLoc("AUG recruits the initiator tRNA carrying methionine.", "AUG przyłącza tRNA startowe z metioniną.", "AUG bindet die Start-tRNA mit Methionin.", "AUG une el ARNt iniciador con metionina.", "AUG recrute l'ARNt initiateur à méthionine.", "AUG מגייס את ה-tRNA הראשוני הנושא מתיונין.")),

        cMulti("h02", .hard, .dnaRna, "prompt_cell_multi",
            expression: cLoc("Stop Codons", "Kodony stop", "Stoppcodons", "Codones de parada", "Codons stop", "קודוני סיום"),
            prompt: cLoc("Select the three stop codons in the standard genetic code:", "Wybierz trzy kodony stop w standardowym kodzie genetycznym:", "Wähle die drei Stoppcodons:", "Selecciona los tres codones de parada:", "Sélectionnez les trois codons stop :", "בחרו את שלושת קודוני הסיום בקוד הגנטי:"),
            summary: cAll(ltr("UAA, UAG, UGA")),
            correct: [cAll(ltr("UAA")), cAll(ltr("UAG")), cAll(ltr("UGA"))],
            distractors: [cAll(ltr("AUG")), cAll(ltr("UUU")), cAll(ltr("GGG"))],
            explanation: cLoc("Release factors recognize UAA, UAG, and UGA to halt translation.", "Czynniki uwalniające rozpoznają UAA, UAG i UGA.", "Release-Faktoren stoppen die Translation an UAA, UAG, UGA.", "Los factores de liberación detienen en UAA, UAG y UGA.", "Les facteurs de libération reconnaissent UAA, UAG et UGA.", "גורמי שחרור מזהים את UAA, UAG ו-UGA ומסיימים תרגום.")),

        cSingle("h03", .hard, .dnaRna, "prompt_cell_dna_pair",
            expression: cAll(ltr("ATCGTA")),
            prompt: cLoc("Find the 6-base complementary DNA strand:", "Podaj komplementarną 6-zasadową nić DNA:", "Gib den komplementären 6-Basen-DNA-Strang an:", "Halla la hebra complementaria de ADN (6 bases):", "Trouvez le brin d'ADN complémentaire (6 bases) :", "מצאו את גדיל ה-DNA המשלים (6 בסיסים):"),
            correct: cAll(ltr("TAGCAT")),
            distractors: [cAll(ltr("UAGCAU")), cAll(ltr("TAGCTA")), cAll(ltr("ATCGTA"))],
            explanation: cLoc("A↔T and C↔G applied across all six nucleotides.", "Zasada A↔T i C↔G dla wszystkich sześciu nukleotydów.", "A↔T und C↔G auf alle sechs Basen angewendet.", "A↔T y C↔G en los seis nucleótidos.", "A↔T et C↔G appliqués aux six nucléotides.", "כלל A↔T ו-C↔G מיושם על כל ששת הבסיסים.")),

        cSingle("h04", .hard, .dnaRna, "prompt_cell_dna_pair",
            expression: cAll(ltr("DNA: GCTACG → mRNA?")),
            prompt: cLoc("Transcribe this 6-base DNA template into mRNA:", "Przepisz tę 6-zasadową matrycę DNA na mRNA:", "Schreibe diese 6-Basen-DNA in mRNA um:", "Transcribe este molde de ADN (6 bases) a ARNm:", "Transcrivez cette séquence d'ADN en ARNm :", "שעתקו רצף DNA זה ל-mRNA:"),
            correct: cAll(ltr("CGAUGC")),
            distractors: [cAll(ltr("CGATGC")), cAll(ltr("GCTACG")), cAll(ltr("CGUTGC"))],
            explanation: cLoc("G→C, C→G, T→A, A→U, C→G, G→C gives CGAUGC.", "G→C, C→G, T→A, A→U, C→G, G→C daje CGAUGC.", "G→C, C→G, T→A, A→U, C→G, G→C ergibt CGAUGC.", "G→C, C→G, T→A, A→U, C→G, G→C da CGAUGC.", "G→C, C→G, T→A, A→U, C→G, G→C donne CGAUGC.", "G→C, C→G, T→A, A→U, C→G, G→C נותן CGAUGC.")),

        cSingle("h05", .hard, .dnaRna, "prompt_cell_single",
            expression: cLoc("Codon Length", "Długość kodonu", "Codonlänge", "Longitud del codón", "Longueur d'un codon", "אורך קודון"),
            prompt: cLoc("How many nucleotides make up a single mRNA codon?", "Ile nukleotydów tworzy jeden kodon mRNA?", "Wie viele Nukleotide bilden ein mRNA-Codon?", "¿Cuántos nucleótidos forman un codón de ARNm?", "Combien de nucléotides forment un codon d'ARNm ?", "כמה נוקלאוטידים מרכיבים קודון mRNA אחד?"),
            correct: cAll("3"),
            distractors: [cAll("2"), cAll("4"), cAll("6")],
            explanation: cLoc("4³ = 64 possible triplet codons encode 20 amino acids.", "4³ = 64 możliwe trójki kodują 20 aminokwasów.", "4³ = 64 Tripletts codieren 20 Aminosäuren.", "4³ = 64 tripletes codifican 20 aminoácidos.", "4³ = 64 triplets codent 20 acides aminés.", "4³ = 64 שלשות אפשריות המקודדות 20 חומצות אמינו.")),

        cSingle("h06", .hard, .cellProcesses, "prompt_cell_single",
            expression: cLoc("Active Transport", "Transport aktywny", "Aktiver Transport", "Transporte activo", "Transport actif", "הובלה פעילה"),
            prompt: cLoc("Moving solutes AGAINST their concentration gradient using ATP:", "Transport substancji PRZECIW gradientowi stężeń z użyciem ATP:", "Stofftransport GEGEN das Gefälle mit ATP:", "Mover solutos CONTRA el gradiente usando ATP:", "Transport CONTRE le gradient grâce à l'ATP :", "הובלת מומסים נגד מפל הריכוזים בעזרת ATP:"),
            correct: cLoc("Active Transport", "Transport aktywny", "Aktiver Transport", "Transporte activo", "Transport actif", "הובלה פעילה"),
            distractors: [
                cLoc("Diffusion", "Dyfuzja", "Diffusion", "Difusión", "Diffusion", "דיפוזיה"),
                cLoc("Osmosis", "Osmoza", "Osmose", "Ósmosis", "Osmose", "אוסמוזה"),
                cLoc("Facilitated Diffusion", "Dyfuzja ułatwiona", "Erleichterte Diffusion", "Difusión facilitada", "Diffusion facilitée", "דיפוזיה מזורזת")
            ],
            explanation: cLoc("Membrane pumps expend ATP to push ions uphill.", "Pompy błonowe zużywają ATP, by pompować jony w górę gradientu.", "Pumpen verbrauchen ATP für den Transport bergauf.", "Las bombas gastan ATP para mover iones contra gradiente.", "Les pompes dépensent de l'ATP pour transporter les ions.", "משאבות קרום צורכות ATP כדי להעביר יונים נגד המפל.")),

        cSingle("h07", .hard, .cellProcesses, "prompt_cell_single",
            expression: cLoc("Endocytosis", "Endocytoza", "Endozytose", "Endocitosis", "Endocytose", "אנדוציטוזה"),
            prompt: cLoc("Taking large material INTO the cell by engulfing it in membrane:", "Pobieranie dużych cząsteczek DO komórki w pęcherzyku błonowym:", "Aufnahme großer Stoffe IN die Zelle via Vesikel:", "Introducir material grande en la célula envolviéndolo:", "Faire entrer de gros matériaux dans une vésicule :", "הכנסת חומרים גדולים לתא על ידי עיטופם בקרום:"),
            correct: cLoc("Endocytosis", "Endocytoza", "Endozytose", "Endocitosis", "Endocytose", "אנדוציטוזה"),
            distractors: [
                cLoc("Exocytosis", "Egzocytoza", "Exozytose", "Exocitosis", "Exocytose", "אקסוציטוזה"),
                cLoc("Osmosis", "Osmoza", "Osmose", "Ósmosis", "Osmose", "אוסמוזה"),
                cLoc("Apoptosis", "Apoptoza", "Apoptose", "Apoptosis", "Apoptose", "אפופטוזיס")
            ],
            explanation: cLoc("Includes phagocytosis (solids) and pinocytosis (fluids).", "Obejmuje fagocytozę (ciała stałe) i pinocytozę (płyny).", "Umfasst Phagozytose und Pinozytose.", "Incluye fagocitosis y pinocitosis.", "Inclut phagocytose et pinocytose.", "כולל פגוציטוזה (מוצקים) ופינוציטוזה (נוזלים).")),

        cSingle("h08", .hard, .cellProcesses, "prompt_cell_single",
            expression: cLoc("Exocytosis", "Egzocytoza", "Exozytose", "Exocitosis", "Exocytose", "אקסוציטוזה"),
            prompt: cLoc("Releasing vesicle contents OUTSIDE by fusing with the membrane:", "Uwalnianie zawartości pęcherzyka NA ZEWNĄTRZ komórki:", "Abgabe von Vesikelinhalt NACH AUSSEN:", "Liberar el contenido de una vesícula AL EXTERIOR:", "Libérer le contenu d'une vésicule À L'EXTÉRIEUR :", "שחרור תוכן בועית אל מחוץ לתא באמצעות איחוי עם הקרום:"),
            correct: cLoc("Exocytosis", "Egzocytoza", "Exozytose", "Exocitosis", "Exocytose", "אקסוציטוזה"),
            distractors: [
                cLoc("Endocytosis", "Endocytoza", "Endozytose", "Endocitosis", "Endocytose", "אנדוציטוזה"),
                cLoc("Diffusion", "Dyfuzja", "Diffusion", "Difusión", "Diffusion", "דיפוזיה"),
                cLoc("Autophagy", "Autofagia", "Autophagie", "Autofagia", "Autophagie", "אוטופאגיה")
            ],
            explanation: cLoc("Used to secrete hormones, enzymes, and neurotransmitters.", "Służy do wydzielania hormonów, enzymów i neuroprzekaźników.", "Dient der Sekretion von Hormonen und Enzymen.", "Usado para secretar hormonas y neurotransmisores.", "Permet de sécréter hormones et neurotransmetteurs.", "משמש להפרשת הורמונים, אנזימים ומוליכים עצביים.")),

        cSingle("h09", .hard, .cellProcesses, "prompt_cell_single",
            expression: cLoc("Hypertonic Solution", "Roztwór hipertoniczny", "Hypertone Lösung", "Solución hipertónica", "Solution hypertonique", "תמיסה היפרטונית"),
            prompt: cLoc("A solution with higher solute outside, causing animal cells to shrink:", "Roztwór o wyższym stężeniu na zewnątrz, powodujący kurczenie komórki:", "Höhere Konzentration außen, Tierzellen schrumpfen:", "Más soluto fuera; la célula animal se encoge:", "Plus de soluté dehors ; la cellule animale rétrécit :", "תמיסה מרוכזת יותר בחוץ הגורמת לתא בעל חיים להתכווץ:"),
            correct: cLoc("Hypertonic", "Hipertoniczny", "Hyperton", "Hipertónica", "Hypertonique", "היפרטונית"),
            distractors: [
                cLoc("Hypotonic", "Hipotoniczny", "Hypoton", "Hipotónica", "Hypotonique", "היפוטונית"),
                cLoc("Isotonic", "Izotoniczny", "Isoton", "Isotónica", "Isotonique", "איזוטונית"),
                cLoc("Hydrophilic", "Hydrofilowy", "Hydrophil", "Hidrófila", "Hydrophile", "הידרופילית")
            ],
            explanation: cLoc("Water leaves the cell by osmosis toward the saltier outside.", "Woda ucieka z komórki przez osmozę na zewnątrz.", "Wasser verlässt die Zelle osmotisch.", "El agua sale de la célula por ósmosis.", "L'eau quitte la cellule par osmose.", "מים יוצאים מהתא באוסמוזה אל הסביבה המלוחה.")),

        cSingle("h10", .hard, .cellProcesses, "prompt_cell_single",
            expression: cLoc("Hypotonic Solution", "Roztwór hipotoniczny", "Hypotone Lösung", "Solución hipotónica", "Solution hypotonique", "תמיסה היפוטונית"),
            prompt: cLoc("A solution with lower solute outside; water enters and cell swells:", "Niższe stężenie na zewnątrz; woda wpływa i komórka pęcznieje:", "Geringere Konzentration außen; Zelle schwillt an:", "Menos soluto fuera; entra agua y la célula se hincha:", "Moins de soluté dehors ; l'eau entre et la cellule gonfle :", "פחות מומסים בחוץ; מים נכנסים והתא מתנפח:"),
            correct: cLoc("Hypotonic", "Hipotoniczny", "Hypoton", "Hipotónica", "Hypotonique", "היפוטונית"),
            distractors: [
                cLoc("Hypertonic", "Hipertoniczny", "Hyperton", "Hipertónica", "Hypertonique", "היפרטונית"),
                cLoc("Isotonic", "Izotoniczny", "Isoton", "Isotónica", "Isotonique", "איזוטונית"),
                cLoc("Hydrophobic", "Hydrofobowy", "Hydrophob", "Hidrófoba", "Hydrophobe", "הידרופובית")
            ],
            explanation: cLoc("Animal cells may burst (lyse) in strongly hypotonic solutions.", "Komórki zwierzęce mogą pęknąć (liza) w roztworze hipotonicznym.", "Tierzellen können in hypotoner Lösung platzen.", "Las células animales pueden estallar (lisis).", "Les cellules animales peuvent éclater (lyse).", "תאי בעלי חיים עלולים להתפוצץ בתמיסה היפוטונית.")),

        cSingle("h11", .hard, .cellProcesses, "prompt_cell_single",
            expression: cLoc("Isotonic Solution", "Roztwór izotoniczny", "Isotone Lösung", "Solución isotónica", "Solution isotonique", "תמיסה איזוטונית"),
            prompt: cLoc("Equal solute inside and outside; zero net water movement:", "Równe stężenie wewnątrz i na zewnątrz; brak wypadkowego ruchu wody:", "Gleiche Konzentration innen und außen:", "Igual soluto dentro y fuera; sin flujo neto de agua:", "Même concentration dedans et dehors :", "ריכוז שווה בפנים ובחוץ; ללא תנועת מים נטו:"),
            correct: cLoc("Isotonic", "Izotoniczny", "Isoton", "Isotónica", "Isotonique", "איזוטונית"),
            distractors: [
                cLoc("Hypertonic", "Hipertoniczny", "Hyperton", "Hipertónica", "Hypertonique", "היפרטונית"),
                cLoc("Hypotonic", "Hipotoniczny", "Hypoton", "Hipotónica", "Hypotonique", "היפוטונית"),
                cLoc("Acidic", "Kwaśny", "Sauer", "Ácida", "Acide", "חומצית")
            ],
            explanation: cLoc("Saline IV drips are isotonic to human blood cells.", "Kroplówka fizjologiczna jest izotoniczna wobec krwi.", "Physiologische Kochsalzlösung ist isoton zum Blut.", "El suero salino es isotónico con la sangre.", "Le sérum physiologique est isotonique au sang.", "תמיסת המלח בעירוי איזוטונית לתאי הדם.")),

        cMulti("h12", .hard, .dnaRna, "prompt_cell_multi",
            expression: cLoc("Purines", "Puryny", "Purine", "Purinas", "Purines", "פורינים"),
            prompt: cLoc("Select the double-ring purine bases:", "Wybierz dwupierścieniowe zasady purynowe:", "Wähle die zweiringigen Purinbasen:", "Selecciona las bases purinas de doble anillo:", "Sélectionnez les bases puriques à double cycle :", "בחרו את בסיסי הפורין הדו-טבעתיים:"),
            summary: cLoc("Adenine, Guanine", "Adenina, Guanina", "Adenin, Guanin", "Adenina, Guanina", "Adénine, Guanine", "אדנין, גואנין"),
            correct: [
                cLoc("Adenine", "Adenina", "Adenin", "Adenina", "Adénine", "אדנין"),
                cLoc("Guanine", "Guanina", "Guanin", "Guanina", "Guanine", "גואנין")
            ],
            distractors: [
                cLoc("Cytosine", "Cytozyna", "Cytosin", "Citosina", "Cytosine", "ציטוזין"),
                cLoc("Thymine", "Tymina", "Thymin", "Timina", "Thymine", "תימין"),
                cLoc("Uracil", "Uracyl", "Uracil", "Uracilo", "Uracile", "אורציל")
            ],
            explanation: cLoc("Purines (A, G) pair with pyrimidines (C, T, U) to keep helix width constant.", "Puryny (A, G) łączą się z pirymidynami (C, T, U).", "Purine (A, G) paaren sich mit Pyrimidinen (C, T, U).", "Purinas (A, G) se emparejan con pirimidinas (C, T, U).", "Les purines (A, G) s'apparient aux pyrimidines (C, T, U).", "פורינים (A, G) מזווגים עם פירימידינים (C, T, U).")),

        cMulti("h13", .hard, .dnaRna, "prompt_cell_multi",
            expression: cLoc("Pyrimidines", "Pirymidyny", "Pyrimidine", "Pirimidinas", "Pyrimidines", "פירימידינים"),
            prompt: cLoc("Select the single-ring pyrimidine bases:", "Wybierz jednopierścieniowe zasady pirymidynowe:", "Wähle die einringigen Pyrimidinbasen:", "Selecciona las bases pirimidinas de un anillo:", "Sélectionnez les bases pyrimidiques à un cycle :", "בחרו את בסיסי הפירימידין החד-טבעתיים:"),
            summary: cLoc("Cytosine, Thymine, Uracil", "Cytozyna, Tymina, Uracyl", "Cytosin, Thymin, Uracil", "Citosina, Timina, Uracilo", "Cytosine, Thymine, Uracile", "ציטוזין, תימין, אורציל"),
            correct: [
                cLoc("Cytosine", "Cytozyna", "Cytosin", "Citosina", "Cytosine", "ציטוזין"),
                cLoc("Thymine", "Tymina", "Thymin", "Timina", "Thymine", "תימין"),
                cLoc("Uracil", "Uracyl", "Uracil", "Uracilo", "Uracile", "אורציל")
            ],
            distractors: [
                cLoc("Adenine", "Adenina", "Adenin", "Adenina", "Adénine", "אדנין"),
                cLoc("Guanine", "Guanina", "Guanin", "Guanina", "Guanine", "גואנין")
            ],
            explanation: cLoc("Mnemonic: CUT the Py (Cytosine, Uracil, Thymine).", "C, T i U to pojedyncze pierścienie (pirymidyny).", "C, T und U sind einringige Pyrimidine.", "C, T y U son pirimidinas de un solo anillo.", "C, T et U sont des pyrimidines à un seul cycle.", "C, T ו-U הם פירימידינים בעלי טבעת אחת.")),

        cSingle("h14", .hard, .bloodGenetics, "prompt_cell_single",
            expression: cLoc("Codominance", "Kodominacja", "Kodominanz", "Codominancia", "Codominance", "קודומיננטיות"),
            prompt: cLoc("Both alleles are FULLY expressed at once (e.g., \(ltr("AB")) blood type):", "Oba allele są W PEŁNI wyrażone naraz (np. grupa krwi \(ltr("AB"))):", "Beide Allele werden VOLL ausgeprägt (z.B. Blutgruppe \(ltr("AB"))):", "Ambos alelos se expresan por completo (ej. grupo \(ltr("AB"))):", "Les deux allèles s'expriment pleinement (ex. groupe \(ltr("AB"))) :", "שני האללים מתבטאים במלואם יחד (למשל סוג דם \(ltr("AB"))):"),
            correct: cLoc("Codominance", "Kodominacja", "Kodominanz", "Codominancia", "Codominance", "קודומיננטיות"),
            distractors: [
                cLoc("Incomplete Dominance", "Dominacja niepełna", "Intermediär", "Dominancia incompleta", "Dominance incomplète", "דומיננטיות חלקית"),
                cLoc("Recessive Inheritance", "Dziedziczenie recesywne", "Rezessiv", "Herencia recesiva", "Hérédité récessive", "תורשה רצסיבית"),
                cLoc("Epistasis", "Epistaza", "Epistasie", "Epistasis", "Épistasie", "אפיסטאזיס")
            ],
            explanation: cLoc("AB individuals display both A and B antigens on red cells.", "Osoby AB mają jednocześnie antygeny A i B.", "AB zeigt sowohl A- als auch B-Antigene.", "Las personas AB presentan antígenos A y B.", "Les individus AB expriment les antigènes A et B.", "לבעלי סוג דם AB יש גם אנטיגן A וגם B.")),

        cSingle("h15", .hard, .bloodGenetics, "prompt_cell_single",
            expression: cLoc("Incomplete Dominance", "Dominacja niepełna", "Intermediärer Erbgang", "Dominancia incompleta", "Dominance incomplète", "דומיננטיות חלקית"),
            prompt: cLoc("Heterozygote shows a blended trait (red × white → pink flowers):", "Heterozygota ma cechę pośrednią (czerwony × biały → różowy):", "Mischform beim Heterozygoten (rot × weiß → rosa):", "Heterocigoto muestra rasgo mezclado (rojo × blanco → rosa):", "Hétérozygote intermédiaire (rouge × blanc → rose) :", "הטרוזיגוט המציג תכונת ביניים (אדום × לבן ← ורוד):"),
            correct: cLoc("Incomplete Dominance", "Dominacja niepełna", "Intermediärer Erbgang", "Dominancia incompleta", "Dominance incomplète", "דומיננטיות חלקית"),
            distractors: [
                cLoc("Codominance", "Kodominacja", "Kodominanz", "Codominancia", "Codominance", "קודומיננטיות"),
                cLoc("Polygenic Inheritance", "Dziedziczenie poligenowe", "Polygenie", "Herencia poligénica", "Polygénie", "תורשה פוליגנית"),
                cLoc("Linkage", "Sprzężenie", "Kopplung", "Ligamiento", "Liaison génétique", "תאחיזה")
            ],
            explanation: cLoc("Unlike codominance, neither allele completely masks the other.", "Żaden allel nie maskuje całkowicie drugiego.", "Kein Allel überdeckt das andere vollständig.", "Ningún alelo oculta del todo al otro.", "Aucun allèle ne masque totalement l'autre.", "אף אלל אינו ממסך לחלוטין את האלל האחר.")),

        cSingle("h16", .hard, .bloodGenetics, "prompt_cell_single",
            expression: cLoc("Autosomes", "Autosomy", "Autosomen", "Autosomas", "Autosomes", "אוטוזומים"),
            prompt: cLoc("How many non-sex chromosomes (autosomes) are in a human diploid cell?", "Ile chromosomów niepłciowych (autosomów) ma komórka człowieka?", "Wie viele Autosomen besitzt eine menschliche Körperzelle?", "¿Cuántos autosomas tiene una célula diploide humana?", "Combien d'autosomes compte une cellule diploïde humaine ?", "כמה אוטוזומים (כרומוזומים שאינם מין) יש בתא גוף אנושי?"),
            correct: cAll("44"),
            distractors: [cAll("46"), cAll("22"), cAll("23")],
            explanation: cLoc("44 autosomes (22 pairs) plus 2 sex chromosomes = 46 total.", "44 autosomy (22 pary) plus 2 chromosomy płci = 46.", "44 Autosomen (22 Paare) plus 2 Geschlechtschromosomen = 46.", "44 autosomas (22 pares) más 2 sexuales = 46.", "44 autosomes (22 paires) plus 2 sexuels = 46.", "44 אוטוזומים (22 זוגות) ועוד 2 כרומוזומי מין = 46.")),

        // MARK: - Ultimate (16)
        cSingle("u01", .ultimate, .dnaRna, "prompt_cell_single",
            expression: cLoc("Helicase", "Helikaza", "Helikase", "Helicasa", "Hélicase", "הליקאז"),
            prompt: cLoc("Which enzyme unwinds the DNA double helix during replication?", "Który enzym rozplata podwójną helisę DNA w replikacji?", "Welches Enzym entwindet die DNA-Doppelhelix?", "¿Qué enzima desenrolla la doble hélice de ADN?", "Quelle enzyme déroule la double hélice d'ADN ?", "איזה אנזים פותח את הסליל הכפול של ה-DNA בשכפול?"),
            correct: cLoc("Helicase", "Helikaza", "Helikase", "Helicasa", "Hélicase", "הליקאז"),
            distractors: [
                cLoc("DNA Ligase", "Ligaza DNA", "DNA-Ligase", "ADN ligasa", "ADN ligase", "ליגאז DNA"),
                cLoc("Primase", "Prymaza", "Primase", "Primasa", "Primase", "פרימאז"),
                cLoc("Telomerase", "Telomeraza", "Telomerase", "Telomerasa", "Télomérase", "טלומראז")
            ],
            explanation: cLoc("Helicase breaks hydrogen bonds between complementary bases.", "Helikaza zrywa wiązania wodorowe między zasadami.", "Helikase spaltet Wasserstoffbrücken zwischen Basen.", "La helicasa rompe puentes de hidrógeno entre bases.", "L'hélicase rompt les liaisons hydrogène entre bases.", "הליקאז מנתק קשרי מימן בין זוגות הבסיסים.")),

        cSingle("u02", .ultimate, .dnaRna, "prompt_cell_single",
            expression: cLoc("DNA Polymerase", "Polimeraza DNA", "DNA-Polymerase", "ADN polimerasa", "ADN polymérase", "פולימראז DNA"),
            prompt: cLoc("Which enzyme builds the new DNA strand by adding nucleotides?", "Który enzym dobudowuje nową nić DNA?", "Welches Enzym baut den neuen DNA-Strang auf?", "¿Qué enzima sintetiza la nueva hebra de ADN?", "Quelle enzyme synthétise le nouveau brin d'ADN ?", "איזה אנזים בונה את גדיל ה-DNA החדש?"),
            correct: cLoc("DNA Polymerase", "Polimeraza DNA", "DNA-Polymerase", "ADN polimerasa", "ADN polymérase", "פולימראז DNA"),
            distractors: [
                cLoc("Helicase", "Helikaza", "Helikase", "Helicasa", "Hélicase", "הליקאז"),
                cLoc("DNA Ligase", "Ligaza DNA", "DNA-Ligase", "ADN ligasa", "ADN ligase", "ליגאז DNA"),
                cLoc("RNA Polymerase", "Polimeraza RNA", "RNA-Polymerase", "ARN polimerasa", "ARN polymérase", "פולימראז RNA")
            ],
            explanation: cLoc("Also proofreads newly inserted bases to lower error rates.", "Koryguje także błędy podczas kopiowania DNA.", "Sie überprüft zudem neu eingebaute Basen.", "También corrige errores durante la síntesis.", "Elle corrige aussi les erreurs d'appariement.", "גם מבצע הגהה של הבסיסים החדשים למניעת טעויות.")),

        cSingle("u03", .ultimate, .dnaRna, "prompt_cell_single",
            expression: cLoc("RNA Polymerase", "Polimeraza RNA", "RNA-Polymerase", "ARN polimerasa", "ARN polymérase", "פולימראז RNA"),
            prompt: cLoc("Which enzyme synthesizes mRNA from a DNA template?", "Który enzym syntetyzuje mRNA na matrycy DNA?", "Welches Enzym synthetisiert mRNA an der DNA-Vorlage?", "¿Qué enzima sintetiza ARNm a partir del ADN?", "Quelle enzyme synthétise l'ARNm depuis l'ADN ?", "איזה אנזים מסנתז mRNA מתבנית DNA?"),
            correct: cLoc("RNA Polymerase", "Polimeraza RNA", "RNA-Polymerase", "ARN polimerasa", "ARN polymérase", "פולימראז RNA"),
            distractors: [
                cLoc("DNA Polymerase", "Polimeraza DNA", "DNA-Polymerase", "ADN polimerasa", "ADN polymérase", "פולימראז DNA"),
                cLoc("DNA Ligase", "Ligaza DNA", "DNA-Ligase", "ADN ligasa", "ADN ligase", "ליגאז DNA"),
                cLoc("Primase", "Prymaza", "Primase", "Primasa", "Primase", "פרימאז")
            ],
            explanation: cLoc("Binds promoters and transcribes genes without needing a primer.", "Wiąże się z promotorem i nie wymaga startera.", "Bindet am Promotor und braucht keinen Primer.", "Se une al promotor sin necesitar cebador.", "Se lie au promoteur sans amorce.", "נקשר לפרומוטור ואינו זקוק לפריימר.")),

        cSingle("u04", .ultimate, .dnaRna, "prompt_cell_single",
            expression: cLoc("DNA Ligase", "Ligaza DNA", "DNA-Ligase", "ADN ligasa", "ADN ligase", "ליגאז DNA"),
            prompt: cLoc("Which enzyme seals nicks to join Okazaki fragments?", "Który enzym łączy fragmenty Okazaki w jedną nić?", "Welches Enzym verknüpft Okazaki-Fragmente?", "¿Qué enzima une los fragmentos de Okazaki?", "Quelle enzyme soude les fragments d'Okazaki ?", "איזה אנזים מאחה את מקטעי אוקזקי לגדיל רציף?"),
            correct: cLoc("DNA Ligase", "Ligaza DNA", "DNA-Ligase", "ADN ligasa", "ADN ligase", "ליגאז DNA"),
            distractors: [
                cLoc("Helicase", "Helikaza", "Helikase", "Helicasa", "Hélicase", "הליקאז"),
                cLoc("Primase", "Prymaza", "Primase", "Primasa", "Primase", "פרימאז"),
                cLoc("Restriction Enzyme", "Enzym restrykcyjny", "Restriktionsenzym", "Enzima de restricción", "Enzyme de restriction", "אנזים הגבלה")
            ],
            explanation: cLoc("Forms phosphodiester bonds to repair the sugar-phosphate backbone.", "Tworzy wiązania fosfodiestrowe w szkielecie DNA.", "Bildet Phosphodiesterbindungen im DNA-Rückgrat.", "Crea enlaces fosfodiéster en el esqueleto del ADN.", "Crée des liaisons phosphodiester dans le squelette.", "יוצר קשרי פוספודיאסטר בעמוד השדרה של ה-DNA.")),

        cSingle("u05", .ultimate, .dnaRna, "prompt_cell_single",
            expression: cLoc("Primase", "Prymaza", "Primase", "Primasa", "Primase", "פרימאז"),
            prompt: cLoc("Which enzyme lays down short RNA primers to start replication?", "Który enzym tworzy krótkie startery RNA przed replikacją?", "Welches Enzym legt RNA-Primer für die Replikation an?", "¿Qué enzima coloca cebadores de ARN al replicar?", "Quelle enzyme pose les amorces d'ARN ?", "איזה אנזים מניח פריימרים של RNA לתחילת השכפול?"),
            correct: cLoc("Primase", "Prymaza", "Primase", "Primasa", "Primase", "פרימאז"),
            distractors: [
                cLoc("DNA Ligase", "Ligaza DNA", "DNA-Ligase", "ADN ligasa", "ADN ligase", "ליגאז DNA"),
                cLoc("Helicase", "Helikaza", "Helikase", "Helicasa", "Hélicase", "הליקאז"),
                cLoc("Catalase", "Katalaza", "Katalase", "Catalasa", "Catalase", "קטלאז")
            ],
            explanation: cLoc("DNA polymerase can only extend an existing 3'-OH group.", "Polimeraza DNA może tylko wydłużać gotowy koniec 3'-OH.", "DNA-Polymerase kann nur bestehende 3'-OH-Enden verlängern.", "La ADN polimerasa solo elonga un extremo 3'-OH.", "L'ADN polymérase ne peut qu'allonger une extrémité 3'-OH.", "פולימראז DNA יכול רק להאריך קצה 3'-OH קיים.")),

        cSingle("u06", .ultimate, .dnaRna, "prompt_cell_single",
            expression: cLoc("Synthesis Direction", "Kierunek syntezy", "Syntheserichtung", "Dirección de síntesis", "Sens de synthèse", "כיוון הסינתזה"),
            prompt: cLoc("In what direction are new DNA and RNA strands always synthesized?", "W jakim kierunku zawsze powstają nowe nici DNA i RNA?", "In welcher Richtung wachsen neue DNA-/RNA-Stränge?", "¿En qué dirección se sintetizan ADN y ARN?", "Dans quel sens ADN et ARN sont-ils synthétisés ?", "באיזה כיוון מסונתזים תמיד גדילי DNA ו-RNA חדשים?"),
            correct: cAll(ltr("5' → 3'")),
            distractors: [cAll(ltr("3' → 5'")), cAll(ltr("5' → 5'")), cAll(ltr("3' → 3'"))],
            explanation: cLoc("Nucleotides are added to the free 3' hydroxyl end.", "Nukleotydy dołączane są do wolnego końca 3'.", "Neue Nukleotide werden ans freie 3'-Ende gehängt.", "Los nucleótidos se añaden al extremo 3'.", "Les nucléotides s'ajoutent à l'extrémité 3'.", "נוקלאוטידים מתווספים לקצה ה-3' החופשי.")),

        cSingle("u07", .ultimate, .dnaRna, "prompt_cell_single",
            expression: cLoc("Okazaki Fragments", "Fragmenty Okazaki", "Okazaki-Fragmente", "Fragmentos de Okazaki", "Fragments d'Okazaki", "מקטעי אוקזקי"),
            prompt: cLoc("Short DNA pieces formed on the lagging strand during replication:", "Krótkie odcinki DNA na nici opóźnionej podczas replikacji:", "Kurze DNA-Stücke am Folgestrang:", "Fragmentos cortos de ADN en la hebra rezagada:", "Courts fragments d'ADN sur le brin retardé :", "מקטעי DNA קצרים הנוצרים בגדיל המאחר בשכפול:"),
            correct: cLoc("Okazaki Fragments", "Fragmenty Okazaki", "Okazaki-Fragmente", "Fragmentos de Okazaki", "Fragments d'Okazaki", "מקטעי אוקזקי"),
            distractors: [
                cLoc("Introns", "Introny", "Introns", "Intrones", "Introns", "אינטרונים"),
                cLoc("Telomeres", "Telomery", "Telomere", "Telómeros", "Télomères", "טלומרים"),
                cLoc("Plasmids", "Plazmidy", "Plasmide", "Plásmidos", "Plasmides", "פלסמידים")
            ],
            explanation: cLoc("Because synthesis is 5'→3', the lagging strand is built backwards in pieces.", "Nić opóźniona musi powstawać odcinkami.", "Der Folgestrang wird abschnittsweise gebildet.", "La hebra rezagada se sintetiza por tramos.", "Le brin retardé est synthétisé par morceaux.", "הגדיל המאחר נבנה במקטעים בגלל אילוץ הכיוון.")),

        cSingle("u08", .ultimate, .dnaRna, "prompt_cell_single",
            expression: cLoc("Introns", "Introny", "Introns", "Intrones", "Introns", "אינטרונים"),
            prompt: cLoc("Non-coding RNA segments REMOVED during eukaryotic splicing:", "Niekodujące odcinki RNA USUWANE podczas splicingu:", "Nichtcodierende RNA-Abschnitte, die entfernt werden:", "Segmentos no codificantes eliminados al empalmar ARN:", "Segments non codants retirés lors de l'épissage :", "מקטעי RNA לא-מקודדים המוסרים במהלך שחבור:"),
            correct: cLoc("Introns", "Introny", "Introns", "Intrones", "Introns", "אינטרונים"),
            distractors: [
                cLoc("Exons", "Eksony", "Exons", "Exones", "Exons", "אקסונים"),
                cLoc("Codons", "Kodony", "Codons", "Codones", "Codons", "קודונים"),
                cLoc("Anticodons", "Antykodony", "Anticodons", "Anticodones", "Anticodons", "אנטי-קודונים")
            ],
            explanation: cLoc("Exons remain and are spliced together to form mature mRNA.", "Eksony zostają połączone w dojrzałe mRNA.", "Exons bleiben erhalten und bilden reife mRNA.", "Los exones se unen para formar el ARNm maduro.", "Les exons sont reliés pour former l'ARNm mature.", "האקסונים נשארים ומתחברים ליצירת mRNA בוגר.")),

        cSingle("u09", .ultimate, .dnaRna, "prompt_cell_single",
            expression: cLoc("tRNA Anticodon", "Antykodon tRNA", "tRNA-Anticodon", "Anticodón ARNt", "Anticodon ARNt", "אנטי-קודון tRNA"),
            prompt: cLoc("Which RNA molecule carries an anticodon and delivers amino acids?", "Które RNA ma antykodon i dostarcza aminokwasy?", "Welches RNA-Molekül trägt ein Anticodon?", "¿Qué ARN posee anticodón y lleva aminoácidos?", "Quel ARN porte un anticodon et les acides aminés ?", "איזה RNA נושא אנטי-קודון ומביא חומצות אמינו לריבוזום?"),
            correct: cAll(ltr("tRNA")),
            distractors: [cAll(ltr("mRNA")), cAll(ltr("rRNA")), cAll(ltr("siRNA"))],
            explanation: cLoc("Transfer RNA matches mRNA codons inside the ribosome.", "tRNA dopasowuje się do kodonów mRNA w rybosomie.", "Transfer-RNA passt sich Codons im Ribosom an.", "El ARN de transferencia empareja codones en el ribosoma.", "L'ARN de transfert s'apparie aux codons dans le ribosome.", "tRNA מזווג את האנטי-קודון לקודון ב-mRNA.")),

        cSingle("u10", .ultimate, .dnaRna, "prompt_cell_single",
            expression: cAll(ltr("rRNA")),
            prompt: cLoc("Which RNA forms the structural and catalytic core of ribosomes?", "Które RNA tworzy szkielet i rdzeń katalityczny rybosomu?", "Welches RNA bildet den Kern der Ribosomen?", "¿Qué ARN forma el núcleo de los ribosomas?", "Quel ARN forme le cœur des ribosomes ?", "איזה RNA מהווה את הליבה המבנית והקטליטית של הריבוזום?"),
            correct: cAll(ltr("rRNA")),
            distractors: [cAll(ltr("mRNA")), cAll(ltr("tRNA")), cAll(ltr("snRNA"))],
            explanation: cLoc("Ribosomal RNA acts as a ribozyme catalyzing peptide bonds.", "rRNA katalizuje powstawanie wiązań peptydowych.", "rRNA katalysiert Peptidbindungen.", "El ARNr cataliza los enlaces peptídicos.", "L'ARNr catalyse les liaisons peptidiques.", "rRNA מזרז את יצירת הקשרים הפפטידיים.")),

        cSingle("u11", .ultimate, .bloodGenetics, "prompt_cell_single",
            expression: cLoc("Frameshift Mutation", "Mutacja zmiany ramki", "Leserastermutation", "Mutación de marco", "Mutation par décalage", "מוטציית הסטת מסגרת"),
            prompt: cLoc("Insertion or deletion (not a multiple of 3) altering every downstream codon:", "Insercja/delecja (nie wielokrotność 3) zmieniająca ramkę odczytu:", "Insertion/Deletion (kein Vielfaches von 3), die das Raster verschiebt:", "Inserción/deleción que altera el marco de lectura:", "Insertion/délétion décalant le cadre de lecture :", "החדרה או מחיקה (לא כפולה של 3) המסיטה את מסגרת הקריאה:"),
            correct: cLoc("Frameshift Mutation", "Mutacja zmiany ramki", "Leserastermutation", "Mutación de marco", "Mutation par décalage", "מוטציית הסטת מסגרת"),
            distractors: [
                cLoc("Silent Mutation", "Mutacja cicha", "Stille Mutation", "Mutación silenciosa", "Mutation silencieuse", "מוטציה שקטה"),
                cLoc("Crossing Over", "Crossing-over", "Crossing-over", "Entrecruzamiento", "Enjambement", "שחלוף"),
                cLoc("Replication", "Replikacja", "Replikation", "Replicación", "Réplication", "שכפול")
            ],
            explanation: cLoc("Often creates a premature stop codon and nonfunctional protein.", "Często powoduje przedwczesny kodon stop.", "Führt oft zu einem vorzeitigen Stoppcodon.", "Suele generar un codón de parada prematuro.", "Provoque souvent un codon stop prématuré.", "לרוב יוצרת קודון סיום מוקדם וחלבון לא פעיל.")),

        cSingle("u12", .ultimate, .bloodGenetics, "prompt_cell_single",
            expression: cLoc("Silent Mutation", "Mutacja cicha", "Stille Mutation", "Mutación silenciosa", "Mutation silencieuse", "מוטציה שקטה"),
            prompt: cLoc("A base substitution that does NOT change the encoded amino acid:", "Podstawienie zasady, które NIE zmienia aminokwasu:", "Basenaustausch ohne Änderung der Aminosäure:", "Sustitución que NO cambia el aminoácido:", "Substitution qui NE change PAS l'acide aminé :", "החלפת בסיס שאינה משנה את חומצת האמינו המקודדת:"),
            correct: cLoc("Silent Mutation", "Mutacja cicha", "Stille Mutation", "Mutación silenciosa", "Mutation silencieuse", "מוטציה שקטה"),
            distractors: [
                cLoc("Nonsense Mutation", "Mutacja nonsensowna", "Nonsense-Mutation", "Mutación sin sentido", "Mutation non-sens", "מוטציית פסק"),
                cLoc("Frameshift Mutation", "Mutacja zmiany ramki", "Leserastermutation", "Mutación de marco", "Mutation par décalage", "מוטציית הסטת מסגרת"),
                cLoc("Missense Mutation", "Mutacja zmiany sensu", "Missense-Mutation", "Mutación de sentido erróneo", "Mutation faux-sens", "מוטציית סלף")
            ],
            explanation: cLoc("Possible because the genetic code is degenerate (redundant).", "Możliwe dzięki degeneracji kodu genetycznego.", "Möglich durch die Degeneration des Codes.", "Posible porque el código genético es degenerado.", "Possible car le code génétique est dégénéré.", "אפשרית משום שהקוד הגנטי מנוון (יתיר).")),

        cSingle("u13", .ultimate, .cellProcesses, "prompt_cell_single",
            expression: cAll(ltr("PCR")),
            prompt: cLoc("Which lab technique rapidly makes millions of copies of a DNA region?", "Która technika szybko powiela miliony kopii odcinka DNA?", "Welche Methode vervielfältigt DNA millionenfach?", "¿Qué técnica crea millones de copias de ADN?", "Quelle technique amplifie des millions de copies d'ADN ?", "איזו שיטת מעבדה משכפלת במהירות מיליוני עותקים של DNA?"),
            correct: cAll(ltr("PCR")),
            distractors: [cAll(ltr("ELISA")), cAll(ltr("ATPase")), cAll(ltr("MRI"))],
            explanation: cLoc("Polymerase Chain Reaction cycles denaturation, annealing, extension.", "Reakcja łańcuchowa polimerazy używa termostabilnej polimerazy.", "Die Polymerase-Kettenreaktion nutzt Hitzeschritte.", "La reacción en cadena de la polimerasa usa ciclos térmicos.", "La PCR alterne dénaturation, hybridation et élongation.", "תגובת שרשרת פולימראז (PCR) פועלת במחזורי חום וקור.")),

        cSingle("u14", .ultimate, .bloodGenetics, "prompt_cell_single",
            expression: cAll(ltr("CRISPR-Cas9")),
            prompt: cLoc("Which RNA-guided gene-editing tool cuts target DNA sequences?", "Które narzędzie edycji genów tnie wybrane sekwencje DNA?", "Welches RNA-gesteuerte Werkzeug schneidet Ziel-DNA?", "¿Qué herramienta guiada por ARN edita genes?", "Quel outil guidé par ARN coupe l'ADN ciblé ?", "איזה כלי עריכת גנים מונחה-RNA חותך רצפי DNA ממוקדים?"),
            correct: cAll(ltr("CRISPR-Cas9")),
            distractors: [cAll(ltr("PCR")), cAll(ltr("ATP")), cLoc("Ribosome", "Rybosom", "Ribosom", "Ribosoma", "Ribosome", "ריבוזום")],
            explanation: cLoc("Adapted from a bacterial adaptive immune defense against viruses.", "Pochodzi z bakteryjnego systemu obrony przed wirusami.", "Stammt aus der bakteriellen Virenabwehr.", "Derivado de la inmunidad bacteriana contra virus.", "Issu de l'immunité bactérienne antivirale.", "נגזר ממערכת החיסון של חיידקים נגד נגיפים.")),

        cSingle("u15", .ultimate, .dnaRna, "prompt_cell_single",
            expression: cLoc("Restriction Enzymes", "Enzymy restrykcyjne", "Restriktionsenzyme", "Enzimas de restricción", "Enzymes de restriction", "אנזימי הגבלה"),
            prompt: cLoc("Bacterial \"molecular scissors\" cutting DNA at specific palindromic sites:", "Bakteryjne „nożyczki molekularne” tnące DNA w konkretnych miejscach:", "Bakterielle „Genschere“, die DNA gezielt schneidet:", "\"Tijeras moleculares\" que cortan ADN en sitios específicos:", "« Ciseaux moléculaires » coupant l'ADN à des sites précis :", "\"מספריים מולקולריים\" מחיידקים החותכים DNA באתרים מוגדרים:"),
            correct: cLoc("Restriction Enzymes", "Enzymy restrykcyjne", "Restriktionsenzyme", "Enzimas de restricción", "Enzymes de restriction", "אנזימי הגבלה"),
            distractors: [
                cLoc("DNA Ligase", "Ligaza DNA", "DNA-Ligase", "ADN ligasa", "ADN ligase", "ליגאז DNA"),
                cLoc("Helicase", "Helikaza", "Helikase", "Helicasa", "Hélicase", "הליקאז"),
                cLoc("Amylase", "Amylaza", "Amylase", "Amilasa", "Amylase", "עמילאז")
            ],
            explanation: cLoc("Often leave sticky ends ideal for inserting genes into plasmids.", "Tworzą lepkie końce używane w klonowaniu genów.", "Erzeugen oft klebrige Enden für die Klonierung.", "Suelen dejar extremos cohesivos para clonación.", "Laissent souvent des bouts cohésifs pour le clonage.", "לרוב משאירים קצוות דביקים להחדרת גנים לפלסמידים.")),

        cSingle("u16", .ultimate, .cellProcesses, "prompt_cell_single",
            expression: cLoc("Pluripotent Stem Cells", "Komórki pluripotencjalne", "Pluripotente Stammzellen", "Células madre pluripotentes", "Cellules souches pluripotentes", "תאי גזע פלוריפוטנטיים"),
            prompt: cLoc("Undifferentiated cells able to become almost any body cell type:", "Komórki zdolne przekształcić się w niemal każdy typ komórki ciała:", "Zellen, die fast jeden Körperzelltyp bilden können:", "Células capaces de diferenciarse en casi cualquier tipo celular:", "Cellules pouvant devenir presque tout type cellulaire :", "תאים לא-ממוינים היכולים להפוך לכמעט כל סוג תא בגוף:"),
            correct: cLoc("Pluripotent Stem Cells", "Komórki pluripotencjalne", "Pluripotente Stammzellen", "Células madre pluripotentes", "Cellules souches pluripotentes", "תאי גזע פלוריפוטנטיים"),
            distractors: [
                cLoc("Red Blood Cells", "Erytrocyty", "Rote Blutzellen", "Glóbulos rojos", "Globules rouges", "תאי דם אדומים"),
                cLoc("Neurons", "Neurony", "Neuronen", "Neuronas", "Neurones", "תאי עצב"),
                cLoc("Platelets", "Płytki krwi", "Blutplättchen", "Plaquetas", "Plaquettes", "טסיות דם")
            ],
            explanation: cLoc("Include embryonic stem cells and induced pluripotent stem cells (iPSCs).", "Obejmują komórki embrionalne oraz indukowane (iPSC).", "Dazu zählen embryonale und induzierte Stammzellen (iPSC).", "Incluyen células embrionarias e inducidas (iPSC).", "Incluent cellules embryonnaires et induites (iPSC).", "כוללים תאי גזע עובריים ותאי גזע מושרים (iPSC).")),

        // MARK: - Godlike (16)
        cSingle("g01", .godlike, .dnaRna, "prompt_cell_single",
            expression: cAll(ltr("A = 22% → G = ?")),
            prompt: cLoc("By Chargaff's rule, if double-stranded DNA has \(ltr("A = 22%")), what is G?", "Wg reguły Chargaffa: jeśli w dsDNA \(ltr("A = 22%")), ile wynosi G?", "Nach Chargaff: wenn in dsDNA \(ltr("A = 22%")), wie hoch ist G?", "Según Chargaff, si en ADNbc \(ltr("A = 22%")), ¿cuánto es G?", "Selon Chargaff, si dans l'ADNdb \(ltr("A = 22%")), que vaut G ?", "לפי כלל צ'רגף: אם ב-DNA דו-גדילי \(ltr("A = 22%")), מהו G?"),
            correct: cAll(ltr("28%")),
            distractors: [cAll(ltr("22%")), cAll(ltr("56%")), cAll(ltr("44%"))],
            explanation: cLoc("A=T=22% (44% total); remaining 56% splits equally: G=C=28%.", "A=T=22% (44%); reszta 56% po równo: G=C=28%.", "A=T=22% (44%); übrige 56% geteilt: G=C=28%.", "A=T=22% (44%); el 56% restante da G=C=28%.", "A=T=22% (44%) ; les 56% restants donnent G=C=28%.", "A=T=22% (44%); ה-56% הנותרים מתחלקים שווה: G=C=28%.")),

        cSingle("g02", .godlike, .dnaRna, "prompt_cell_single",
            expression: cAll(ltr("C = 31% → T = ?")),
            prompt: cLoc("By Chargaff's rule, if double-stranded DNA has \(ltr("C = 31%")), what is T?", "Wg reguły Chargaffa: jeśli w dsDNA \(ltr("C = 31%")), ile wynosi T?", "Nach Chargaff: wenn in dsDNA \(ltr("C = 31%")), wie hoch ist T?", "Según Chargaff, si en ADNbc \(ltr("C = 31%")), ¿cuánto es T?", "Selon Chargaff, si dans l'ADNdb \(ltr("C = 31%")), que vaut T ?", "לפי כלל צ'רגף: אם ב-DNA דו-גדילי \(ltr("C = 31%")), מהו T?"),
            correct: cAll(ltr("19%")),
            distractors: [cAll(ltr("31%")), cAll(ltr("38%")), cAll(ltr("62%"))],
            explanation: cLoc("C=G=31% (62% total); remaining 38% splits equally: A=T=19%.", "C=G=31% (62%); reszta 38% po równo: A=T=19%.", "C=G=31% (62%); übrige 38% geteilt: A=T=19%.", "C=G=31% (62%); el 38% restante da A=T=19%.", "C=G=31% (62%) ; les 38% restants donnent A=T=19%.", "C=G=31% (62%); ה-38% הנותרים מתחלקים שווה: A=T=19%.")),

        cSingle("g03", .godlike, .bloodGenetics, "prompt_cell_single",
            expression: cAll(ltr("AaBb × AaBb")),
            prompt: cLoc("Phenotypic ratio for an independent dihybrid cross \(ltr("AaBb × AaBb")): ", "Stosunek fenotypów dla krzyżówki dwuhybrydowej \(ltr("AaBb × AaBb")): ", "Phänotypverhältnis bei dihybrider Kreuzung \(ltr("AaBb × AaBb")): ", "Proporción fenotípica del cruce dihíbrido \(ltr("AaBb × AaBb")): ", "Ratio phénotypique d'un croisement dihybride \(ltr("AaBb × AaBb")) :", "יחס הפנוטיפים בהכלאה דיהיברידית \(ltr("AaBb × AaBb")):"),
            correct: cAll(ltr("9:3:3:1")),
            distractors: [cAll(ltr("3:1")), cAll(ltr("1:2:1")), cAll(ltr("1:1:1:1"))],
            explanation: cLoc("Combination of two independent 3:1 Mendelian ratios.", "Iloczyn dwóch niezależnych stosunków 3:1.", "Kombination zweier unabhängiger 3:1-Verhältnisse.", "Producto de dos proporciones independientes 3:1.", "Combinaison de deux ratios indépendants 3:1.", "מכפלה של שני יחסים מנדליים בלתי תלויים של 3:1.")),

        cSingle("g04", .godlike, .bloodGenetics, "prompt_cell_single",
            expression: cAll(ltr("q² = 0.04 → q = ?")),
            prompt: cLoc("In Hardy-Weinberg equilibrium, if \(ltr("q² = 0.04")), find allele frequency q:", "W równowadze Hardy'ego-Weinberga, jeśli \(ltr("q² = 0.04")), ile wynosi q?", "Im Hardy-Weinberg-Gleichgewicht: bei \(ltr("q² = 0.04")), wie groß ist q?", "En equilibrio Hardy-Weinberg, si \(ltr("q² = 0.04")), halla q:", "À l'équilibre de Hardy-Weinberg, si \(ltr("q² = 0.04")), que vaut q ?", "בשיווי משקל הרדי-ויינברג, אם \(ltr("q² = 0.04")), מהו q?"),
            correct: cAll(ltr("0.2")),
            distractors: [cAll(ltr("0.02")), cAll(ltr("0.4")), cAll(ltr("0.8"))],
            explanation: cLoc("Take the square root of 0.04 → q = 0.2 (so p = 0.8).", "Pierwiastek z 0,04 to q = 0,2 (więc p = 0,8).", "Wurzel aus 0,04 ergibt q = 0,2 (und p = 0,8).", "La raíz cuadrada de 0,04 es q = 0,2 (p = 0,8).", "La racine carrée de 0,04 donne q = 0,2 (p = 0,8).", "שורש ריבועי של 0.04 הוא q = 0.2 (ולכן p = 0.8).")),

        cSingle("g05", .godlike, .dnaRna, "prompt_cell_single",
            expression: cLoc("Telomeres", "Telomery", "Telomere", "Telómeros", "Télomères", "טלומרים"),
            prompt: cLoc("Repetitive protective DNA caps (\(ltr("TTAGGG"))) at chromosome ends:", "Powtarzalne czapeczki DNA (\(ltr("TTAGGG"))) chroniące końce chromosomów:", "Schützende DNA-Endkappen (\(ltr("TTAGGG"))) an Chromosomen:", "Tapas repetitivas de ADN (\(ltr("TTAGGG"))) al final de cromosomas:", "Capuchons répétitifs d'ADN (\(ltr("TTAGGG"))) aux bouts des chromosomes :", "כיפות DNA חוזרות (\(ltr("TTAGGG"))) המגנות על קצות הכרומוזומים:"),
            correct: cLoc("Telomeres", "Telomery", "Telomere", "Telómeros", "Télomères", "טלומרים"),
            distractors: [
                cLoc("Centromeres", "Centromery", "Zentromere", "Centrómeros", "Centromères", "צנטרומרים"),
                cLoc("Introns", "Introny", "Introns", "Intrones", "Introns", "אינטרונים"),
                cLoc("Histones", "Histony", "Histone", "Histonas", "Histones", "היסטונים")
            ],
            explanation: cLoc("Shorten slightly with each somatic division, linked to cell aging.", "Skracają się przy każdym podziale komórki.", "Verkürzen sich mit jeder Zellteilung.", "Se acortan en cada división celular.", "Raccourcissent à chaque division cellulaire.", "מתקצרים בכל חלוקת תא וקשורים להזדקנות התא.")),

        cSingle("g06", .godlike, .dnaRna, "prompt_cell_single",
            expression: cLoc("Telomerase", "Telomeraza", "Telomerase", "Telomerasa", "Télomérase", "טלומראז"),
            prompt: cLoc("Which reverse-transcriptase enzyme rebuilds telomeres in stem cells?", "Który enzym odbudowuje telomery w komórkach macierzystych?", "Welches Enzym verlängert Telomere in Stammzellen?", "¿Qué enzima alarga los telómeros en células madre?", "Quelle enzyme rallonge les télomères des cellules souches ?", "איזה אנזים מאריך את הטלומרים בתאי גזע?"),
            correct: cLoc("Telomerase", "Telomeraza", "Telomerase", "Telomerasa", "Télomérase", "טלומראז"),
            distractors: [
                cLoc("Helicase", "Helikaza", "Helikase", "Helicasa", "Hélicase", "הליקאז"),
                cLoc("DNA Ligase", "Ligaza DNA", "DNA-Ligase", "ADN ligasa", "ADN ligase", "ליגאז DNA"),
                cLoc("Topoisomerase", "Topoizomeraza", "Topoisomerase", "Topoisomerasa", "Topoisomérase", "טופואיזומראז")
            ],
            explanation: cLoc("Active in germ cells, stem cells, and many cancer cells.", "Aktywna w komórkach rozrodczych, macierzystych i nowotworowych.", "Aktiv in Keim-, Stamm- und vielen Krebszellen.", "Activa en células germinales, madre y cancerosas.", "Active dans les cellules germinales, souches et cancéreuses.", "פעיל בתאי מין, בתאי גזע ובתאים סרטניים רבים.")),

        cSingle("g07", .godlike, .bloodGenetics, "prompt_cell_single",
            expression: cAll(ltr("mtDNA")),
            prompt: cLoc("From which parent is human mitochondrial DNA normally inherited?", "Od którego rodzica dziedziczone jest ludzkie mtDNA?", "Von welchem Elternteil stammt die menschliche mtDNA?", "¿De qué progenitor se hereda normalmente el ADN mitocondrial?", "De quel parent hérite-t-on normalement l'ADN mitochondrial ?", "מאיזה הורה מורש בדרך כלל ה-DNA המיטוכונדריאלי באדם?"),
            correct: cLoc("Mother (maternal)", "Matka (matczyne)", "Mutter (mütterlich)", "Madre (materna)", "Mère (maternel)", "אם (אימהית)"),
            distractors: [
                cLoc("Father (paternal)", "Ojciec (ojcowskie)", "Vater (väterlich)", "Padre (paterna)", "Père (paternel)", "אב (אבהית)"),
                cLoc("Equal 50/50", "Po równo 50/50", "Gleich 50/50", "Igual 50/50", "Égal 50/50", "שווה בשווה 50/50"),
                cLoc("Randomly mutated", "Losowo z mutacji", "Zufällig mutiert", "Por mutación", "Aléatoire", "אקראי")
            ],
            explanation: cLoc("The egg provides nearly all cytoplasm and mitochondria to the zygote.", "Komórka jajowa dostarcza mitochondriów zygocie.", "Die Eizelle liefert die Mitochondrien der Zygote.", "El óvulo aporta las mitocondrias al cigoto.", "L'ovule fournit les mitochondries au zygote.", "הביצית מספקת את המיטוכונדריה לזיגוטה.")),

        cMulti("g08", .godlike, .organelles, "prompt_cell_multi",
            expression: cLoc("Endosymbiotic Theory", "Teoria endosymbiozy", "Endosymbiontentheorie", "Teoría endosimbiótica", "Théorie endosymbiotique", "תאוריית האנדוסימביוזה"),
            prompt: cLoc("Select the eukaryotic organelles thought to evolve from ancient bacteria:", "Wybierz organella powstałe prawdopodobnie z dawnych bakterii:", "Wähle Organellen, die von Ur-Bakterien abstammen:", "Selecciona los orgánulos originados de bacterias antiguas:", "Sélectionnez les organites issus de bactéries anciennes :", "בחרו את האברונים שנוצרו ככל הנראה מחיידקים קדומים:"),
            summary: cLoc("Mitochondria, Chloroplasts", "Mitochondria, Chloroplasty", "Mitochondrien, Chloroplasten", "Mitocondrias, Cloroplastos", "Mitochondries, Chloroplastes", "מיטוכונדריה, כלורופלסטים"),
            correct: [
                cLoc("Mitochondria", "Mitochondria", "Mitochondrien", "Mitocondrias", "Mitochondries", "מיטוכונדריה"),
                cLoc("Chloroplasts", "Chloroplasty", "Chloroplasten", "Cloroplastos", "Chloroplastes", "כלורופלסטים")
            ],
            distractors: [
                cLoc("Golgi Apparatus", "Aparat Golgiego", "Golgi-Apparat", "Aparato de Golgi", "Appareil de Golgi", "מערכת גולג'י"),
                cLoc("Lysosomes", "Lizosomy", "Lysosomen", "Lisosomas", "Lysosomes", "ליזוזומים"),
                cLoc("Peroxisomes", "Peroksysomy", "Peroxisomen", "Peroxisomas", "Peroxysomes", "פרוקסיזומים")
            ],
            explanation: cLoc("Both have double membranes, circular DNA, and 70S ribosomes.", "Mają podwójną błonę, koliste DNA i rybosomy 70S.", "Beide besitzen Doppelmembranen, ringförmige DNA und 70S-Ribosomen.", "Ambos tienen doble membrana, ADN circular y ribosomas 70S.", "Les deux ont double membrane, ADN circulaire et ribosomes 70S.", "לשניהם קרום כפול, DNA מעגלי וריבוזומים מסוג 70S.")),

        cSingle("g09", .godlike, .dnaRna, "prompt_cell_single",
            expression: cLoc("DNA Methylation", "Metylacja DNA", "DNA-Methylierung", "Metilación del ADN", "Méthylation de l'ADN", "מתילציה של DNA"),
            prompt: cLoc("Adding methyl groups to promoter CpG islands typically does what?", "Przyłączenie grup metylowych do promotora zwykle:", "Was bewirkt die Methylierung von Promotoren meist?", "¿Qué suele hacer la metilación de un promotor?", "Que fait généralement la méthylation d'un promoteur ?", "מה עושה לרוב הוספת קבוצות מתיל לפרומוטור?"),
            correct: cLoc("Represses transcription", "Hamuje transkrypcję", "Hemmt Transkription", "Reprime la transcripción", "Réprime la transcription", "מדכאת שעתוק"),
            distractors: [
                cLoc("Deletes the gene", "Usuwa gen", "Löscht das Gen", "Elimina el gen", "Supprime le gène", "מוחקת את הגן"),
                cLoc("Triples protein length", "Potraja białko", "Verdreifacht Proteine", "Triplica la proteína", "Triple la protéine", "משלשת את אורך החלבון"),
                cLoc("Causes osmosis", "Wywołuje osmozę", "Löst Osmose aus", "Causa ósmosis", "Provoque l'osmose", "גורמת לאוסמוזה")
            ],
            explanation: cLoc("Epigenetic silencing alters expression without changing DNA sequence.", "Epigenetyka zmienia ekspresję bez zmiany sekwencji DNA.", "Epigenetische Stilllegung verändert die DNA-Sequenz nicht.", "Silenciamiento epigenético sin alterar la secuencia.", "Extinction épigénétique sans changer la séquence.", "השתקה אפיגנטית משנה ביטוי ללא שינוי רצף ה-DNA.")),

        cSingle("g10", .godlike, .bloodGenetics, "prompt_cell_single",
            expression: cLoc("Lac Operon", "Operon laktozowy", "Lac-Operon", "Operón lac", "Opéron lac", "אופרון הלקטוז"),
            prompt: cLoc("Inducible bacterial gene system in E. coli switched ON by lactose:", "Indukowalny system genów u E. coli włączany przez laktozę:", "Induzierbares Gensystem in E. coli, aktiviert durch Laktose:", "Sistema génico inducible en E. coli activado por lactosa:", "Système génique inductible chez E. coli activé par lactose :", "מערכת גנים מושרית בחיידק E. coli המופעלת על ידי לקטוז:"),
            correct: cLoc("lac Operon", "Operon lac", "lac-Operon", "Operón lac", "Opéron lac", "אופרון lac"),
            distractors: [
                cLoc("Krebs Cycle", "Cykl Krebsa", "Citratzyklus", "Ciclo de Krebs", "Cycle de Krebs", "מעגל קרבס"),
                cLoc("Calvin Cycle", "Cykl Calvina", "Calvin-Zyklus", "Ciclo de Calvin", "Cycle de Calvin", "מעגל קלווין"),
                cLoc("Spliceosome", "Spliceosom", "Spleißosom", "Espliceosoma", "Splicéosome", "ספלייסוזום")
            ],
            explanation: cLoc("Allolactose inactivates the lac repressor, allowing transcription.", "Allolaktoza dezaktywuje represor i uruchamia transkrypcję.", "Allolactose inaktiviert den Repressor.", "La alolactosa inactiva el represor.", "L'allolactose inactive le répresseur.", "אולולקטוז משבית את הרפרסור ומאפשר שעתוק.")),

        cSingle("g11", .godlike, .bloodGenetics, "prompt_cell_single",
            expression: cLoc("Trisomy 21", "Trisomia 21", "Trisomie 21", "Trisomía 21", "Trisomie 21", "טריזומיה 21"),
            prompt: cLoc("Having three copies of chromosome 21 causes which condition?", "Trzy kopie chromosomu 21 wywołują:", "Drei Kopien von Chromosom 21 verursachen:", "Tres copias del cromosoma 21 causan:", "Trois copies du chromosome 21 causent :", "שלושה עותקים של כרומוזום 21 גורמים ל:"),
            correct: cLoc("Down Syndrome", "Zespół Downa", "Down-Syndrom", "Síndrome de Down", "Syndrome de Down", "תסמונת דאון"),
            distractors: [
                cLoc("Cystic Fibrosis", "Mukowiscydoza", "Mukoviszidose", "Fibrosis quística", "Mucoviscidose", "סיסטיק פיברוזיס"),
                cLoc("Sickle Cell Disease", "Anemia sierpowata", "Sichelzellanämie", "Anemia falciforme", "Drépanocytose", "אנמיה חרמשית"),
                cLoc("Hemophilia", "Hemofilia", "Hämophilie", "Hemofilia", "Hémophilie", "המופיליה")
            ],
            explanation: cLoc("Results from meiotic nondisjunction leaving 47 total chromosomes.", "Skutek nondysjunkcji w mejozie (47 chromosomów).", "Folge einer Nondisjunktion (47 Chromosomen).", "Por no disyunción meiótica (47 cromosomas).", "Due à une non-disjonction méiotique (47 chromosomes).", "נובע מאי-הפרדה במיוזה (47 כרומוזומים סך הכל).")),

        cSingle("g12", .godlike, .dnaRna, "prompt_cell_single",
            expression: cLoc("Semiconservative", "Semikonserwatywna", "Semikonservativ", "Semiconservativa", "Semi-conservative", "חצי-שמרנית"),
            prompt: cLoc("Each daughter DNA keeps one old strand and one new strand:", "Każda potomna cząsteczka DNA ma 1 starą i 1 nową nić:", "Jede Tochter-DNA hat 1 alten und 1 neuen Strang:", "Cada ADN hijo conserva 1 hebra vieja y 1 nueva:", "Chaque ADN fils garde 1 brin ancien et 1 nouveau :", "כל מולקולת DNA בת שומרת על גדיל ישן אחד וחדש אחד:"),
            correct: cLoc("Semiconservative Replication", "Replikacja semikonserwatywna", "Semikonservative Replikation", "Replicación semiconservativa", "Réplication semi-conservative", "שכפול חצי-שמרני"),
            distractors: [
                cLoc("Conservative Replication", "Replikacja konserwatywna", "Konservative Replikation", "Replicación conservativa", "Réplication conservative", "שכפול שמרני"),
                cLoc("Dispersive Replication", "Replikacja dyspersyjna", "Dispersive Replikation", "Replicación dispersiva", "Réplication dispersive", "שכפול מפוזר"),
                cLoc("Transcription", "Transkrypcja", "Transkription", "Transcripción", "Transcription", "שעתוק")
            ],
            explanation: cLoc("Proven by the classic 1958 Meselson–Stahl experiment.", "Potwierdzone przez eksperyment Meselsona i Stahla (1958).", "Bewiesen durch Meselson und Stahl (1958).", "Demostrado por Meselson y Stahl en 1958.", "Prouvé par Meselson et Stahl en 1958.", "הוכח בניסוי הקלאסי של מסלסון ושטאל בשנת 1958.")),

        cSingle("g13", .godlike, .dnaRna, "prompt_cell_single",
            expression: cLoc("Wobble Pairing", "Parowanie wobble", "Wobble-Paarung", "Apareamiento wobble", "Appariement wobble", "זיווג מתנדנד (Wobble)"),
            prompt: cLoc("Flexible base pairing at which codon position lets one tRNA read several codons?", "Elastyczne parowanie na której pozycji kodonu pozwala tRNA czytać kilka kodonów?", "Flexible Paarung an welcher Codonposition spart tRNA?", "¿En qué posición del codón ocurre el apareamiento wobble?", "À quelle position du codon se produit le wobble ?", "באיזו עמדה בקודון מתקיים זיווג גמיש (Wobble)?"),
            correct: cLoc("3rd position", "3. pozycja", "3. Position", "3.ª posición", "3e position", "עמדה שלישית (3)"),
            distractors: [
                cLoc("1st position", "1. pozycja", "1. Position", "1.ª posición", "1re position", "עמדה ראשונה (1)"),
                cLoc("2nd position", "2. pozycja", "2. Position", "2.ª posición", "2e position", "עמדה שנייה (2)"),
                cLoc("Promoter", "Promotor", "Promotor", "Promotor", "Promoteur", "פרומוטור")
            ],
            explanation: cLoc("Explains why fewer than 61 tRNAs translate all sense codons.", "Tłumaczy, czemu wystarczy mniej niż 61 typów tRNA.", "Erklärt, warum weniger als 61 tRNAs genügen.", "Explica por qué bastan menos de 61 ARNt.", "Explique pourquoi moins de 61 ARNt suffisent.", "מסביר מדוע דרושים פחות מ-61 סוגי tRNA.")),

        cSingle("g14", .godlike, .cellProcesses, "prompt_cell_single",
            expression: cLoc("Apoptosis", "Apoptoza", "Apoptose", "Apoptosis", "Apoptose", "אפופטוזיס"),
            prompt: cLoc("Clean, programmed cell death without triggering inflammation:", "Programowana śmierć komórki bez wywoływania stanu zapalnego:", "Programmierter Zelltod ohne Entzündung:", "Muerte celular programada sin inflamación:", "Mort cellulaire programmée sans inflammation :", "מוות תאי מתוכנת ומסודר ללא דלקת:"),
            correct: cLoc("Apoptosis", "Apoptoza", "Apoptose", "Apoptosis", "Apoptose", "אפופטוזיס"),
            distractors: [
                cLoc("Necrosis", "Nekroza", "Nekrose", "Necrosis", "Nécrose", "נמק (נקרוזיס)"),
                cLoc("Lysis", "Liza", "Lyse", "Lisis", "Lyse", "ליזה"),
                cLoc("Mitosis", "Mitoza", "Mitose", "Mitosis", "Mitose", "מיטוזה")
            ],
            explanation: cLoc("Sculpts fingers in embryos and removes damaged cells via caspases.", "Usuwa uszkodzone komórki z udziałem kaspaz.", "Wird durch Caspasen sauber gesteuert.", "Mediador principal: enzimas caspasas.", "Régulée proprement par les caspases.", "מופעל באמצעות קספאזות להסרת תאים פגומים.")),

        cSingle("g15", .godlike, .cellProcesses, "prompt_cell_single",
            expression: cLoc("Autophagy", "Autofagia", "Autophagie", "Autofagia", "Autophagie", "אוטופאגיה"),
            prompt: cLoc("Process where a cell digests and recycles its own damaged organelles:", "Proces trawienia i recyklingu własnych uszkodzonych organelli:", "Selbstverdauung beschädigter Organellen in der Zelle:", "Reciclaje celular de sus propios orgánulos dañados:", "Recyclage par la cellule de ses organites abîmés :", "תהליך בו התא מעכל וממחזר את האברונים הפגומים שלו:"),
            correct: cLoc("Autophagy", "Autofagia", "Autophagie", "Autofagia", "Autophagie", "אוטופאגיה"),
            distractors: [
                cLoc("Apoptosis", "Apoptoza", "Apoptose", "Apoptosis", "Apoptose", "אפופטוזיס"),
                cLoc("Exocytosis", "Egzocytoza", "Exozytose", "Exocitosis", "Exocytose", "אקסוציטוזה"),
                cLoc("Pinocytosis", "Pinocytoza", "Pinozytose", "Pinocitosis", "Pinocytose", "פינוציטוזה")
            ],
            explanation: cLoc("Autophagosomes fuse with lysosomes to recover building blocks.", "Autofagosomy łączą się z lizosomami w celu odzysku składników.", "Autophagosomen verschmelzen mit Lysosomen.", "Los autofagosomas se fusionan con lisosomas.", "Les autophagosomes fusionnent avec les lysosomes.", "אוטופגוזומים מתאחים עם ליזוזומים למיחזור אבני בניין.")),

        cSingle("g16", .godlike, .cellProcesses, "prompt_cell_single",
            expression: cAll(ltr("Na⁺/K⁺ Pump")),
            prompt: cLoc("Per 1 ATP hydrolyzed, the \(ltr("Na⁺/K⁺")) pump transports:", "Na 1 zużyte ATP pompa \(ltr("Na⁺/K⁺")) transportuje:", "Pro 1 ATP bewegt die \(ltr("Na⁺/K⁺"))-Pumpe:", "Por cada ATP, la bomba \(ltr("Na⁺/K⁺")) mueve:", "Par ATP hydrolysé, la pompe \(ltr("Na⁺/K⁺")) déplace :", "לכל מולקולת ATP, משאבת \(ltr("Na⁺/K⁺")) מעבירה:"),
            correct: cLoc("\(ltr("3 Na⁺")) out, \(ltr("2 K⁺")) in", "\(ltr("3 Na⁺")) na zewnątrz, \(ltr("2 K⁺")) do środka", "\(ltr("3 Na⁺")) raus, \(ltr("2 K⁺")) rein", "\(ltr("3 Na⁺")) fuera, \(ltr("2 K⁺")) dentro", "\(ltr("3 Na⁺")) dehors, \(ltr("2 K⁺")) dedans", "\(ltr("3 Na⁺")) החוצה, \(ltr("2 K⁺")) פנימה"),
            distractors: [
                cLoc("\(ltr("2 Na⁺")) out, \(ltr("3 K⁺")) in", "\(ltr("2 Na⁺")) na zewnątrz, \(ltr("3 K⁺")) do środka", "\(ltr("2 Na⁺")) raus, \(ltr("3 K⁺")) rein", "\(ltr("2 Na⁺")) fuera, \(ltr("3 K⁺")) dentro", "\(ltr("2 Na⁺")) dehors, \(ltr("3 K⁺")) dedans", "\(ltr("2 Na⁺")) החוצה, \(ltr("3 K⁺")) פנימה"),
                cLoc("\(ltr("3 Na⁺")) in, \(ltr("2 K⁺")) out", "\(ltr("3 Na⁺")) do środka, \(ltr("2 K⁺")) na zewnątrz", "\(ltr("3 Na⁺")) rein, \(ltr("2 K⁺")) raus", "\(ltr("3 Na⁺")) dentro, \(ltr("2 K⁺")) fuera", "\(ltr("3 Na⁺")) dedans, \(ltr("2 K⁺")) dehors", "\(ltr("3 Na⁺")) פנימה, \(ltr("2 K⁺")) החוצה"),
                cLoc("\(ltr("1 Na⁺")) out, \(ltr("1 K⁺")) in", "\(ltr("1 Na⁺")) na zewnątrz, \(ltr("1 K⁺")) do środka", "\(ltr("1 Na⁺")) raus, \(ltr("1 K⁺")) rein", "\(ltr("1 Na⁺")) fuera, \(ltr("1 K⁺")) dentro", "\(ltr("1 Na⁺")) dehors, \(ltr("1 K⁺")) dedans", "\(ltr("1 Na⁺")) החוצה, \(ltr("1 K⁺")) פנימה")
            ],
            explanation: cLoc("Creates a negative resting membrane potential inside neurons.", "Utrzymuje ujemny potencjał spoczynkowy błony neuronu.", "Hält das negative Ruhepotential in Nervenzellen.", "Mantiene el potencial de reposo negativo.", "Maintient le potentiel de repos négatif.", "יוצרת מתח מנוחה שלילי בתוך תאי העצב."))
    ]

    // MARK: - 53. Cell Biology & Genetics Generator

    func generateCellGenetics(level: GameLevel, maxTime: Double) -> Question {
        let pool = cellGeneticsPool(for: level)
        let item = pool.randomElement() ?? Self.cellGeneticsStorage[0]
        return makeCellGeneticsQuestion(from: item, maxTime: maxTime)
    }

    func makeCellGeneticsQuestion(from item: CellGeneticsItem, maxTime: Double) -> Question {
        let lang = currentPreferredLanguageCode()
        let promptText = item.prompts[lang] ?? item.prompts["en"] ?? localizedCellExpression(for: item)
        let subtext = NSLocalizedString(item.subtextKey, comment: "Cell biology & genetics prompt")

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
