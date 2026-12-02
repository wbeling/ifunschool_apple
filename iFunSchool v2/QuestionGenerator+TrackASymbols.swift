import Foundation

// MARK: - Track A (SF Symbol Visual Games: A7 Geometry, A10 Astronomy)

struct GeometryItem {
    let key: String
    let expression: String
    let questionText: [String: String]
    let subtextKey: String
    let symbolName: String?
    let symbolColorName: String?
    let answer: String
    let localizedAnswers: [String: String]?
    let distractors: [String]
    let distractorGroup: String
    let level: GameLevel
}

struct AstronomyItem {
    let key: String
    let expression: String
    let questionText: [String: String]
    let subtextKey: String
    let symbolName: String?
    let symbolColorName: String?
    let answer: [String: String]
    let distractorGroup: String
    let level: GameLevel
}

extension QuestionGenerator {

    fileprivate func ltr(_ s: String) -> String {
        "\u{2066}\(s)\u{2069}"
    }

    // MARK: - 28. Geometry: Angles, Shapes & Trig (A7 — iOS 15.6+ Compatible SF Symbols)

    static let verifiedIOS15GeometrySymbols: Set<String> = [
        "triangle.fill", "square.fill", "rectangle.fill", "pentagon.fill",
        "hexagon.fill", "octagon.fill", "diamond.fill", "rhombus.fill",
        "oval.fill", "circle.fill", "capsule.fill", "cube.fill",
        "cylinder.fill", "cone.fill", "pyramid.fill"
    ]

    var allGeometryItems: [GeometryItem] {
        Self.geometryItemsStorage
    }

    private static let geometryItemsStorage: [GeometryItem] = [
        // Beginner (18): 10 2D Shapes (SF Symbols), 3 Polygon Sides (SF Symbols), 5 Angle Types
        GeometryItem(
            key: "geo_b_0",
            expression: "△",
            questionText: ["en": "Triangle"],
            subtextKey: "prompt_geometry_shape",
            symbolName: "triangle.fill",
            symbolColorName: "BLUE",
            answer: "Triangle",
            localizedAnswers: ["en": "Triangle", "pl": "Trójkąt", "de": "Dreieck", "es": "Triángulo", "fr": "Triangle", "he": "משולש"],
            distractors: [],
            distractorGroup: "shape2d",
            level: .beginner
        ),
        GeometryItem(
            key: "geo_b_1",
            expression: "□",
            questionText: ["en": "Square"],
            subtextKey: "prompt_geometry_shape",
            symbolName: "square.fill",
            symbolColorName: "BLUE",
            answer: "Square",
            localizedAnswers: ["en": "Square", "pl": "Kwadrat", "de": "Quadrat", "es": "Cuadrado", "fr": "Carré", "he": "ריבוע"],
            distractors: [],
            distractorGroup: "shape2d",
            level: .beginner
        ),
        GeometryItem(
            key: "geo_b_2",
            expression: "▭",
            questionText: ["en": "Rectangle"],
            subtextKey: "prompt_geometry_shape",
            symbolName: "rectangle.fill",
            symbolColorName: "TEAL",
            answer: "Rectangle",
            localizedAnswers: ["en": "Rectangle", "pl": "Prostokąt", "de": "Rechteck", "es": "Rectángulo", "fr": "Rectangle", "he": "מלבן"],
            distractors: [],
            distractorGroup: "shape2d",
            level: .beginner
        ),
        GeometryItem(
            key: "geo_b_3",
            expression: "⬟",
            questionText: ["en": "Pentagon"],
            subtextKey: "prompt_geometry_shape",
            symbolName: "pentagon.fill",
            symbolColorName: "PURPLE",
            answer: "Pentagon",
            localizedAnswers: ["en": "Pentagon", "pl": "Pięciokąt", "de": "Fünfeck", "es": "Pentágono", "fr": "Pentagone", "he": "מחומש"],
            distractors: [],
            distractorGroup: "shape2d",
            level: .beginner
        ),
        GeometryItem(
            key: "geo_b_4",
            expression: "⬢",
            questionText: ["en": "Hexagon"],
            subtextKey: "prompt_geometry_shape",
            symbolName: "hexagon.fill",
            symbolColorName: "ORANGE",
            answer: "Hexagon",
            localizedAnswers: ["en": "Hexagon", "pl": "Sześciokąt", "de": "Sechseck", "es": "Hexágono", "fr": "Hexagone", "he": "משושה"],
            distractors: [],
            distractorGroup: "shape2d",
            level: .beginner
        ),
        GeometryItem(
            key: "geo_b_5",
            expression: "⯃",
            questionText: ["en": "Octagon"],
            subtextKey: "prompt_geometry_shape",
            symbolName: "octagon.fill",
            symbolColorName: "RED",
            answer: "Octagon",
            localizedAnswers: ["en": "Octagon", "pl": "Ośmiokąt", "de": "Achteck", "es": "Octágono", "fr": "Octogone", "he": "מתומן"],
            distractors: [],
            distractorGroup: "shape2d",
            level: .beginner
        ),
        GeometryItem(
            key: "geo_b_6",
            expression: "◇",
            questionText: ["en": "Diamond"],
            subtextKey: "prompt_geometry_shape",
            symbolName: "diamond.fill",
            symbolColorName: "CYAN",
            answer: "Diamond / Kite",
            localizedAnswers: ["en": "Diamond / Kite", "pl": "Deltoid / Romb", "de": "Raute / Drachen", "es": "Rombo / Diamante", "fr": "Losange", "he": "מעוין"],
            distractors: [],
            distractorGroup: "shape2d",
            level: .beginner
        ),
        GeometryItem(
            key: "geo_b_7",
            expression: "◊",
            questionText: ["en": "Rhombus"],
            subtextKey: "prompt_geometry_shape",
            symbolName: "rhombus.fill",
            symbolColorName: "INDIGO",
            answer: "Rhombus",
            localizedAnswers: ["en": "Rhombus", "pl": "Romb", "de": "Rhombus", "es": "Rombo", "fr": "Losange incliné", "he": "מעוין משופע"],
            distractors: [],
            distractorGroup: "shape2d",
            level: .beginner
        ),
        GeometryItem(
            key: "geo_b_8",
            expression: "⬭",
            questionText: ["en": "Oval"],
            subtextKey: "prompt_geometry_shape",
            symbolName: "oval.fill",
            symbolColorName: "GREEN",
            answer: "Oval / Ellipse",
            localizedAnswers: ["en": "Oval / Ellipse", "pl": "Elipsa / Owal", "de": "Oval / Ellipse", "es": "Óvalo / Elipse", "fr": "Ovale / Ellipse", "he": "אליפסה"],
            distractors: [],
            distractorGroup: "shape2d",
            level: .beginner
        ),
        GeometryItem(
            key: "geo_b_9",
            expression: "●",
            questionText: ["en": "Circle"],
            subtextKey: "prompt_geometry_shape",
            symbolName: "circle.fill",
            symbolColorName: "BLUE",
            answer: "Circle",
            localizedAnswers: ["en": "Circle", "pl": "Koło", "de": "Kreis", "es": "Círculo", "fr": "Cercle", "he": "עיגול"],
            distractors: [],
            distractorGroup: "shape2d",
            level: .beginner
        ),
        GeometryItem(
            key: "geo_b_10",
            expression: "⬟ → 5",
            questionText: ["en": "Pentagon sides"],
            subtextKey: "prompt_geometry_sides",
            symbolName: "pentagon.fill",
            symbolColorName: "PURPLE",
            answer: "5",
            localizedAnswers: nil,
            distractors: ["3", "4", "6", "8"],
            distractorGroup: "sides",
            level: .beginner
        ),
        GeometryItem(
            key: "geo_b_11",
            expression: "⬢ → 6",
            questionText: ["en": "Hexagon sides"],
            subtextKey: "prompt_geometry_sides",
            symbolName: "hexagon.fill",
            symbolColorName: "ORANGE",
            answer: "6",
            localizedAnswers: nil,
            distractors: ["4", "5", "7", "8"],
            distractorGroup: "sides",
            level: .beginner
        ),
        GeometryItem(
            key: "geo_b_12",
            expression: "⯃ → 8",
            questionText: ["en": "Octagon sides"],
            subtextKey: "prompt_geometry_sides",
            symbolName: "octagon.fill",
            symbolColorName: "RED",
            answer: "8",
            localizedAnswers: nil,
            distractors: ["5", "6", "7", "10"],
            distractorGroup: "sides",
            level: .beginner
        ),
        GeometryItem(
            key: "geo_b_13",
            expression: "45°",
            questionText: ["en": "45°"],
            subtextKey: "prompt_geometry_angle_type",
            symbolName: nil,
            symbolColorName: nil,
            answer: "Acute angle",
            localizedAnswers: ["en": "Acute angle", "pl": "Kąt ostry", "de": "Spitzer Winkel", "es": "Ángulo agudo", "fr": "Angle aigu", "he": "זווית חדה"],
            distractors: [],
            distractorGroup: "angle_type",
            level: .beginner
        ),
        GeometryItem(
            key: "geo_b_14",
            expression: "90°",
            questionText: ["en": "90°"],
            subtextKey: "prompt_geometry_angle_type",
            symbolName: nil,
            symbolColorName: nil,
            answer: "Right angle",
            localizedAnswers: ["en": "Right angle", "pl": "Kąt prosty", "de": "Rechter Winkel", "es": "Ángulo recto", "fr": "Angle droit", "he": "זווית ישרה"],
            distractors: [],
            distractorGroup: "angle_type",
            level: .beginner
        ),
        GeometryItem(
            key: "geo_b_15",
            expression: "135°",
            questionText: ["en": "135°"],
            subtextKey: "prompt_geometry_angle_type",
            symbolName: nil,
            symbolColorName: nil,
            answer: "Obtuse angle",
            localizedAnswers: ["en": "Obtuse angle", "pl": "Kąt rozwarty", "de": "Stumpfer Winkel", "es": "Ángulo obtuso", "fr": "Angle obtus", "he": "זווית קהה"],
            distractors: [],
            distractorGroup: "angle_type",
            level: .beginner
        ),
        GeometryItem(
            key: "geo_b_16",
            expression: "180°",
            questionText: ["en": "180°"],
            subtextKey: "prompt_geometry_angle_type",
            symbolName: nil,
            symbolColorName: nil,
            answer: "Straight angle",
            localizedAnswers: ["en": "Straight angle", "pl": "Kąt półpełny", "de": "Gestreckter Winkel", "es": "Ángulo llano", "fr": "Angle plat", "he": "זווית שטוחה"],
            distractors: [],
            distractorGroup: "angle_type",
            level: .beginner
        ),
        GeometryItem(
            key: "geo_b_17",
            expression: "360°",
            questionText: ["en": "360°"],
            subtextKey: "prompt_geometry_angle_type",
            symbolName: nil,
            symbolColorName: nil,
            answer: "Full angle",
            localizedAnswers: ["en": "Full angle", "pl": "Kąt pełny", "de": "Vollwinkel", "es": "Ángulo completo", "fr": "Angle plein", "he": "זווית שלמה"],
            distractors: [],
            distractorGroup: "angle_type",
            level: .beginner
        ),

        // Easy (18): Missing Angles (Triangles, Straight Lines, Right Angles, Quadrilaterals)
        GeometryItem(key: "geo_e_0", expression: "△ 60°, 60°, ?", questionText: ["en": "\u{2066}60° + 60° + ? = 180°\u{2069}"], subtextKey: "prompt_geometry_missing_angle", symbolName: nil, symbolColorName: nil, answer: "60°", localizedAnswers: nil, distractors: ["30°", "90°", "45°", "120°"], distractorGroup: "numeric", level: .easy),
        GeometryItem(key: "geo_e_1", expression: "△ 90°, 45°, ?", questionText: ["en": "\u{2066}90° + 45° + ? = 180°\u{2069}"], subtextKey: "prompt_geometry_missing_angle", symbolName: nil, symbolColorName: nil, answer: "45°", localizedAnswers: nil, distractors: ["35°", "55°", "60°", "90°"], distractorGroup: "numeric", level: .easy),
        GeometryItem(key: "geo_e_2", expression: "△ 90°, 30°, ?", questionText: ["en": "\u{2066}90° + 30° + ? = 180°\u{2069}"], subtextKey: "prompt_geometry_missing_angle", symbolName: nil, symbolColorName: nil, answer: "60°", localizedAnswers: nil, distractors: ["30°", "45°", "50°", "70°"], distractorGroup: "numeric", level: .easy),
        GeometryItem(key: "geo_e_3", expression: "△ 70°, 50°, ?", questionText: ["en": "\u{2066}70° + 50° + ? = 180°\u{2069}"], subtextKey: "prompt_geometry_missing_angle", symbolName: nil, symbolColorName: nil, answer: "60°", localizedAnswers: nil, distractors: ["40°", "50°", "70°", "80°"], distractorGroup: "numeric", level: .easy),
        GeometryItem(key: "geo_e_4", expression: "△ 80°, 35°, ?", questionText: ["en": "\u{2066}80° + 35° + ? = 180°\u{2069}"], subtextKey: "prompt_geometry_missing_angle", symbolName: nil, symbolColorName: nil, answer: "65°", localizedAnswers: nil, distractors: ["55°", "75°", "45°", "60°"], distractorGroup: "numeric", level: .easy),
        GeometryItem(key: "geo_e_5", expression: "△ 100°, 42°, ?", questionText: ["en": "\u{2066}100° + 42° + ? = 180°\u{2069}"], subtextKey: "prompt_geometry_missing_angle", symbolName: nil, symbolColorName: nil, answer: "38°", localizedAnswers: nil, distractors: ["42°", "48°", "28°", "58°"], distractorGroup: "numeric", level: .easy),
        GeometryItem(key: "geo_e_6", expression: "△ 55°, 55°, ?", questionText: ["en": "\u{2066}55° + 55° + ? = 180°\u{2069}"], subtextKey: "prompt_geometry_missing_angle", symbolName: nil, symbolColorName: nil, answer: "70°", localizedAnswers: nil, distractors: ["55°", "60°", "80°", "65°"], distractorGroup: "numeric", level: .easy),
        GeometryItem(key: "geo_e_7", expression: "△ 110°, 25°, ?", questionText: ["en": "\u{2066}110° + 25° + ? = 180°\u{2069}"], subtextKey: "prompt_geometry_missing_angle", symbolName: nil, symbolColorName: nil, answer: "45°", localizedAnswers: nil, distractors: ["35°", "55°", "65°", "25°"], distractorGroup: "numeric", level: .easy),
        GeometryItem(key: "geo_e_8", expression: "180° - 115°", questionText: ["en": "\u{2066}115° + ? = 180°\u{2069}"], subtextKey: "prompt_geometry_missing_angle", symbolName: nil, symbolColorName: nil, answer: "65°", localizedAnswers: nil, distractors: ["55°", "75°", "85°", "45°"], distractorGroup: "numeric", level: .easy),
        GeometryItem(key: "geo_e_9", expression: "180° - 48°", questionText: ["en": "\u{2066}48° + ? = 180°\u{2069}"], subtextKey: "prompt_geometry_missing_angle", symbolName: nil, symbolColorName: nil, answer: "132°", localizedAnswers: nil, distractors: ["122°", "142°", "42°", "138°"], distractorGroup: "numeric", level: .easy),
        GeometryItem(key: "geo_e_10", expression: "180° - 73°", questionText: ["en": "\u{2066}73° + ? = 180°\u{2069}"], subtextKey: "prompt_geometry_missing_angle", symbolName: nil, symbolColorName: nil, answer: "107°", localizedAnswers: nil, distractors: ["97°", "117°", "17°", "113°"], distractorGroup: "numeric", level: .easy),
        GeometryItem(key: "geo_e_11", expression: "90° - 28°", questionText: ["en": "\u{2066}28° + ? = 90°\u{2069}"], subtextKey: "prompt_geometry_missing_angle", symbolName: nil, symbolColorName: nil, answer: "62°", localizedAnswers: nil, distractors: ["52°", "72°", "68°", "152°"], distractorGroup: "numeric", level: .easy),
        GeometryItem(key: "geo_e_12", expression: "90° - 37°", questionText: ["en": "\u{2066}37° + ? = 90°\u{2069}"], subtextKey: "prompt_geometry_missing_angle", symbolName: nil, symbolColorName: nil, answer: "53°", localizedAnswers: nil, distractors: ["43°", "63°", "57°", "143°"], distractorGroup: "numeric", level: .easy),
        GeometryItem(key: "geo_e_13", expression: "90° - 64°", questionText: ["en": "\u{2066}64° + ? = 90°\u{2069}"], subtextKey: "prompt_geometry_missing_angle", symbolName: nil, symbolColorName: nil, answer: "26°", localizedAnswers: nil, distractors: ["36°", "16°", "34°", "116°"], distractorGroup: "numeric", level: .easy),
        GeometryItem(key: "geo_e_14", expression: "□ 90, 90, 110, ?", questionText: ["en": "\u{2066}90° + 90° + 110° + ? = 360°\u{2069}"], subtextKey: "prompt_geometry_missing_angle", symbolName: nil, symbolColorName: nil, answer: "70°", localizedAnswers: nil, distractors: ["60°", "80°", "90°", "110°"], distractorGroup: "numeric", level: .easy),
        GeometryItem(key: "geo_e_15", expression: "□ 80, 100, 80, ?", questionText: ["en": "\u{2066}80° + 100° + 80° + ? = 360°\u{2069}"], subtextKey: "prompt_geometry_missing_angle", symbolName: nil, symbolColorName: nil, answer: "100°", localizedAnswers: nil, distractors: ["80°", "90°", "110°", "120°"], distractorGroup: "numeric", level: .easy),
        GeometryItem(key: "geo_e_16", expression: "△ sum", questionText: ["en": "\u{2066}α + β + γ (△) = ?\u{2069}"], subtextKey: "prompt_geometry_missing_angle", symbolName: nil, symbolColorName: nil, answer: "180°", localizedAnswers: nil, distractors: ["90°", "270°", "360°", "120°"], distractorGroup: "numeric", level: .easy),
        GeometryItem(key: "geo_e_17", expression: "□ sum", questionText: ["en": "\u{2066}α + β + γ + δ (□) = ?\u{2069}"], subtextKey: "prompt_geometry_missing_angle", symbolName: nil, symbolColorName: nil, answer: "360°", localizedAnswers: nil, distractors: ["180°", "270°", "540°", "400°"], distractorGroup: "numeric", level: .easy),

        // Medium (18): Perimeter & Area
        GeometryItem(key: "geo_m_0", expression: "□ a=7 → P", questionText: ["en": "\u{2066}□ a = 7 → P = ?\u{2069}"], subtextKey: "prompt_geometry_area_perim", symbolName: nil, symbolColorName: nil, answer: "28", localizedAnswers: nil, distractors: ["14", "49", "21", "32"], distractorGroup: "numeric", level: .medium),
        GeometryItem(key: "geo_m_1", expression: "□ a=9 → A", questionText: ["en": "\u{2066}□ a = 9 → A = ?\u{2069}"], subtextKey: "prompt_geometry_area_perim", symbolName: nil, symbolColorName: nil, answer: "81", localizedAnswers: nil, distractors: ["36", "18", "72", "90"], distractorGroup: "numeric", level: .medium),
        GeometryItem(key: "geo_m_2", expression: "□ P=48 → a", questionText: ["en": "\u{2066}□ P = 48 → a = ?\u{2069}"], subtextKey: "prompt_geometry_area_perim", symbolName: nil, symbolColorName: nil, answer: "12", localizedAnswers: nil, distractors: ["24", "8", "16", "6"], distractorGroup: "numeric", level: .medium),
        GeometryItem(key: "geo_m_3", expression: "□ A=64 → a", questionText: ["en": "\u{2066}□ A = 64 → a = ?\u{2069}"], subtextKey: "prompt_geometry_area_perim", symbolName: nil, symbolColorName: nil, answer: "8", localizedAnswers: nil, distractors: ["16", "32", "6", "12"], distractorGroup: "numeric", level: .medium),
        GeometryItem(key: "geo_m_4", expression: "▭ 9×4 → A", questionText: ["en": "\u{2066}▭ a = 9, b = 4 → A = ?\u{2069}"], subtextKey: "prompt_geometry_area_perim", symbolName: nil, symbolColorName: nil, answer: "36", localizedAnswers: nil, distractors: ["26", "13", "18", "40"], distractorGroup: "numeric", level: .medium),
        GeometryItem(key: "geo_m_5", expression: "▭ 8,5 → P", questionText: ["en": "\u{2066}▭ a = 8, b = 5 → P = ?\u{2069}"], subtextKey: "prompt_geometry_area_perim", symbolName: nil, symbolColorName: nil, answer: "26", localizedAnswers: nil, distractors: ["13", "40", "24", "30"], distractorGroup: "numeric", level: .medium),
        GeometryItem(key: "geo_m_6", expression: "▭ 12×7 → A", questionText: ["en": "\u{2066}▭ a = 12, b = 7 → A = ?\u{2069}"], subtextKey: "prompt_geometry_area_perim", symbolName: nil, symbolColorName: nil, answer: "84", localizedAnswers: nil, distractors: ["38", "74", "96", "42"], distractorGroup: "numeric", level: .medium),
        GeometryItem(key: "geo_m_7", expression: "▭ 15,6 → P", questionText: ["en": "\u{2066}▭ a = 15, b = 6 → P = ?\u{2069}"], subtextKey: "prompt_geometry_area_perim", symbolName: nil, symbolColorName: nil, answer: "42", localizedAnswers: nil, distractors: ["21", "90", "36", "48"], distractorGroup: "numeric", level: .medium),
        GeometryItem(key: "geo_m_8", expression: "△ b=10,h=6 → A", questionText: ["en": "\u{2066}△ a = 10, h = 6 → A = ?\u{2069}"], subtextKey: "prompt_geometry_area_perim", symbolName: nil, symbolColorName: nil, answer: "30", localizedAnswers: nil, distractors: ["60", "16", "20", "15"], distractorGroup: "numeric", level: .medium),
        GeometryItem(key: "geo_m_9", expression: "△ b=8,h=7 → A", questionText: ["en": "\u{2066}△ a = 8, h = 7 → A = ?\u{2069}"], subtextKey: "prompt_geometry_area_perim", symbolName: nil, symbolColorName: nil, answer: "28", localizedAnswers: nil, distractors: ["56", "15", "24", "32"], distractorGroup: "numeric", level: .medium),
        GeometryItem(key: "geo_m_10", expression: "△ b=12,h=5 → A", questionText: ["en": "\u{2066}△ a = 12, h = 5 → A = ?\u{2069}"], subtextKey: "prompt_geometry_area_perim", symbolName: nil, symbolColorName: nil, answer: "30", localizedAnswers: nil, distractors: ["60", "17", "25", "36"], distractorGroup: "numeric", level: .medium),
        GeometryItem(key: "geo_m_11", expression: "△ 5,6,7 → P", questionText: ["en": "\u{2066}△ 5, 6, 7 → P = ?\u{2069}"], subtextKey: "prompt_geometry_area_perim", symbolName: nil, symbolColorName: nil, answer: "18", localizedAnswers: nil, distractors: ["15", "21", "30", "36"], distractorGroup: "numeric", level: .medium),
        GeometryItem(key: "geo_m_12", expression: "▱ a=11,h=4 → A", questionText: ["en": "\u{2066}▱ a = 11, h = 4 → A = ?\u{2069}"], subtextKey: "prompt_geometry_area_perim", symbolName: nil, symbolColorName: nil, answer: "44", localizedAnswers: nil, distractors: ["22", "30", "15", "88"], distractorGroup: "numeric", level: .medium),
        GeometryItem(key: "geo_m_13", expression: "◇ d₁=8,d₂=6 → A", questionText: ["en": "\u{2066}◇ d₁ = 8, d₂ = 6 → A = ?\u{2069}"], subtextKey: "prompt_geometry_area_perim", symbolName: nil, symbolColorName: nil, answer: "24", localizedAnswers: nil, distractors: ["48", "14", "28", "12"], distractorGroup: "numeric", level: .medium),
        GeometryItem(key: "geo_m_14", expression: "◇ d₁=10,d₂=7 → A", questionText: ["en": "\u{2066}◇ d₁ = 10, d₂ = 7 → A = ?\u{2069}"], subtextKey: "prompt_geometry_area_perim", symbolName: nil, symbolColorName: nil, answer: "35", localizedAnswers: nil, distractors: ["70", "17", "30", "40"], distractorGroup: "numeric", level: .medium),
        GeometryItem(key: "geo_m_15", expression: "⏢ 6,10,h=4 → A", questionText: ["en": "\u{2066}⏢ a = 6, b = 10, h = 4 → A = ?\u{2069}"], subtextKey: "prompt_geometry_area_perim", symbolName: nil, symbolColorName: nil, answer: "32", localizedAnswers: nil, distractors: ["64", "16", "24", "40"], distractorGroup: "numeric", level: .medium),
        GeometryItem(key: "geo_m_16", expression: "⏢ 5,9,h=6 → A", questionText: ["en": "\u{2066}⏢ a = 5, b = 9, h = 6 → A = ?\u{2069}"], subtextKey: "prompt_geometry_area_perim", symbolName: nil, symbolColorName: nil, answer: "42", localizedAnswers: nil, distractors: ["84", "21", "27", "45"], distractorGroup: "numeric", level: .medium),
        GeometryItem(key: "geo_m_17", expression: "⬢ a=5 → P", questionText: ["en": "\u{2066}⬢ a = 5 → P = ?\u{2069}"], subtextKey: "prompt_geometry_area_perim", symbolName: nil, symbolColorName: nil, answer: "30", localizedAnswers: nil, distractors: ["25", "35", "40", "15"], distractorGroup: "numeric", level: .medium),

        // Hard (18): Circle Formulas & Pythagorean Triples
        GeometryItem(key: "geo_h_0", expression: "C (circle) =", questionText: ["en": "\u{2066}C = ? (●, r)\u{2069}"], subtextKey: "prompt_geometry_circle_pyth", symbolName: nil, symbolColorName: nil, answer: "2πr", localizedAnswers: nil, distractors: ["πr²", "πr", "4πr²", "2πr²"], distractorGroup: "formula", level: .hard),
        GeometryItem(key: "geo_h_1", expression: "A (circle) =", questionText: ["en": "\u{2066}A = ? (●, r)\u{2069}"], subtextKey: "prompt_geometry_circle_pyth", symbolName: nil, symbolColorName: nil, answer: "πr²", localizedAnswers: nil, distractors: ["2πr", "πd", "2πr²", "4πr²"], distractorGroup: "formula", level: .hard),
        GeometryItem(key: "geo_h_2", expression: "r=5 → A", questionText: ["en": "\u{2066}● r = 5 → A = ?\u{2069}"], subtextKey: "prompt_geometry_circle_pyth", symbolName: nil, symbolColorName: nil, answer: "25π", localizedAnswers: nil, distractors: ["10π", "5π", "50π", "15π"], distractorGroup: "formula", level: .hard),
        GeometryItem(key: "geo_h_3", expression: "r=6 → C", questionText: ["en": "\u{2066}● r = 6 → C = ?\u{2069}"], subtextKey: "prompt_geometry_circle_pyth", symbolName: nil, symbolColorName: nil, answer: "12π", localizedAnswers: nil, distractors: ["36π", "6π", "24π", "18π"], distractorGroup: "formula", level: .hard),
        GeometryItem(key: "geo_h_4", expression: "r=8 → A", questionText: ["en": "\u{2066}● r = 8 → A = ?\u{2069}"], subtextKey: "prompt_geometry_circle_pyth", symbolName: nil, symbolColorName: nil, answer: "64π", localizedAnswers: nil, distractors: ["16π", "8π", "32π", "128π"], distractorGroup: "formula", level: .hard),
        GeometryItem(key: "geo_h_5", expression: "d=14 → C", questionText: ["en": "\u{2066}● d = 14 → C = ?\u{2069}"], subtextKey: "prompt_geometry_circle_pyth", symbolName: nil, symbolColorName: nil, answer: "14π", localizedAnswers: nil, distractors: ["7π", "28π", "49π", "196π"], distractorGroup: "formula", level: .hard),
        GeometryItem(key: "geo_h_6", expression: "d=10 → A", questionText: ["en": "\u{2066}● d = 10 → A = ?\u{2069}"], subtextKey: "prompt_geometry_circle_pyth", symbolName: nil, symbolColorName: nil, answer: "25π", localizedAnswers: nil, distractors: ["100π", "10π", "50π", "20π"], distractorGroup: "formula", level: .hard),
        GeometryItem(key: "geo_h_7", expression: "A=49π → r", questionText: ["en": "\u{2066}● A = 49π → r = ?\u{2069}"], subtextKey: "prompt_geometry_circle_pyth", symbolName: nil, symbolColorName: nil, answer: "7", localizedAnswers: nil, distractors: ["14", "24.5", "49", "3.5"], distractorGroup: "numeric", level: .hard),
        GeometryItem(key: "geo_h_8", expression: "3, 4, ?", questionText: ["en": "\u{2066}a = 3, b = 4 → c = ?\u{2069}"], subtextKey: "prompt_geometry_circle_pyth", symbolName: nil, symbolColorName: nil, answer: "5", localizedAnswers: nil, distractors: ["6", "7", "25", "4"], distractorGroup: "numeric", level: .hard),
        GeometryItem(key: "geo_h_9", expression: "5, 12, ?", questionText: ["en": "\u{2066}a = 5, b = 12 → c = ?\u{2069}"], subtextKey: "prompt_geometry_circle_pyth", symbolName: nil, symbolColorName: nil, answer: "13", localizedAnswers: nil, distractors: ["14", "15", "17", "11"], distractorGroup: "numeric", level: .hard),
        GeometryItem(key: "geo_h_10", expression: "6, 8, ?", questionText: ["en": "\u{2066}a = 6, b = 8 → c = ?\u{2069}"], subtextKey: "prompt_geometry_circle_pyth", symbolName: nil, symbolColorName: nil, answer: "10", localizedAnswers: nil, distractors: ["12", "14", "9", "11"], distractorGroup: "numeric", level: .hard),
        GeometryItem(key: "geo_h_11", expression: "8, 15, ?", questionText: ["en": "\u{2066}a = 8, b = 15 → c = ?\u{2069}"], subtextKey: "prompt_geometry_circle_pyth", symbolName: nil, symbolColorName: nil, answer: "17", localizedAnswers: nil, distractors: ["16", "19", "23", "18"], distractorGroup: "numeric", level: .hard),
        GeometryItem(key: "geo_h_12", expression: "7, 24, ?", questionText: ["en": "\u{2066}a = 7, b = 24 → c = ?\u{2069}"], subtextKey: "prompt_geometry_circle_pyth", symbolName: nil, symbolColorName: nil, answer: "25", localizedAnswers: nil, distractors: ["26", "28", "31", "23"], distractorGroup: "numeric", level: .hard),
        GeometryItem(key: "geo_h_13", expression: "9, 12, ?", questionText: ["en": "\u{2066}a = 9, b = 12 → c = ?\u{2069}"], subtextKey: "prompt_geometry_circle_pyth", symbolName: nil, symbolColorName: nil, answer: "15", localizedAnswers: nil, distractors: ["14", "16", "18", "21"], distractorGroup: "numeric", level: .hard),
        GeometryItem(key: "geo_h_14", expression: "10, 24, ?", questionText: ["en": "\u{2066}a = 10, b = 24 → c = ?\u{2069}"], subtextKey: "prompt_geometry_circle_pyth", symbolName: nil, symbolColorName: nil, answer: "26", localizedAnswers: nil, distractors: ["25", "28", "30", "34"], distractorGroup: "numeric", level: .hard),
        GeometryItem(key: "geo_h_15", expression: "c=10, a=6 → b", questionText: ["en": "\u{2066}c = 10, a = 6 → b = ?\u{2069}"], subtextKey: "prompt_geometry_circle_pyth", symbolName: nil, symbolColorName: nil, answer: "8", localizedAnswers: nil, distractors: ["4", "7", "9", "16"], distractorGroup: "numeric", level: .hard),
        GeometryItem(key: "geo_h_16", expression: "c=13, a=5 → b", questionText: ["en": "\u{2066}c = 13, a = 5 → b = ?\u{2069}"], subtextKey: "prompt_geometry_circle_pyth", symbolName: nil, symbolColorName: nil, answer: "12", localizedAnswers: nil, distractors: ["8", "10", "11", "18"], distractorGroup: "numeric", level: .hard),
        GeometryItem(key: "geo_h_17", expression: "9, 40, ?", questionText: ["en": "\u{2066}a = 9, b = 40 → c = ?\u{2069}"], subtextKey: "prompt_geometry_circle_pyth", symbolName: nil, symbolColorName: nil, answer: "41", localizedAnswers: nil, distractors: ["42", "45", "49", "39"], distractorGroup: "numeric", level: .hard),

        // Ultimate (18): 3D Solids (SF Symbols), Volume/Surface Formulas & Polyhedron Euler Counts
        GeometryItem(
            key: "geo_u_0",
            expression: "Cube",
            questionText: ["en": "Cube"],
            subtextKey: "prompt_geometry_solid",
            symbolName: "cube.fill",
            symbolColorName: "BLUE",
            answer: "Cube",
            localizedAnswers: ["en": "Cube", "pl": "Sześcian", "de": "Würfel", "es": "Cubo", "fr": "Cube", "he": "קובייה"],
            distractors: [],
            distractorGroup: "solid3d",
            level: .ultimate
        ),
        GeometryItem(
            key: "geo_u_1",
            expression: "Cylinder",
            questionText: ["en": "Cylinder"],
            subtextKey: "prompt_geometry_solid",
            symbolName: "cylinder.fill",
            symbolColorName: "TEAL",
            answer: "Cylinder",
            localizedAnswers: ["en": "Cylinder", "pl": "Walec", "de": "Zylinder", "es": "Cilindro", "fr": "Cylindre", "he": "גליל"],
            distractors: [],
            distractorGroup: "solid3d",
            level: .ultimate
        ),
        GeometryItem(
            key: "geo_u_2",
            expression: "Cone",
            questionText: ["en": "Cone"],
            subtextKey: "prompt_geometry_solid",
            symbolName: "cone.fill",
            symbolColorName: "ORANGE",
            answer: "Cone",
            localizedAnswers: ["en": "Cone", "pl": "Stożek", "de": "Kegel", "es": "Cono", "fr": "Cône", "he": "חרוט"],
            distractors: [],
            distractorGroup: "solid3d",
            level: .ultimate
        ),
        GeometryItem(
            key: "geo_u_3",
            expression: "Pyramid",
            questionText: ["en": "Pyramid"],
            subtextKey: "prompt_geometry_solid",
            symbolName: "pyramid.fill",
            symbolColorName: "PURPLE",
            answer: "Pyramid",
            localizedAnswers: ["en": "Pyramid", "pl": "Ostrosłup", "de": "Pyramide", "es": "Pirámide", "fr": "Pyramide", "he": "פירמידה"],
            distractors: [],
            distractorGroup: "solid3d",
            level: .ultimate
        ),
        GeometryItem(key: "geo_u_4", expression: "V (cube) =", questionText: ["en": "\u{2066}V (cube, a) = ?\u{2069}"], subtextKey: "prompt_geometry_3d_formula", symbolName: nil, symbolColorName: nil, answer: "a³", localizedAnswers: nil, distractors: ["6a²", "a²", "4a³", "3a²"], distractorGroup: "formula", level: .ultimate),
        GeometryItem(key: "geo_u_5", expression: "S (cube) =", questionText: ["en": "\u{2066}S (cube, a) = ?\u{2069}"], subtextKey: "prompt_geometry_3d_formula", symbolName: nil, symbolColorName: nil, answer: "6a²", localizedAnswers: nil, distractors: ["a³", "4a²", "12a", "8a²"], distractorGroup: "formula", level: .ultimate),
        GeometryItem(key: "geo_u_6", expression: "V (cylinder) =", questionText: ["en": "\u{2066}V (cylinder) = ?\u{2069}"], subtextKey: "prompt_geometry_3d_formula", symbolName: nil, symbolColorName: nil, answer: "πr²h", localizedAnswers: nil, distractors: ["2πrh", "⅓πr²h", "πrh", "2πr²h"], distractorGroup: "formula", level: .ultimate),
        GeometryItem(key: "geo_u_7", expression: "V (cone) =", questionText: ["en": "\u{2066}V (cone) = ?\u{2069}"], subtextKey: "prompt_geometry_3d_formula", symbolName: nil, symbolColorName: nil, answer: "⅓πr²h", localizedAnswers: nil, distractors: ["πr²h", "½πr²h", "⅔πr²h", "πrl"], distractorGroup: "formula", level: .ultimate),
        GeometryItem(key: "geo_u_8", expression: "V (sphere) =", questionText: ["en": "\u{2066}V (sphere) = ?\u{2069}"], subtextKey: "prompt_geometry_3d_formula", symbolName: nil, symbolColorName: nil, answer: "4/3 πr³", localizedAnswers: nil, distractors: ["4πr²", "2/3 πr³", "4πr³", "1/3 πr³"], distractorGroup: "formula", level: .ultimate),
        GeometryItem(key: "geo_u_9", expression: "S (sphere) =", questionText: ["en": "\u{2066}S (sphere) = ?\u{2069}"], subtextKey: "prompt_geometry_3d_formula", symbolName: nil, symbolColorName: nil, answer: "4πr²", localizedAnswers: nil, distractors: ["4/3 πr³", "2πr²", "πr²", "6πr²"], distractorGroup: "formula", level: .ultimate),
        GeometryItem(key: "geo_u_10", expression: "V (prism) =", questionText: ["en": "\u{2066}V (prism) = ?\u{2069}"], subtextKey: "prompt_geometry_3d_formula", symbolName: nil, symbolColorName: nil, answer: "B · h", localizedAnswers: nil, distractors: ["⅓ B · h", "½ B · h", "2 B · h", "B + h"], distractorGroup: "formula", level: .ultimate),
        GeometryItem(key: "geo_u_11", expression: "V (pyramid) =", questionText: ["en": "\u{2066}V (pyramid) = ?\u{2069}"], subtextKey: "prompt_geometry_3d_formula", symbolName: nil, symbolColorName: nil, answer: "⅓ B · h", localizedAnswers: nil, distractors: ["B · h", "½ B · h", "⅔ B · h", "¼ B · h"], distractorGroup: "formula", level: .ultimate),
        GeometryItem(
            key: "geo_u_12",
            expression: "Cube: faces",
            questionText: ["en": "Cube: faces?", "pl": "Sześcian: ściany?", "de": "Würfel: Flächen?", "es": "Cubo: ¿caras?", "fr": "Cube : faces ?", "he": "קובייה: פאות?"],
            subtextKey: "prompt_geometry_3d_formula",
            symbolName: nil,
            symbolColorName: nil,
            answer: "6",
            localizedAnswers: nil,
            distractors: ["4", "8", "12", "10"],
            distractorGroup: "numeric",
            level: .ultimate
        ),
        GeometryItem(
            key: "geo_u_13",
            expression: "Cube: edges",
            questionText: ["en": "Cube: edges?", "pl": "Sześcian: krawędzie?", "de": "Würfel: Kanten?", "es": "Cubo: ¿aristas?", "fr": "Cube : arêtes ?", "he": "קובייה: מקצועות?"],
            subtextKey: "prompt_geometry_3d_formula",
            symbolName: nil,
            symbolColorName: nil,
            answer: "12",
            localizedAnswers: nil,
            distractors: ["6", "8", "10", "16"],
            distractorGroup: "numeric",
            level: .ultimate
        ),
        GeometryItem(
            key: "geo_u_14",
            expression: "Cube: vertices",
            questionText: ["en": "Cube: vertices?", "pl": "Sześcian: wierzchołki?", "de": "Würfel: Ecken?", "es": "Cubo: ¿vértices?", "fr": "Cube : sommets ?", "he": "קובייה: קודקודים?"],
            subtextKey: "prompt_geometry_3d_formula",
            symbolName: nil,
            symbolColorName: nil,
            answer: "8",
            localizedAnswers: nil,
            distractors: ["6", "12", "4", "10"],
            distractorGroup: "numeric",
            level: .ultimate
        ),
        GeometryItem(
            key: "geo_u_15",
            expression: "Tetrahedron: faces",
            questionText: ["en": "Tetrahedron: faces?", "pl": "Czworościan: ściany?", "de": "Tetraeder: Flächen?", "es": "Tetraedro: ¿caras?", "fr": "Tétraèdre : faces ?", "he": "טטרהדרון: פאות?"],
            subtextKey: "prompt_geometry_3d_formula",
            symbolName: nil,
            symbolColorName: nil,
            answer: "4",
            localizedAnswers: nil,
            distractors: ["3", "5", "6", "8"],
            distractorGroup: "numeric",
            level: .ultimate
        ),
        GeometryItem(
            key: "geo_u_16",
            expression: "Euler: V - E + F",
            questionText: ["en": "\u{2066}V − E + F = ?\u{2069}"],
            subtextKey: "prompt_geometry_3d_formula",
            symbolName: nil,
            symbolColorName: nil,
            answer: "2",
            localizedAnswers: nil,
            distractors: ["0", "1", "4", "6"],
            distractorGroup: "numeric",
            level: .ultimate
        ),
        GeometryItem(
            key: "geo_u_17",
            expression: "a=3 → V (cube)",
            questionText: ["en": "\u{2066}Cube a = 3 → V = ?\u{2069}"],
            subtextKey: "prompt_geometry_3d_formula",
            symbolName: nil,
            symbolColorName: nil,
            answer: "27",
            localizedAnswers: nil,
            distractors: ["9", "18", "54", "36"],
            distractorGroup: "numeric",
            level: .ultimate
        ),

        // Godlike (18): Exact Trigonometry & Radians
        GeometryItem(key: "geo_g_0", expression: "sin 0°", questionText: ["en": "\u{2066}sin 0° = ?\u{2069}"], subtextKey: "prompt_geometry_trig", symbolName: nil, symbolColorName: nil, answer: "0", localizedAnswers: nil, distractors: ["1", "1/2", "√2/2", "-1"], distractorGroup: "trig", level: .godlike),
        GeometryItem(key: "geo_g_1", expression: "sin 30°", questionText: ["en": "\u{2066}sin 30° = ?\u{2069}"], subtextKey: "prompt_geometry_trig", symbolName: nil, symbolColorName: nil, answer: "1/2", localizedAnswers: nil, distractors: ["√2/2", "√3/2", "0", "1"], distractorGroup: "trig", level: .godlike),
        GeometryItem(key: "geo_g_2", expression: "sin 45°", questionText: ["en": "\u{2066}sin 45° = ?\u{2069}"], subtextKey: "prompt_geometry_trig", symbolName: nil, symbolColorName: nil, answer: "√2/2", localizedAnswers: nil, distractors: ["1/2", "√3/2", "1", "√3"], distractorGroup: "trig", level: .godlike),
        GeometryItem(key: "geo_g_3", expression: "sin 60°", questionText: ["en": "\u{2066}sin 60° = ?\u{2069}"], subtextKey: "prompt_geometry_trig", symbolName: nil, symbolColorName: nil, answer: "√3/2", localizedAnswers: nil, distractors: ["1/2", "√2/2", "√3", "1"], distractorGroup: "trig", level: .godlike),
        GeometryItem(key: "geo_g_4", expression: "sin 90°", questionText: ["en": "\u{2066}sin 90° = ?\u{2069}"], subtextKey: "prompt_geometry_trig", symbolName: nil, symbolColorName: nil, answer: "1", localizedAnswers: nil, distractors: ["0", "1/2", "√3/2", "-1"], distractorGroup: "trig", level: .godlike),
        GeometryItem(key: "geo_g_5", expression: "cos 0°", questionText: ["en": "\u{2066}cos 0° = ?\u{2069}"], subtextKey: "prompt_geometry_trig", symbolName: nil, symbolColorName: nil, answer: "1", localizedAnswers: nil, distractors: ["0", "1/2", "√2/2", "-1"], distractorGroup: "trig", level: .godlike),
        GeometryItem(key: "geo_g_6", expression: "cos 30°", questionText: ["en": "\u{2066}cos 30° = ?\u{2069}"], subtextKey: "prompt_geometry_trig", symbolName: nil, symbolColorName: nil, answer: "√3/2", localizedAnswers: nil, distractors: ["1/2", "√2/2", "√3/3", "1"], distractorGroup: "trig", level: .godlike),
        GeometryItem(key: "geo_g_7", expression: "cos 45°", questionText: ["en": "\u{2066}cos 45° = ?\u{2069}"], subtextKey: "prompt_geometry_trig", symbolName: nil, symbolColorName: nil, answer: "√2/2", localizedAnswers: nil, distractors: ["1/2", "√3/2", "1", "0"], distractorGroup: "trig", level: .godlike),
        GeometryItem(key: "geo_g_8", expression: "cos 60°", questionText: ["en": "\u{2066}cos 60° = ?\u{2069}"], subtextKey: "prompt_geometry_trig", symbolName: nil, symbolColorName: nil, answer: "1/2", localizedAnswers: nil, distractors: ["√3/2", "√2/2", "0", "1"], distractorGroup: "trig", level: .godlike),
        GeometryItem(key: "geo_g_9", expression: "cos 90°", questionText: ["en": "\u{2066}cos 90° = ?\u{2069}"], subtextKey: "prompt_geometry_trig", symbolName: nil, symbolColorName: nil, answer: "0", localizedAnswers: nil, distractors: ["1", "-1", "1/2", "√2/2"], distractorGroup: "trig", level: .godlike),
        GeometryItem(key: "geo_g_10", expression: "tan 0°", questionText: ["en": "\u{2066}tan 0° = ?\u{2069}"], subtextKey: "prompt_geometry_trig", symbolName: nil, symbolColorName: nil, answer: "0", localizedAnswers: nil, distractors: ["1", "√3", "√3/3", "-1"], distractorGroup: "trig", level: .godlike),
        GeometryItem(key: "geo_g_11", expression: "tan 30°", questionText: ["en": "\u{2066}tan 30° = ?\u{2069}"], subtextKey: "prompt_geometry_trig", symbolName: nil, symbolColorName: nil, answer: "√3/3", localizedAnswers: nil, distractors: ["√3", "1", "1/2", "√3/2"], distractorGroup: "trig", level: .godlike),
        GeometryItem(key: "geo_g_12", expression: "tan 45°", questionText: ["en": "\u{2066}tan 45° = ?\u{2069}"], subtextKey: "prompt_geometry_trig", symbolName: nil, symbolColorName: nil, answer: "1", localizedAnswers: nil, distractors: ["0", "√2/2", "√3", "1/2"], distractorGroup: "trig", level: .godlike),
        GeometryItem(key: "geo_g_13", expression: "tan 60°", questionText: ["en": "\u{2066}tan 60° = ?\u{2069}"], subtextKey: "prompt_geometry_trig", symbolName: nil, symbolColorName: nil, answer: "√3", localizedAnswers: nil, distractors: ["√3/3", "√3/2", "1", "2"], distractorGroup: "trig", level: .godlike),
        GeometryItem(key: "geo_g_14", expression: "π/6 rad", questionText: ["en": "\u{2066}π/6 rad = ?°\u{2069}"], subtextKey: "prompt_geometry_trig", symbolName: nil, symbolColorName: nil, answer: "30°", localizedAnswers: nil, distractors: ["45°", "60°", "15°", "90°"], distractorGroup: "trig", level: .godlike),
        GeometryItem(key: "geo_g_15", expression: "π/4 rad", questionText: ["en": "\u{2066}π/4 rad = ?°\u{2069}"], subtextKey: "prompt_geometry_trig", symbolName: nil, symbolColorName: nil, answer: "45°", localizedAnswers: nil, distractors: ["30°", "60°", "90°", "36°"], distractorGroup: "trig", level: .godlike),
        GeometryItem(key: "geo_g_16", expression: "π/3 rad", questionText: ["en": "\u{2066}π/3 rad = ?°\u{2069}"], subtextKey: "prompt_geometry_trig", symbolName: nil, symbolColorName: nil, answer: "60°", localizedAnswers: nil, distractors: ["30°", "45°", "90°", "120°"], distractorGroup: "trig", level: .godlike),
        GeometryItem(key: "geo_g_17", expression: "π rad", questionText: ["en": "\u{2066}π rad = ?°\u{2069}"], subtextKey: "prompt_geometry_trig", symbolName: nil, symbolColorName: nil, answer: "180°", localizedAnswers: nil, distractors: ["90°", "360°", "270°", "60°"], distractorGroup: "trig", level: .godlike)
    ]

    func geometryPool(for level: GameLevel) -> [GeometryItem] {
        allGeometryItems.filter { $0.level == level }
    }

    func localizedGeometryAnswer(for item: GeometryItem) -> String {
        if let map = item.localizedAnswers {
            let lang = currentPreferredLanguageCode()
            return map[lang] ?? map["en"] ?? item.answer
        }
        return item.answer
    }

    func localizedGeometryQuestionText(for item: GeometryItem) -> String {
        let lang = currentPreferredLanguageCode()
        return item.questionText[lang] ?? item.questionText["en"] ?? item.expression
    }

    func makeGeometryQuestion(from item: GeometryItem, maxTime: Double) -> Question {
        let correctStr = localizedGeometryAnswer(for: item)
        let distractorStrings: [String]
        if item.localizedAnswers != nil {
            distractorStrings = allGeometryItems
                .filter { $0.key != item.key && $0.distractorGroup == item.distractorGroup && $0.localizedAnswers != nil }
                .map { localizedGeometryAnswer(for: $0) }
        } else {
            distractorStrings = item.distractors
        }
        let options = makeStringOptions(correct: correctStr, distractors: distractorStrings)
        let correctIdx = options.firstIndex(of: correctStr) ?? 0
        return Question(
            itemKey: item.key,
            text: localizedGeometryQuestionText(for: item),
            subtext: NSLocalizedString(item.subtextKey, comment: ""),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime,
            promptSymbolName: item.symbolName,
            promptSymbolColorName: item.symbolColorName
        )
    }

    func generateGeometry(level: GameLevel, maxTime: Double) -> Question {
        let pool = geometryPool(for: level)
        guard let item = pool.randomElement() ?? allGeometryItems.first else {
            return Question(text: "Triangle", options: ["Triangle", "Square", "Circle", "Hexagon"], correctIndex: 0, maxTime: maxTime)
        }
        return makeGeometryQuestion(from: item, maxTime: maxTime)
    }

    // MARK: - 29. Solar System & Astronomy (A10 — iOS 16+ moonphase.* SF Symbols)

    var allAstronomyItems: [AstronomyItem] {
        Self.astronomyItemsStorage
    }

    private static let astronomyItemsStorage: [AstronomyItem] = [
        // Beginner (18): 8 Moon Phases (iOS 16+ SF Symbols), 8 Planets by Order, Sun & Earth
        AstronomyItem(key: "astro_b_0", expression: "🌑", questionText: ["en": "New Moon"], subtextKey: "prompt_astro_moon_phase", symbolName: "moonphase.new.moon", symbolColorName: "PRIMARY", answer: ["en": "New Moon", "pl": "Nów", "de": "Neumond", "es": "Luna nueva", "fr": "Nouvelle lune", "he": "מולד הירח"], distractorGroup: "moon_phase", level: .beginner),
        AstronomyItem(key: "astro_b_1", expression: "🌒", questionText: ["en": "Waxing Crescent"], subtextKey: "prompt_astro_moon_phase", symbolName: "moonphase.waxing.crescent", symbolColorName: "YELLOW", answer: ["en": "Waxing Crescent", "pl": "Sierp przybywający", "de": "Zunehmende Sichel", "es": "Creciente", "fr": "Premier croissant", "he": "סהר מתמלא"], distractorGroup: "moon_phase", level: .beginner),
        AstronomyItem(key: "astro_b_2", expression: "🌓", questionText: ["en": "First Quarter"], subtextKey: "prompt_astro_moon_phase", symbolName: "moonphase.first.quarter", symbolColorName: "YELLOW", answer: ["en": "First Quarter", "pl": "Pierwsza kwadra", "de": "Erstes Viertel", "es": "Cuarto creciente", "fr": "Premier quartier", "he": "רבע ראשון"], distractorGroup: "moon_phase", level: .beginner),
        AstronomyItem(key: "astro_b_3", expression: "🌔", questionText: ["en": "Waxing Gibbous"], subtextKey: "prompt_astro_moon_phase", symbolName: "moonphase.waxing.gibbous", symbolColorName: "YELLOW", answer: ["en": "Waxing Gibbous", "pl": "Księżyc garbaty przybywający", "de": "Zunehmender Dreiviertelmond", "es": "Gibosa creciente", "fr": "Gibbeuse croissante", "he": "ירח מתמלא"], distractorGroup: "moon_phase", level: .beginner),
        AstronomyItem(key: "astro_b_4", expression: "🌕", questionText: ["en": "Full Moon"], subtextKey: "prompt_astro_moon_phase", symbolName: "moonphase.full.moon", symbolColorName: "YELLOW", answer: ["en": "Full Moon", "pl": "Pełnia", "de": "Vollmond", "es": "Luna llena", "fr": "Pleine lune", "he": "ירח מלא"], distractorGroup: "moon_phase", level: .beginner),
        AstronomyItem(key: "astro_b_5", expression: "🌖", questionText: ["en": "Waning Gibbous"], subtextKey: "prompt_astro_moon_phase", symbolName: "moonphase.waning.gibbous", symbolColorName: "YELLOW", answer: ["en": "Waning Gibbous", "pl": "Księżyc garbaty ubywający", "de": "Abnehmender Dreiviertelmond", "es": "Gibosa menguante", "fr": "Gibbeuse décroissante", "he": "ירח מתחסר"], distractorGroup: "moon_phase", level: .beginner),
        AstronomyItem(key: "astro_b_6", expression: "🌗", questionText: ["en": "Last Quarter"], subtextKey: "prompt_astro_moon_phase", symbolName: "moonphase.last.quarter", symbolColorName: "YELLOW", answer: ["en": "Last Quarter", "pl": "Ostatnia kwadra", "de": "Letztes Viertel", "es": "Cuarto menguante", "fr": "Dernier quartier", "he": "רבע אחרון"], distractorGroup: "moon_phase", level: .beginner),
        AstronomyItem(key: "astro_b_7", expression: "🌘", questionText: ["en": "Waning Crescent"], subtextKey: "prompt_astro_moon_phase", symbolName: "moonphase.waning.crescent", symbolColorName: "YELLOW", answer: ["en": "Waning Crescent", "pl": "Sierp ubywający", "de": "Abnehmende Sichel", "es": "Menguante", "fr": "Dernier croissant", "he": "סהר מתחסר"], distractorGroup: "moon_phase", level: .beginner),
        AstronomyItem(key: "astro_b_8", expression: "☀️ #1", questionText: ["en": "#1"], subtextKey: "prompt_astro_planet_order", symbolName: nil, symbolColorName: nil, answer: ["en": "Mercury", "pl": "Merkury", "de": "Merkur", "es": "Mercurio", "fr": "Mercure", "he": "כוכב חמה"], distractorGroup: "planet", level: .beginner),
        AstronomyItem(key: "astro_b_9", expression: "☀️ #2", questionText: ["en": "#2"], subtextKey: "prompt_astro_planet_order", symbolName: nil, symbolColorName: nil, answer: ["en": "Venus", "pl": "Wenus", "de": "Venus", "es": "Venus", "fr": "Vénus", "he": "נוגה"], distractorGroup: "planet", level: .beginner),
        AstronomyItem(key: "astro_b_10", expression: "☀️ #3", questionText: ["en": "#3"], subtextKey: "prompt_astro_planet_order", symbolName: nil, symbolColorName: nil, answer: ["en": "Earth", "pl": "Ziemia", "de": "Erde", "es": "Tierra", "fr": "Terre", "he": "כדור הארץ"], distractorGroup: "planet", level: .beginner),
        AstronomyItem(key: "astro_b_11", expression: "☀️ #4", questionText: ["en": "#4"], subtextKey: "prompt_astro_planet_order", symbolName: nil, symbolColorName: nil, answer: ["en": "Mars", "pl": "Mars", "de": "Mars", "es": "Marte", "fr": "Mars", "he": "מאדים"], distractorGroup: "planet", level: .beginner),
        AstronomyItem(key: "astro_b_12", expression: "☀️ #5", questionText: ["en": "#5"], subtextKey: "prompt_astro_planet_order", symbolName: nil, symbolColorName: nil, answer: ["en": "Jupiter", "pl": "Jowisz", "de": "Jupiter", "es": "Júpiter", "fr": "Jupiter", "he": "צדק"], distractorGroup: "planet", level: .beginner),
        AstronomyItem(key: "astro_b_13", expression: "☀️ #6", questionText: ["en": "#6"], subtextKey: "prompt_astro_planet_order", symbolName: nil, symbolColorName: nil, answer: ["en": "Saturn", "pl": "Saturn", "de": "Saturn", "es": "Saturno", "fr": "Saturne", "he": "שבתאי"], distractorGroup: "planet", level: .beginner),
        AstronomyItem(key: "astro_b_14", expression: "☀️ #7", questionText: ["en": "#7"], subtextKey: "prompt_astro_planet_order", symbolName: nil, symbolColorName: nil, answer: ["en": "Uranus", "pl": "Uran", "de": "Uranus", "es": "Urano", "fr": "Uranus", "he": "אורנוס"], distractorGroup: "planet", level: .beginner),
        AstronomyItem(key: "astro_b_15", expression: "☀️ #8", questionText: ["en": "#8"], subtextKey: "prompt_astro_planet_order", symbolName: nil, symbolColorName: nil, answer: ["en": "Neptune", "pl": "Neptun", "de": "Neptun", "es": "Neptuno", "fr": "Neptune", "he": "נפטון"], distractorGroup: "planet", level: .beginner),
        AstronomyItem(key: "astro_b_16", expression: "☀️", questionText: ["en": "Sun"], subtextKey: "prompt_astro_celestial", symbolName: "sun.max.fill", symbolColorName: "ORANGE", answer: ["en": "Sun", "pl": "Słońce", "de": "Sonne", "es": "Sol", "fr": "Soleil", "he": "השמש"], distractorGroup: "celestial_basic", level: .beginner),
        AstronomyItem(key: "astro_b_17", expression: "🌍", questionText: ["en": "Earth"], subtextKey: "prompt_astro_celestial", symbolName: "globe.americas.fill", symbolColorName: "BLUE", answer: ["en": "Earth", "pl": "Ziemia", "de": "Erde", "es": "Tierra", "fr": "Terre", "he": "כדור הארץ"], distractorGroup: "celestial_basic", level: .beginner),

        // Easy (18): Planet & Solar System Traits
        AstronomyItem(key: "astro_e_0", expression: "Red Planet", questionText: ["en": "Red Planet", "pl": "Czerwona Planeta", "de": "Roter Planet", "es": "Planeta Rojo", "fr": "Planète rouge", "he": "כוכב הלכת האדום"], subtextKey: "prompt_astro_planet_trait", symbolName: nil, symbolColorName: nil, answer: ["en": "Mars", "pl": "Mars", "de": "Mars", "es": "Marte", "fr": "Mars", "he": "מאדים"], distractorGroup: "planet", level: .easy),
        AstronomyItem(key: "astro_e_1", expression: "Largest planet", questionText: ["en": "Largest planet", "pl": "Największa planeta", "de": "Größter Planet", "es": "Planeta más grande", "fr": "Plus grande planète", "he": "כוכב הלכת הגדול ביותר"], subtextKey: "prompt_astro_planet_trait", symbolName: nil, symbolColorName: nil, answer: ["en": "Jupiter", "pl": "Jowisz", "de": "Jupiter", "es": "Júpiter", "fr": "Jupiter", "he": "צדק"], distractorGroup: "planet", level: .easy),
        AstronomyItem(key: "astro_e_2", expression: "Hottest planet", questionText: ["en": "Hottest planet", "pl": "Najgorętsza planeta", "de": "Heißester Planet", "es": "Planeta más caliente", "fr": "Planète la plus chaude", "he": "כוכב הלכת החם ביותר"], subtextKey: "prompt_astro_planet_trait", symbolName: nil, symbolColorName: nil, answer: ["en": "Venus", "pl": "Wenus", "de": "Venus", "es": "Venus", "fr": "Vénus", "he": "נוגה"], distractorGroup: "planet", level: .easy),
        AstronomyItem(key: "astro_e_3", expression: "Smallest planet", questionText: ["en": "Smallest planet", "pl": "Najmniejsza planeta", "de": "Kleinster Planet", "es": "Planeta más pequeño", "fr": "Plus petite planète", "he": "כוכב הלכת הקטן ביותר"], subtextKey: "prompt_astro_planet_trait", symbolName: nil, symbolColorName: nil, answer: ["en": "Mercury", "pl": "Merkury", "de": "Merkur", "es": "Mercurio", "fr": "Mercure", "he": "כוכב חמה"], distractorGroup: "planet", level: .easy),
        AstronomyItem(key: "astro_e_4", expression: "Prominent rings", questionText: ["en": "Famous ring system", "pl": "Słynne pierścienie", "de": "Berühmte Ringe", "es": "Famosos anillos", "fr": "Célèbres anneaux", "he": "טבעות מפורסמות"], subtextKey: "prompt_astro_planet_trait", symbolName: nil, symbolColorName: nil, answer: ["en": "Saturn", "pl": "Saturn", "de": "Saturn", "es": "Saturno", "fr": "Saturne", "he": "שבתאי"], distractorGroup: "planet", level: .easy),
        AstronomyItem(key: "astro_e_5", expression: "Tilted 98°", questionText: ["en": "Rotates on its side (98°)", "pl": "Obraca się na boku (98°)", "de": "Liegt auf der Seite (98°)", "es": "Gira de lado (98°)", "fr": "Inclinée à 98°", "he": "מסתובב על צדו (98°)"], subtextKey: "prompt_astro_planet_trait", symbolName: nil, symbolColorName: nil, answer: ["en": "Uranus", "pl": "Uran", "de": "Uranus", "es": "Urano", "fr": "Uranus", "he": "אורנוס"], distractorGroup: "planet", level: .easy),
        AstronomyItem(key: "astro_e_6", expression: "Farthest planet", questionText: ["en": "Farthest planet from Sun", "pl": "Najdalsza planeta", "de": "Äußerster Planet", "es": "Planeta más lejano", "fr": "Planète la plus lointaine", "he": "כוכב הלכת הרחוק ביותר"], subtextKey: "prompt_astro_planet_trait", symbolName: nil, symbolColorName: nil, answer: ["en": "Neptune", "pl": "Neptun", "de": "Neptun", "es": "Neptuno", "fr": "Neptune", "he": "נפטון"], distractorGroup: "planet", level: .easy),
        AstronomyItem(key: "astro_e_7", expression: "Great Red Spot", questionText: ["en": "Great Red Spot", "pl": "Wielka Czerwona Plama", "de": "Großer Roter Fleck", "es": "Gran Mancha Roja", "fr": "Grande Tache rouge", "he": "הכתם האדום הגדול"], subtextKey: "prompt_astro_planet_trait", symbolName: nil, symbolColorName: nil, answer: ["en": "Jupiter", "pl": "Jowisz", "de": "Jupiter", "es": "Júpiter", "fr": "Jupiter", "he": "צדק"], distractorGroup: "planet", level: .easy),
        AstronomyItem(key: "astro_e_8", expression: "Olympus Mons", questionText: ["en": "Olympus Mons", "pl": "Olympus Mons", "de": "Olympus Mons", "es": "Monte Olimpo", "fr": "Olympus Mons", "he": "אולימפוס מונס"], subtextKey: "prompt_astro_planet_trait", symbolName: nil, symbolColorName: nil, answer: ["en": "Mars", "pl": "Mars", "de": "Mars", "es": "Marte", "fr": "Mars", "he": "מאדים"], distractorGroup: "planet", level: .easy),
        AstronomyItem(key: "astro_e_9", expression: "Retrograde spin", questionText: ["en": "Spins backward (east to west)", "pl": "Obrót wsteczny", "de": "Dreht rückwärts", "es": "Gira al revés", "fr": "Rotation rétrograde", "he": "סיבוב הפוך (ממזרח למערב)"], subtextKey: "prompt_astro_planet_trait", symbolName: nil, symbolColorName: nil, answer: ["en": "Venus", "pl": "Wenus", "de": "Venus", "es": "Venus", "fr": "Vénus", "he": "נוגה"], distractorGroup: "planet", level: .easy),
        AstronomyItem(key: "astro_e_10", expression: "88-day orbit", questionText: ["en": "Fastest orbit (88 days)", "pl": "Najszybszy obieg (88 dni)", "de": "Schnellste Umlaufbahn (88 Tage)", "es": "Órbita más rápida (88 días)", "fr": "Orbite la plus rapide (88 j)", "he": "הקפה מהירה ביותר (88 ימים)"], subtextKey: "prompt_astro_planet_trait", symbolName: nil, symbolColorName: nil, answer: ["en": "Mercury", "pl": "Merkury", "de": "Merkur", "es": "Mercurio", "fr": "Mercure", "he": "כוכב חמה"], distractorGroup: "planet", level: .easy),
        AstronomyItem(key: "astro_e_11", expression: "Least dense", questionText: ["en": "Less dense than water", "pl": "Mniejsza gęstość niż woda", "de": "Geringere Dichte als Wasser", "es": "Menos denso que el agua", "fr": "Moins dense que l'eau", "he": "צפיפות נמוכה משל מים"], subtextKey: "prompt_astro_planet_trait", symbolName: nil, symbolColorName: nil, answer: ["en": "Saturn", "pl": "Saturn", "de": "Saturn", "es": "Saturno", "fr": "Saturne", "he": "שבתאי"], distractorGroup: "planet", level: .easy),
        AstronomyItem(key: "astro_e_12", expression: "10-hour day", questionText: ["en": "Fastest rotation (~10 h)", "pl": "Najkrótszy dzień (~10 h)", "de": "Schnellste Rotation (~10 h)", "es": "Rotación más rápida (~10 h)", "fr": "Rotation la plus rapide (~10 h)", "he": "סיבוב עצמי מהיר (~10 שעות)"], subtextKey: "prompt_astro_planet_trait", symbolName: nil, symbolColorName: nil, answer: ["en": "Jupiter", "pl": "Jowisz", "de": "Jupiter", "es": "Júpiter", "fr": "Jupiter", "he": "צדק"], distractorGroup: "planet", level: .easy),
        AstronomyItem(key: "astro_e_13", expression: "2,100 km/h winds", questionText: ["en": "Strongest winds (2,100 km/h)", "pl": "Najsilniejsze wiatry (2100 km/h)", "de": "Stärkste Winde (2100 km/h)", "es": "Vientos más fuertes (2100 km/h)", "fr": "Vents les plus forts (2100 km/h)", "he": "הרוחות החזקות ביותר"], subtextKey: "prompt_astro_planet_trait", symbolName: nil, symbolColorName: nil, answer: ["en": "Neptune", "pl": "Neptun", "de": "Neptun", "es": "Neptuno", "fr": "Neptune", "he": "נפטון"], distractorGroup: "planet", level: .easy),
        AstronomyItem(key: "astro_e_14", expression: "Liquid water surface", questionText: ["en": "71% liquid water surface", "pl": "71% powierzchni pod wodą", "de": "71% flüssiges Wasser", "es": "71% agua líquida", "fr": "71% d'eau liquide", "he": "71% מים נוזליים"], subtextKey: "prompt_astro_planet_trait", symbolName: nil, symbolColorName: nil, answer: ["en": "Earth", "pl": "Ziemia", "de": "Erde", "es": "Tierra", "fr": "Terre", "he": "כדור הארץ"], distractorGroup: "planet", level: .easy),
        AstronomyItem(key: "astro_e_15", expression: "Morning Star", questionText: ["en": "Brightest planet in sky", "pl": "Najjaśniejsza planeta na niebie", "de": "Hellster Planet am Himmel", "es": "Planeta más brillante", "fr": "Planète la plus brillante", "he": "כוכב הלכת הבהיר ביותר"], subtextKey: "prompt_astro_planet_trait", symbolName: nil, symbolColorName: nil, answer: ["en": "Venus", "pl": "Wenus", "de": "Venus", "es": "Venus", "fr": "Vénus", "he": "נוגה"], distractorGroup: "planet", level: .easy),
        AstronomyItem(key: "astro_e_16", expression: "No moons (pair)", questionText: ["en": "Has zero moons (with Mercury)", "pl": "Zero księżyców (z Merkurym)", "de": "Keine Monde (wie Merkur)", "es": "Sin lunas (con Mercurio)", "fr": "Zéro lune (avec Mercure)", "he": "ללא ירחים (עם כוכב חמה)"], subtextKey: "prompt_astro_planet_trait", symbolName: nil, symbolColorName: nil, answer: ["en": "Venus", "pl": "Wenus", "de": "Venus", "es": "Venus", "fr": "Vénus", "he": "נוגה"], distractorGroup: "planet", level: .easy),
        AstronomyItem(key: "astro_e_17", expression: "Ice giant (cyan)", questionText: ["en": "Coldest planet (-224°C)", "pl": "Najzimniejsza planeta (-224°C)", "de": "Kältester Planet (-224°C)", "es": "Planeta más frío (-224°C)", "fr": "Planète la plus froide (-224°C)", "he": "כוכב הלכת הקר ביותר"], subtextKey: "prompt_astro_planet_trait", symbolName: nil, symbolColorName: nil, answer: ["en": "Uranus", "pl": "Uran", "de": "Uranus", "es": "Urano", "fr": "Uranus", "he": "אורנוס"], distractorGroup: "planet", level: .easy),

        // Medium (18): Major Moons & Dwarf Planets
        AstronomyItem(key: "astro_m_0", expression: "Titan →", questionText: ["en": "Titan"], subtextKey: "prompt_astro_moon_orbit", symbolName: nil, symbolColorName: nil, answer: ["en": "Saturn", "pl": "Saturn", "de": "Saturn", "es": "Saturno", "fr": "Saturne", "he": "שבתאי"], distractorGroup: "planet", level: .medium),
        AstronomyItem(key: "astro_m_1", expression: "Europa →", questionText: ["en": "Europa"], subtextKey: "prompt_astro_moon_orbit", symbolName: nil, symbolColorName: nil, answer: ["en": "Jupiter", "pl": "Jowisz", "de": "Jupiter", "es": "Júpiter", "fr": "Jupiter", "he": "צדק"], distractorGroup: "planet", level: .medium),
        AstronomyItem(key: "astro_m_2", expression: "Io →", questionText: ["en": "Io"], subtextKey: "prompt_astro_moon_orbit", symbolName: nil, symbolColorName: nil, answer: ["en": "Jupiter", "pl": "Jowisz", "de": "Jupiter", "es": "Júpiter", "fr": "Jupiter", "he": "צדק"], distractorGroup: "planet", level: .medium),
        AstronomyItem(key: "astro_m_3", expression: "Ganymede →", questionText: ["en": "Ganymede", "pl": "Ganimedes", "de": "Ganymed", "es": "Ganímedes", "fr": "Ganymède", "he": "גנימד"], subtextKey: "prompt_astro_moon_orbit", symbolName: nil, symbolColorName: nil, answer: ["en": "Jupiter", "pl": "Jowisz", "de": "Jupiter", "es": "Júpiter", "fr": "Jupiter", "he": "צדק"], distractorGroup: "planet", level: .medium),
        AstronomyItem(key: "astro_m_4", expression: "Callisto →", questionText: ["en": "Callisto", "pl": "Kallisto", "de": "Kallisto", "es": "Calisto", "fr": "Callisto", "he": "קליסטו"], subtextKey: "prompt_astro_moon_orbit", symbolName: nil, symbolColorName: nil, answer: ["en": "Jupiter", "pl": "Jowisz", "de": "Jupiter", "es": "Júpiter", "fr": "Jupiter", "he": "צדק"], distractorGroup: "planet", level: .medium),
        AstronomyItem(key: "astro_m_5", expression: "Enceladus →", questionText: ["en": "Enceladus", "pl": "Enceladus", "de": "Enceladus", "es": "Encélado", "fr": "Encelade", "he": "אנקלדוס"], subtextKey: "prompt_astro_moon_orbit", symbolName: nil, symbolColorName: nil, answer: ["en": "Saturn", "pl": "Saturn", "de": "Saturn", "es": "Saturno", "fr": "Saturne", "he": "שבתאי"], distractorGroup: "planet", level: .medium),
        AstronomyItem(key: "astro_m_6", expression: "Triton →", questionText: ["en": "Triton", "pl": "Tryton", "de": "Triton", "es": "Tritón", "fr": "Triton", "he": "טריטון"], subtextKey: "prompt_astro_moon_orbit", symbolName: nil, symbolColorName: nil, answer: ["en": "Neptune", "pl": "Neptun", "de": "Neptun", "es": "Neptuno", "fr": "Neptune", "he": "נפטון"], distractorGroup: "planet", level: .medium),
        AstronomyItem(key: "astro_m_7", expression: "Phobos →", questionText: ["en": "Phobos", "pl": "Fobos", "de": "Phobos", "es": "Fobos", "fr": "Phobos", "he": "פובוס"], subtextKey: "prompt_astro_moon_orbit", symbolName: nil, symbolColorName: nil, answer: ["en": "Mars", "pl": "Mars", "de": "Mars", "es": "Marte", "fr": "Mars", "he": "מאדים"], distractorGroup: "planet", level: .medium),
        AstronomyItem(key: "astro_m_8", expression: "Deimos →", questionText: ["en": "Deimos", "pl": "Deimos", "de": "Deimos", "es": "Deimos", "fr": "Déimos", "he": "דימוס"], subtextKey: "prompt_astro_moon_orbit", symbolName: nil, symbolColorName: nil, answer: ["en": "Mars", "pl": "Mars", "de": "Mars", "es": "Marte", "fr": "Mars", "he": "מאדים"], distractorGroup: "planet", level: .medium),
        AstronomyItem(key: "astro_m_9", expression: "Miranda →", questionText: ["en": "Miranda"], subtextKey: "prompt_astro_moon_orbit", symbolName: nil, symbolColorName: nil, answer: ["en": "Uranus", "pl": "Uran", "de": "Uranus", "es": "Urano", "fr": "Uranus", "he": "אורנוס"], distractorGroup: "planet", level: .medium),
        AstronomyItem(key: "astro_m_10", expression: "Titania →", questionText: ["en": "Titania", "pl": "Tytania", "de": "Titania", "es": "Titania", "fr": "Titania", "he": "טיטניה"], subtextKey: "prompt_astro_moon_orbit", symbolName: nil, symbolColorName: nil, answer: ["en": "Uranus", "pl": "Uran", "de": "Uranus", "es": "Urano", "fr": "Uranus", "he": "אורנוס"], distractorGroup: "planet", level: .medium),
        AstronomyItem(key: "astro_m_11", expression: "Charon →", questionText: ["en": "Charon", "pl": "Charon", "de": "Charon", "es": "Caronte", "fr": "Charon", "he": "כארון"], subtextKey: "prompt_astro_moon_orbit", symbolName: nil, symbolColorName: nil, answer: ["en": "Pluto", "pl": "Pluton", "de": "Pluto", "es": "Plutón", "fr": "Pluton", "he": "פלוטו"], distractorGroup: "planet", level: .medium),
        AstronomyItem(key: "astro_m_12", expression: "Largest moon", questionText: ["en": "Largest moon in Solar System", "pl": "Największy księżyc Układu Słonecznego", "de": "Größter Mond des Sonnensystems", "es": "Luna más grande", "fr": "Plus grande lune", "he": "הירח הגדול במערכת השמש"], subtextKey: "prompt_astro_celestial", symbolName: nil, symbolColorName: nil, answer: ["en": "Ganymede", "pl": "Ganimedes", "de": "Ganymed", "es": "Ganímedes", "fr": "Ganymède", "he": "גנימד"], distractorGroup: "moon", level: .medium),
        AstronomyItem(key: "astro_m_13", expression: "Volcanic moon", questionText: ["en": "Most volcanically active moon", "pl": "Najbardziej wulkaniczny księżyc", "de": "Vulkanisch aktivster Mond", "es": "Luna más volcánica", "fr": "Lune la plus volcanique", "he": "הירח הגעשי ביותר"], subtextKey: "prompt_astro_celestial", symbolName: nil, symbolColorName: nil, answer: ["en": "Io", "pl": "Io", "de": "Io", "es": "Ío", "fr": "Io", "he": "איו"], distractorGroup: "moon", level: .medium),
        AstronomyItem(key: "astro_m_14", expression: "Thick atmosphere", questionText: ["en": "Moon with thick N₂ atmosphere", "pl": "Księżyc z gęstą atmosferą", "de": "Mond mit dichter Atmosphäre", "es": "Luna con atmósfera densa", "fr": "Lune à atmosphère dense", "he": "ירח עם אטמוספירה צפופה"], subtextKey: "prompt_astro_celestial", symbolName: nil, symbolColorName: nil, answer: ["en": "Titan", "pl": "Tytan", "de": "Titan", "es": "Titán", "fr": "Titan", "he": "טיטאן"], distractorGroup: "moon", level: .medium),
        AstronomyItem(key: "astro_m_15", expression: "Subsurface ocean", questionText: ["en": "Icy Jovian moon with ocean", "pl": "Lodowy księżyc Jowisza z oceanem", "de": "Eismond des Jupiter mit Ozean", "es": "Luna helada con océano", "fr": "Lune glacée à océan", "he": "ירח קפוא עם אוקיינוס"], subtextKey: "prompt_astro_celestial", symbolName: nil, symbolColorName: nil, answer: ["en": "Europa", "pl": "Europa", "de": "Europa", "es": "Europa", "fr": "Europe", "he": "אירופה"], distractorGroup: "moon", level: .medium),
        AstronomyItem(key: "astro_m_16", expression: "Ceres", questionText: ["en": "Largest Asteroid Belt dwarf planet", "pl": "Planeta karłowata w pasie planetoid", "de": "Zwergplanet im Asteroidengürtel", "es": "Planeta enano del cinturón", "fr": "Planète naine des astéroïdes", "he": "כוכב לכת ננסי בחגורת האסטרואידים"], subtextKey: "prompt_astro_celestial", symbolName: nil, symbolColorName: nil, answer: ["en": "Ceres", "pl": "Ceres", "de": "Ceres", "es": "Ceres", "fr": "Cérès", "he": "קרס"], distractorGroup: "dwarf", level: .medium),
        AstronomyItem(key: "astro_m_17", expression: "Pluto", questionText: ["en": "Heart-shaped glacier dwarf planet", "pl": "Planeta karłowata z sercem", "de": "Zwergplanet mit Herzgletscher", "es": "Planeta enano con glaciar corazón", "fr": "Planète naine au cœur glacé", "he": "כוכב לכת ננסי עם קרחון לב"], subtextKey: "prompt_astro_celestial", symbolName: nil, symbolColorName: nil, answer: ["en": "Pluto", "pl": "Pluton", "de": "Pluto", "es": "Plutón", "fr": "Pluton", "he": "פלוטו"], distractorGroup: "dwarf", level: .medium),

        // Hard (18): Brightest Stars, Constellations & Phenomena
        AstronomyItem(key: "astro_h_0", expression: "Sirius", questionText: ["en": "Brightest star in night sky", "pl": "Najjaśniejsza gwiazda nocnego nieba", "de": "Hellster Stern am Nachthimmel", "es": "Estrella más brillante", "fr": "Étoile la plus brillante", "he": "הכוכב הבהיר בשמי הלילה"], subtextKey: "prompt_astro_stars_const", symbolName: "star.fill", symbolColorName: "YELLOW", answer: ["en": "Sirius", "pl": "Syriusz", "de": "Sirius", "es": "Sirio", "fr": "Sirius", "he": "סיריוס"], distractorGroup: "star", level: .hard),
        AstronomyItem(key: "astro_h_1", expression: "Polaris", questionText: ["en": "North Star (Ursa Minor)", "pl": "Gwiazda Polarna", "de": "Polarstern", "es": "Estrella Polar", "fr": "Étoile polaire", "he": "כוכב הצפון"], subtextKey: "prompt_astro_stars_const", symbolName: "star.fill", symbolColorName: "CYAN", answer: ["en": "Polaris", "pl": "Gwiazda Polarna", "de": "Polaris", "es": "Polaris", "fr": "Polaris", "he": "פולאריס"], distractorGroup: "star", level: .hard),
        AstronomyItem(key: "astro_h_2", expression: "Proxima Centauri", questionText: ["en": "Closest star to Sun", "pl": "Najbliższa gwiazda poza Słońcem", "de": "Nächster Stern zur Sonne", "es": "Estrella más cercana al Sol", "fr": "Étoile la plus proche", "he": "הכוכב הקרוב ביותר לשמש"], subtextKey: "prompt_astro_stars_const", symbolName: nil, symbolColorName: nil, answer: ["en": "Proxima Centauri", "pl": "Proxima Centauri", "de": "Proxima Centauri", "es": "Próxima Centauri", "fr": "Proxima du Centaure", "he": "פרוקסימה קנטאורי"], distractorGroup: "star", level: .hard),
        AstronomyItem(key: "astro_h_3", expression: "Betelgeuse", questionText: ["en": "Red supergiant in Orion", "pl": "Czerwony nadolbrzym w Orionie", "de": "Roter Überriese im Orion", "es": "Supergigante roja en Orión", "fr": "Supergéante rouge d'Orion", "he": "על-ענק אדום באוריון"], subtextKey: "prompt_astro_stars_const", symbolName: nil, symbolColorName: nil, answer: ["en": "Betelgeuse", "pl": "Betelgeza", "de": "Beteigeuze", "es": "Betelgeuse", "fr": "Bételgeuse", "he": "ביטלג'וז"], distractorGroup: "star", level: .hard),
        AstronomyItem(key: "astro_h_4", expression: "Rigel", questionText: ["en": "Blue supergiant in Orion", "pl": "Błękitny nadolbrzym w Orionie", "de": "Blauer Überriese im Orion", "es": "Supergigante azul en Orión", "fr": "Supergéante bleue d'Orion", "he": "על-ענק כחול באוריון"], subtextKey: "prompt_astro_stars_const", symbolName: nil, symbolColorName: nil, answer: ["en": "Rigel", "pl": "Rigel", "de": "Rigel", "es": "Rigel", "fr": "Rigel", "he": "ריג'ל"], distractorGroup: "star", level: .hard),
        AstronomyItem(key: "astro_h_5", expression: "Vega", questionText: ["en": "Brightest star in Lyra", "pl": "Najjaśniejsza gwiazda w Lutni", "de": "Hellster Stern der Leier", "es": "Estrella más brillante de Lira", "fr": "Étoile la plus brillante de la Lyre", "he": "הכוכב הבהיר בנבל"], subtextKey: "prompt_astro_stars_const", symbolName: nil, symbolColorName: nil, answer: ["en": "Vega", "pl": "Wega", "de": "Wega", "es": "Vega", "fr": "Véga", "he": "וגה"], distractorGroup: "star", level: .hard),
        AstronomyItem(key: "astro_h_6", expression: "Antares", questionText: ["en": "Red heart of Scorpius", "pl": "Serce Skorpiona (czerwona gwiazda)", "de": "Herz des Skorpions", "es": "Corazón de Escorpio", "fr": "Cœur du Scorpion", "he": "לב העקרב"], subtextKey: "prompt_astro_stars_const", symbolName: nil, symbolColorName: nil, answer: ["en": "Antares", "pl": "Antares", "de": "Antares", "es": "Antares", "fr": "Antarès", "he": "אנטארס"], distractorGroup: "star", level: .hard),
        AstronomyItem(key: "astro_h_7", expression: "Orion", questionText: ["en": "The Hunter constellation (3-star belt)", "pl": "Gwiazdozbiór z pasem 3 gwiazd", "de": "Sternbild des Jägers (Gürtel)", "es": "Constelación del Cazador", "fr": "Constellation du Chasseur", "he": "קבוצת הצייד (חגורה של 3 כוכבים)"], subtextKey: "prompt_astro_stars_const", symbolName: "sparkles", symbolColorName: "INDIGO", answer: ["en": "Orion", "pl": "Orion", "de": "Orion", "es": "Orión", "fr": "Orion", "he": "אוריון"], distractorGroup: "constellation", level: .hard),
        AstronomyItem(key: "astro_h_8", expression: "Ursa Major", questionText: ["en": "Constellation with Big Dipper", "pl": "Gwiazdozbiór z Wielkim Wozem", "de": "Sternbild Großer Wagen", "es": "Osa Mayor", "fr": "Grande Ourse", "he": "הדובה הגדולה"], subtextKey: "prompt_astro_stars_const", symbolName: nil, symbolColorName: nil, answer: ["en": "Ursa Major", "pl": "Wielka Niedźwiedzica", "de": "Großer Bär", "es": "Osa Mayor", "fr": "Grande Ourse", "he": "הדובה הגדולה"], distractorGroup: "constellation", level: .hard),
        AstronomyItem(key: "astro_h_9", expression: "Cassiopeia", questionText: ["en": "W-shaped constellation", "pl": "Gwiazdozbiór w kształcie litery W", "de": "W-förmiges Sternbild", "es": "Constelación en forma de W", "fr": "Constellation en forme de W", "he": "קבוצה בצורת האות W"], subtextKey: "prompt_astro_stars_const", symbolName: nil, symbolColorName: nil, answer: ["en": "Cassiopeia", "pl": "Kasjopeja", "de": "Kassiopeia", "es": "Casiopea", "fr": "Cassiopée", "he": "קסיופאה"], distractorGroup: "constellation", level: .hard),
        AstronomyItem(key: "astro_h_10", expression: "Crux", questionText: ["en": "Smallest constellation (Southern Cross)", "pl": "Najmniejszy gwiazdozbiór nieba", "de": "Kleinstes Sternbild (Kreuz des Südens)", "es": "Constelación más pequeña", "fr": "Plus petite constellation", "he": "הקבוצה הקטנה בשמיים"], subtextKey: "prompt_astro_stars_const", symbolName: nil, symbolColorName: nil, answer: ["en": "Crux (Southern Cross)", "pl": "Krzyż Południa", "de": "Kreuz des Südens", "es": "Cruz del Sur", "fr": "Croix du Sud", "he": "הצלב הדרומי"], distractorGroup: "constellation", level: .hard),
        AstronomyItem(key: "astro_h_11", expression: "Andromeda", questionText: ["en": "Nearest major spiral galaxy", "pl": "Najbliższa wielka galaktyka spiralna", "de": "Nächste große Spiralgalaxie", "es": "Galaxia espiral más cercana", "fr": "Galaxie spirale la plus proche", "he": "הגלקסיה הספירלית הקרובה"], subtextKey: "prompt_astro_stars_const", symbolName: nil, symbolColorName: nil, answer: ["en": "Andromeda", "pl": "Andromeda", "de": "Andromeda", "es": "Andrómeda", "fr": "Andromède", "he": "אנדרומדה"], distractorGroup: "galaxy_phenom", level: .hard),
        AstronomyItem(key: "astro_h_12", expression: "Milky Way", questionText: ["en": "Our home galaxy", "pl": "Nasza galaktyka", "de": "Unsere Heimatgalaxie", "es": "Nuestra galaxia", "fr": "Notre galaxie", "he": "הגלקסיה שלנו"], subtextKey: "prompt_astro_stars_const", symbolName: nil, symbolColorName: nil, answer: ["en": "Milky Way", "pl": "Droga Mleczna", "de": "Milchstraße", "es": "Vía Láctea", "fr": "Voie lactée", "he": "שביל החלב"], distractorGroup: "galaxy_phenom", level: .hard),
        AstronomyItem(key: "astro_h_13", expression: "Solar eclipse", questionText: ["en": "Moon passes between Sun and Earth", "pl": "Księżyc między Słońcem a Ziemią", "de": "Mond zwischen Sonne und Erde", "es": "La Luna entre el Sol y la Tierra", "fr": "Lune entre Soleil et Terre", "he": "הירח בין השמש לכדור הארץ"], subtextKey: "prompt_astro_stars_const", symbolName: nil, symbolColorName: nil, answer: ["en": "Solar eclipse", "pl": "Zaćmienie Słońca", "de": "Sonnenfinsternis", "es": "Eclipse solar", "fr": "Éclipse solaire", "he": "ליקוי חמה"], distractorGroup: "galaxy_phenom", level: .hard),
        AstronomyItem(key: "astro_h_14", expression: "Lunar eclipse", questionText: ["en": "Earth's shadow falls on Moon", "pl": "Cień Ziemi pada na Księżyc", "de": "Erdschatten fällt auf den Mond", "es": "Sombra de la Tierra en la Luna", "fr": "Ombre de la Terre sur la Lune", "he": "צל כדור הארץ על הירח"], subtextKey: "prompt_astro_stars_const", symbolName: nil, symbolColorName: nil, answer: ["en": "Lunar eclipse", "pl": "Zaćmienie Księżyca", "de": "Mondfinsternis", "es": "Eclipse lunar", "fr": "Éclipse lunaire", "he": "ליקוי ירח"], distractorGroup: "galaxy_phenom", level: .hard),
        AstronomyItem(key: "astro_h_15", expression: "Halley's Comet", questionText: ["en": "Famous ~76-year periodic comet", "pl": "Słynna kometa (~76 lat)", "de": "Berühmter ~76-Jahres-Komet", "es": "Cometa de ~76 años", "fr": "Comète de ~76 ans", "he": "שביט מחזורי (~76 שנים)"], subtextKey: "prompt_astro_stars_const", symbolName: nil, symbolColorName: nil, answer: ["en": "Halley's Comet", "pl": "Kometa Halleya", "de": "Halleyscher Komet", "es": "Cometa Halley", "fr": "Comète de Halley", "he": "שביט האלי"], distractorGroup: "galaxy_phenom", level: .hard),
        AstronomyItem(key: "astro_h_16", expression: "Aurora", questionText: ["en": "Polar sky glow from solar wind", "pl": "Świecenie nieba od wiatru słonecznego", "de": "Polarlicht durch Sonnenwind", "es": "Brillo polar por viento solar", "fr": "Lueur polaire due au vent solaire", "he": "זוהר הקוטב מרוח השמש"], subtextKey: "prompt_astro_stars_const", symbolName: nil, symbolColorName: nil, answer: ["en": "Aurora", "pl": "Zorza polarna", "de": "Polarlicht", "es": "Aurora polar", "fr": "Aurore polaire", "he": "זוהר הקוטב"], distractorGroup: "galaxy_phenom", level: .hard),
        AstronomyItem(key: "astro_h_17", expression: "8 min 20 s", questionText: ["en": "Sunlight travel time to Earth", "pl": "Czas lotu światła ze Słońca", "de": "Laufzeit des Sonnenlichts", "es": "Tiempo de luz del Sol a la Tierra", "fr": "Temps lumière Soleil-Terre", "he": "זמן הגעת אור השמש לכדור הארץ"], subtextKey: "prompt_astro_stars_const", symbolName: nil, symbolColorName: nil, answer: ["en": "~8 min 20 s", "pl": "~8 min 20 s", "de": "~8 min 20 s", "es": "~8 min 20 s", "fr": "~8 min 20 s", "he": "~8 דק' ו-20 שנ'"], distractorGroup: "time_dist", level: .hard),

        // Ultimate (18): Astronomical Units & Landmark Space Missions
        AstronomyItem(key: "astro_u_0", expression: "1 AU", questionText: ["en": "1 AU (Astronomical Unit)"], subtextKey: "prompt_astro_missions_units", symbolName: nil, symbolColorName: nil, answer: ["en": "Earth–Sun distance (~150M km)", "pl": "Odległość Ziemia–Słońce (~150 mln km)", "de": "Entfernung Erde–Sonne (~150 Mio. km)", "es": "Distancia Tierra–Sol (~150M km)", "fr": "Distance Terre–Soleil (~150M km)", "he": "מרחק ארץ–שמש (~150 מ' ק\"מ)"], distractorGroup: "unit", level: .ultimate),
        AstronomyItem(key: "astro_u_1", expression: "1 ly", questionText: ["en": "1 light-year (ly)", "pl": "1 rok świetlny", "de": "1 Lichtjahr", "es": "1 año luz", "fr": "1 année-lumière", "he": "1 שנת אור"], subtextKey: "prompt_astro_missions_units", symbolName: nil, symbolColorName: nil, answer: ["en": "~9.46 × 10¹² km", "pl": "~9,46 × 10¹² km", "de": "~9,46 × 10¹² km", "es": "~9,46 × 10¹² km", "fr": "~9,46 × 10¹² km", "he": "~9.46 × 10¹² ק\"מ"], distractorGroup: "unit", level: .ultimate),
        AstronomyItem(key: "astro_u_2", expression: "1 pc", questionText: ["en": "1 parsec (pc)", "pl": "1 parsek (pc)", "de": "1 Parsec (pc)", "es": "1 pársec (pc)", "fr": "1 parsec (pc)", "he": "1 פארסק (pc)"], subtextKey: "prompt_astro_missions_units", symbolName: nil, symbolColorName: nil, answer: ["en": "~3.26 light-years", "pl": "~3,26 roku świetlnego", "de": "~3,26 Lichtjahre", "es": "~3,26 años luz", "fr": "~3,26 années-lumière", "he": "~3.26 שנות אור"], distractorGroup: "unit", level: .ultimate),
        AstronomyItem(key: "astro_u_3", expression: "Apollo 11", questionText: ["en": "First crewed Moon landing (1969)", "pl": "Pierwsze lądowanie ludzi na Księżycu (1969)", "de": "Erste bemannte Mondlandung (1969)", "es": "Primer alunizaje tripulado (1969)", "fr": "Premier alunissage habité (1969)", "he": "נחיתת האדם הראשונה על הירח (1969)"], subtextKey: "prompt_astro_missions_units", symbolName: nil, symbolColorName: nil, answer: ["en": "Apollo 11", "pl": "Apollo 11", "de": "Apollo 11", "es": "Apolo 11", "fr": "Apollo 11", "he": "אפולו 11"], distractorGroup: "mission", level: .ultimate),
        AstronomyItem(key: "astro_u_4", expression: "Sputnik 1", questionText: ["en": "First artificial satellite (1957)", "pl": "Pierwszy sztuczny satelita (1957)", "de": "Erster künstlicher Satellit (1957)", "es": "Primer satélite artificial (1957)", "fr": "Premier satellite artificiel (1957)", "he": "הלוויין המלאכותי הראשון (1957)"], subtextKey: "prompt_astro_missions_units", symbolName: nil, symbolColorName: nil, answer: ["en": "Sputnik 1", "pl": "Sputnik 1", "de": "Sputnik 1", "es": "Sputnik 1", "fr": "Spoutnik 1", "he": "ספוטניק 1"], distractorGroup: "mission", level: .ultimate),
        AstronomyItem(key: "astro_u_5", expression: "Vostok 1", questionText: ["en": "First human in space (1961)", "pl": "Pierwszy człowiek w kosmosie (1961)", "de": "Erster Mensch im All (1961)", "es": "Primer humano en el espacio (1961)", "fr": "Premier humain dans l'espace (1961)", "he": "האדם הראשון בחלל (1961)"], subtextKey: "prompt_astro_missions_units", symbolName: nil, symbolColorName: nil, answer: ["en": "Yuri Gagarin", "pl": "Jurij Gagarin", "de": "Juri Gagarin", "es": "Yuri Gagarin", "fr": "Youri Gagarine", "he": "יורי גגארין"], distractorGroup: "astronaut", level: .ultimate),
        AstronomyItem(key: "astro_u_6", expression: "Voyager 1", questionText: ["en": "Farthest human-made probe (interstellar)", "pl": "Najdalsza sonda kosmiczna", "de": "Fernste Raumsonde (interstellar)", "es": "Sonda más lejana", "fr": "Sonde la plus lointaine", "he": "הגשושית הרחוקה ביותר"], subtextKey: "prompt_astro_missions_units", symbolName: nil, symbolColorName: nil, answer: ["en": "Voyager 1", "pl": "Voyager 1", "de": "Voyager 1", "es": "Voyager 1", "fr": "Voyager 1", "he": "וויאג'ר 1"], distractorGroup: "mission", level: .ultimate),
        AstronomyItem(key: "astro_u_7", expression: "James Webb", questionText: ["en": "Infrared space telescope at L2 (2021)", "pl": "Kosmiczny teleskop podczerwieni w L2", "de": "Infrarot-Weltraumteleskop am L2", "es": "Telescopio infrarrojo en L2", "fr": "Télescope infrarouge au point L2", "he": "טלסקופ אינפרה-אדום ב-L2"], subtextKey: "prompt_astro_missions_units", symbolName: nil, symbolColorName: nil, answer: ["en": "James Webb (JWST)", "pl": "James Webb (JWST)", "de": "James Webb (JWST)", "es": "James Webb (JWST)", "fr": "James Webb (JWST)", "he": "ג'יימס ווב (JWST)"], distractorGroup: "mission", level: .ultimate),
        AstronomyItem(key: "astro_u_8", expression: "Hubble", questionText: ["en": "Iconic 1990 optical space telescope", "pl": "Słynny teleskop optyczny z 1990 r.", "de": "Optisches Weltraumteleskop (1990)", "es": "Telescopio espacial óptico (1990)", "fr": "Télescope spatial optique (1990)", "he": "טלסקופ החלל האופטי מ-1990"], subtextKey: "prompt_astro_missions_units", symbolName: nil, symbolColorName: nil, answer: ["en": "Hubble", "pl": "Hubble", "de": "Hubble", "es": "Hubble", "fr": "Hubble", "he": "האבל"], distractorGroup: "mission", level: .ultimate),
        AstronomyItem(key: "astro_u_9", expression: "Cassini", questionText: ["en": "Orbiter that studied Saturn (2004–2017)", "pl": "Sonda badająca Saturna (2004–2017)", "de": "Saturn-Orbiter (2004–2017)", "es": "Orbitador de Saturno (2004–2017)", "fr": "Sonde autour de Saturne", "he": "המקפת שחקרה את שבתאי"], subtextKey: "prompt_astro_missions_units", symbolName: nil, symbolColorName: nil, answer: ["en": "Cassini", "pl": "Cassini", "de": "Cassini", "es": "Cassini", "fr": "Cassini", "he": "קאסיני"], distractorGroup: "mission", level: .ultimate),
        AstronomyItem(key: "astro_u_10", expression: "New Horizons", questionText: ["en": "First flyby of Pluto (2015)", "pl": "Pierwszy przelot obok Plutona (2015)", "de": "Erster Vorbeiflug an Pluto (2015)", "es": "Primer sobrevuelo a Plutón (2015)", "fr": "Premier survol de Pluton (2015)", "he": "הטיסה הראשונה ליד פלוטו (2015)"], subtextKey: "prompt_astro_missions_units", symbolName: nil, symbolColorName: nil, answer: ["en": "New Horizons", "pl": "New Horizons", "de": "New Horizons", "es": "New Horizons", "fr": "New Horizons", "he": "ניו הורייזונס"], distractorGroup: "mission", level: .ultimate),
        AstronomyItem(key: "astro_u_11", expression: "Ingenuity", questionText: ["en": "First powered flight on Mars", "pl": "Pierwszy lot śmigłowca na Marsie", "de": "Erster Motorflug auf dem Mars", "es": "Primer vuelo en Marte", "fr": "Premier vol sur Mars", "he": "הטיסה הממונעת הראשונה במאדים"], subtextKey: "prompt_astro_missions_units", symbolName: nil, symbolColorName: nil, answer: ["en": "Ingenuity", "pl": "Ingenuity", "de": "Ingenuity", "es": "Ingenuity", "fr": "Ingenuity", "he": "אינג'נואיטי"], distractorGroup: "mission", level: .ultimate),
        AstronomyItem(key: "astro_u_12", expression: "Rosetta", questionText: ["en": "ESA probe that orbited comet 67P", "pl": "Sonda ESA badająca kometę 67P", "de": "ESA-Sonde am Kometen 67P", "es": "Sonda de la ESA en el cometa 67P", "fr": "Sonde ESA de la comète 67P", "he": "גשושית ESA בשביט 67P"], subtextKey: "prompt_astro_missions_units", symbolName: nil, symbolColorName: nil, answer: ["en": "Rosetta", "pl": "Rosetta", "de": "Rosetta", "es": "Rosetta", "fr": "Rosetta", "he": "רוזטה"], distractorGroup: "mission", level: .ultimate),
        AstronomyItem(key: "astro_u_13", expression: "Parker Probe", questionText: ["en": "Fastest spacecraft; touches Sun's corona", "pl": "Najszybsza sonda; bada koronę Słońca", "de": "Schnellste Sonde in der Sonnenkorona", "es": "Sonda más rápida hacia el Sol", "fr": "Sonde solaire la plus rapide", "he": "החללית המהירה ביותר החוקרת את השמש"], subtextKey: "prompt_astro_missions_units", symbolName: nil, symbolColorName: nil, answer: ["en": "Parker Solar Probe", "pl": "Parker Solar Probe", "de": "Parker Solar Probe", "es": "Parker Solar Probe", "fr": "Parker Solar Probe", "he": "פארקר סולאר פרוב"], distractorGroup: "mission", level: .ultimate),
        AstronomyItem(key: "astro_u_14", expression: "ISS (~400 km)", questionText: ["en": "ISS orbital altitude", "pl": "Wysokość orbity ISS", "de": "Bahnhöhe der ISS", "es": "Altitud orbital de la EEI", "fr": "Altitude orbitale de l'ISS", "he": "גובה המסלול של תחנת החלל הבינלאומית"], subtextKey: "prompt_astro_missions_units", symbolName: nil, symbolColorName: nil, answer: ["en": "~400 km", "pl": "~400 km", "de": "~400 km", "es": "~400 km", "fr": "~400 km", "he": "~400 ק\"מ"], distractorGroup: "time_dist", level: .ultimate),
        AstronomyItem(key: "astro_u_15", expression: "Kuiper Belt", questionText: ["en": "Icy ring beyond Neptune (30–50 AU)", "pl": "Pas lodowych ciał za Neptunem", "de": "Eisgürtel jenseits von Neptun", "es": "Cinturón helado tras Neptuno", "fr": "Ceinture glacée après Neptune", "he": "חגורת גופי קרח מעבר לנפטון"], subtextKey: "prompt_astro_missions_units", symbolName: nil, symbolColorName: nil, answer: ["en": "Kuiper Belt", "pl": "Pas Kuipera", "de": "Kuipergürtel", "es": "Cinturón de Kuiper", "fr": "Ceinture de Kuiper", "he": "חגורת קויפר"], distractorGroup: "region", level: .ultimate),
        AstronomyItem(key: "astro_u_16", expression: "Oort Cloud", questionText: ["en": "Spherical shell of icy comets at edge", "pl": "Zewnętrzna sfera komet Układu Słonecznego", "de": "Äußerste Kugelschale der Kometen", "es": "Nube esférica exterior de cometas", "fr": "Nuage sphérique externe de comètes", "he": "ענן כדורי חיצוני של שביטים"], subtextKey: "prompt_astro_missions_units", symbolName: nil, symbolColorName: nil, answer: ["en": "Oort Cloud", "pl": "Obłok Oorta", "de": "Oortsche Wolke", "es": "Nube de Oort", "fr": "Nuage d'Oort", "he": "ענן אורט"], distractorGroup: "region", level: .ultimate),
        AstronomyItem(key: "astro_u_17", expression: "Neil Armstrong", questionText: ["en": "First person to walk on the Moon", "pl": "Pierwszy człowiek na Księżycu", "de": "Erster Mensch auf dem Mond", "es": "Primer humano en pisar la Luna", "fr": "Premier homme sur la Lune", "he": "האדם הראשון שצעד על הירח"], subtextKey: "prompt_astro_missions_units", symbolName: nil, symbolColorName: nil, answer: ["en": "Neil Armstrong", "pl": "Neil Armstrong", "de": "Neil Armstrong", "es": "Neil Armstrong", "fr": "Neil Armstrong", "he": "ניל ארמסטרונג"], distractorGroup: "astronaut", level: .ultimate),

        // Godlike (18): Astrophysics, Spectral Classes & Deep Sky
        AstronomyItem(key: "astro_g_0", expression: "O B A F G K M", questionText: ["en": "Hottest to coolest star classes", "pl": "Klasy widmowe gwiazd (od najgorętszych)", "de": "Spektralklassen (heiß → kühl)", "es": "Clases espectrales (caliente → fría)", "fr": "Classes spectrales (chaud → froid)", "he": "מחלקות ספקטרליות (חם לקר)"], subtextKey: "prompt_astro_astrophysics", symbolName: nil, symbolColorName: nil, answer: ["en": "O B A F G K M", "pl": "O B A F G K M", "de": "O B A F G K M", "es": "O B A F G K M", "fr": "O B A F G K M", "he": "O B A F G K M"], distractorGroup: "spectral_seq", level: .godlike),
        AstronomyItem(key: "astro_g_1", expression: "Sun spectral class", questionText: ["en": "Sun's spectral class", "pl": "Typ widmowy Słońca", "de": "Spektralklasse der Sonne", "es": "Clase espectral del Sol", "fr": "Classe spectrale du Soleil", "he": "הסיווג הספקטרלי של השמש"], subtextKey: "prompt_astro_astrophysics", symbolName: nil, symbolColorName: nil, answer: ["en": "G2V", "pl": "G2V", "de": "G2V", "es": "G2V", "fr": "G2V", "he": "G2V"], distractorGroup: "spectral_class", level: .godlike),
        AstronomyItem(key: "astro_g_2", expression: "M31", questionText: ["en": "Messier 31 (M31)", "pl": "Obiekt Messiera M31", "de": "Messier 31 (M31)", "es": "Messier 31 (M31)", "fr": "Messier 31 (M31)", "he": "מסייה 31 (M31)"], subtextKey: "prompt_astro_astrophysics", symbolName: nil, symbolColorName: nil, answer: ["en": "Andromeda Galaxy", "pl": "Galaktyka Andromedy", "de": "Andromedagalaxie", "es": "Galaxia de Andrómeda", "fr": "Galaxie d'Andromède", "he": "גלקסיית אנדרומדה"], distractorGroup: "messier", level: .godlike),
        AstronomyItem(key: "astro_g_3", expression: "M42", questionText: ["en": "Messier 42 (M42)", "pl": "Obiekt Messiera M42", "de": "Messier 42 (M42)", "es": "Messier 42 (M42)", "fr": "Messier 42 (M42)", "he": "מסייה 42 (M42)"], subtextKey: "prompt_astro_astrophysics", symbolName: nil, symbolColorName: nil, answer: ["en": "Orion Nebula", "pl": "Mgławica Oriona", "de": "Orionnebel", "es": "Nebulosa de Orión", "fr": "Nébuleuse d'Orion", "he": "ערפילית אוריון"], distractorGroup: "messier", level: .godlike),
        AstronomyItem(key: "astro_g_4", expression: "M1", questionText: ["en": "Messier 1 (M1)", "pl": "Obiekt Messiera M1", "de": "Messier 1 (M1)", "es": "Messier 1 (M1)", "fr": "Messier 1 (M1)", "he": "מסייה 1 (M1)"], subtextKey: "prompt_astro_astrophysics", symbolName: nil, symbolColorName: nil, answer: ["en": "Crab Nebula", "pl": "Mgławica Krab", "de": "Krebsnebel", "es": "Nebulosa del Cangrejo", "fr": "Nébuleuse du Crabe", "he": "ערפילית הסרטן"], distractorGroup: "messier", level: .godlike),
        AstronomyItem(key: "astro_g_5", expression: "M45", questionText: ["en": "Messier 45 (M45)", "pl": "Obiekt Messiera M45", "de": "Messier 45 (M45)", "es": "Messier 45 (M45)", "fr": "Messier 45 (M45)", "he": "מסייה 45 (M45)"], subtextKey: "prompt_astro_astrophysics", symbolName: nil, symbolColorName: nil, answer: ["en": "Pleiades", "pl": "Plejady", "de": "Plejaden", "es": "Pléyades", "fr": "Pléiades", "he": "הפליאדות"], distractorGroup: "messier", level: .godlike),
        AstronomyItem(key: "astro_g_6", expression: "Sagittarius A*", questionText: ["en": "Sagittarius A*", "pl": "Sagittarius A*", "de": "Sagittarius A*", "es": "Sagitario A*", "fr": "Sagittarius A*", "he": "קשת A*"], subtextKey: "prompt_astro_astrophysics", symbolName: nil, symbolColorName: nil, answer: ["en": "Milky Way central black hole", "pl": "Czarna dziura w centrum Drogi Mlecznej", "de": "Schwarzes Loch der Milchstraße", "es": "Agujero negro central de la Vía Láctea", "fr": "Trou noir central de la Voie lactée", "he": "החור השחור במרכז שביל החלב"], distractorGroup: "astro_concept", level: .godlike),
        AstronomyItem(key: "astro_g_7", expression: "1.44 M☉", questionText: ["en": "Chandrasekhar limit (white dwarf max)", "pl": "Granica Chandrasekhara", "de": "Chandrasekhar-Grenze", "es": "Límite de Chandrasekhar", "fr": "Limite de Chandrasekhar", "he": "גבול צ'נדראסקר"], subtextKey: "prompt_astro_astrophysics", symbolName: nil, symbolColorName: nil, answer: ["en": "~1.44 solar masses", "pl": "~1,44 masy Słońca", "de": "~1,44 Sonnenmassen", "es": "~1,44 masas solares", "fr": "~1,44 masse solaire", "he": "~1.44 מסות שמש"], distractorGroup: "astro_value", level: .godlike),
        AstronomyItem(key: "astro_g_8", expression: "11.2 km/s", questionText: ["en": "Earth's escape velocity", "pl": "Druga prędkość kosmiczna (Ziemia)", "de": "Fluchtgeschwindigkeit der Erde", "es": "Velocidad de escape terrestre", "fr": "Vitesse de libération terrestre", "he": "מהירות המילוט של כדור הארץ"], subtextKey: "prompt_astro_astrophysics", symbolName: nil, symbolColorName: nil, answer: ["en": "11.2 km/s", "pl": "11,2 km/s", "de": "11,2 km/s", "es": "11,2 km/s", "fr": "11,2 km/s", "he": "11.2 ק\"מ/שנ'"], distractorGroup: "astro_value", level: .godlike),
        AstronomyItem(key: "astro_g_9", expression: "7.9 km/s", questionText: ["en": "First cosmic velocity (Earth LEO)", "pl": "Pierwsza prędkość kosmiczna (Ziemia)", "de": "Erste kosmische Geschwindigkeit", "es": "Primera velocidad cósmica", "fr": "Première vitesse cosmique", "he": "המהירות הקוסמית הראשונה"], subtextKey: "prompt_astro_astrophysics", symbolName: nil, symbolColorName: nil, answer: ["en": "7.9 km/s", "pl": "7,9 km/s", "de": "7,9 km/s", "es": "7,9 km/s", "fr": "7,9 km/s", "he": "7.9 ק\"מ/שנ'"], distractorGroup: "astro_value", level: .godlike),
        AstronomyItem(key: "astro_g_10", expression: "13.8 Gyr", questionText: ["en": "Estimated age of the Universe", "pl": "Wiek Wszechświata", "de": "Alter des Universums", "es": "Edad del universo", "fr": "Âge de l'Univers", "he": "גיל היקום המוערך"], subtextKey: "prompt_astro_astrophysics", symbolName: nil, symbolColorName: nil, answer: ["en": "~13.8 billion years", "pl": "~13,8 mld lat", "de": "~13,8 Mrd. Jahre", "es": "~13.800M años", "fr": "~13,8 Md d'années", "he": "~13.8 מיליארד שנה"], distractorGroup: "astro_value", level: .godlike),
        AstronomyItem(key: "astro_g_11", expression: "2.73 K", questionText: ["en": "Cosmic Microwave Background temp", "pl": "Temperatura mikrofalowego promieniowania tła", "de": "Temperatur der Hintergrundstrahlung", "es": "Temperatura del fondo cósmico", "fr": "Température du fond diffus cosmologique", "he": "טמפרטורת קרינת הרקע הקוסמית"], subtextKey: "prompt_astro_astrophysics", symbolName: nil, symbolColorName: nil, answer: ["en": "2.73 K", "pl": "2,73 K", "de": "2,73 K", "es": "2,73 K", "fr": "2,73 K", "he": "2.73 K"], distractorGroup: "astro_value", level: .godlike),
        AstronomyItem(key: "astro_g_12", expression: "H → He", questionText: ["en": "Main energy source in Sun's core", "pl": "Źródło energii w jądrze Słońca", "de": "Energiequelle im Sonnenkern", "es": "Fuente de energía del Sol", "fr": "Source d'énergie du Soleil", "he": "מקור האנרגיה בליבת השמש"], subtextKey: "prompt_astro_astrophysics", symbolName: nil, symbolColorName: nil, answer: ["en": "Hydrogen fusion to Helium", "pl": "Synteza wodoru w hel", "de": "Kernfusion H → He", "es": "Fusión de hidrógeno en helio", "fr": "Fusion hydrogène → hélium", "he": "היתוך מימן להליום"], distractorGroup: "astro_concept", level: .godlike),
        AstronomyItem(key: "astro_g_13", expression: "Event horizon", questionText: ["en": "Point of no return around black hole", "pl": "Granica bez powrotu czarnej dziury", "de": "Grenze eines Schwarzen Lochs", "es": "Límite sin retorno de agujero negro", "fr": "Limite d'un trou noir", "he": "גבול האל-חזור של חור שחור"], subtextKey: "prompt_astro_astrophysics", symbolName: nil, symbolColorName: nil, answer: ["en": "Event horizon", "pl": "Horyzont zdarzeń", "de": "Ereignishorizont", "es": "Horizonte de sucesos", "fr": "Horizon des événements", "he": "אופק האירועים"], distractorGroup: "astro_concept", level: .godlike),
        AstronomyItem(key: "astro_g_14", expression: "Redshift", questionText: ["en": "Stretching of light from receding galaxies", "pl": "Wydłużanie fali światła oddalających się galaktyk", "de": "Lichtdehnung entfernter Galaxien", "es": "Desplazamiento de luz al alejarse", "fr": "Décalage de la lumière qui s'éloigne", "he": "התארכות גל מאובייקטים מתרחקים"], subtextKey: "prompt_astro_astrophysics", symbolName: nil, symbolColorName: nil, answer: ["en": "Cosmological redshift", "pl": "Przesunięcie ku czerwieni", "de": "Rotverschiebung", "es": "Corrimiento al rojo", "fr": "Décalage vers le rouge", "he": "הסחה לאדום"], distractorGroup: "astro_concept", level: .godlike),
        AstronomyItem(key: "astro_g_15", expression: "Pulsar", questionText: ["en": "Rapidly spinning magnetized neutron star", "pl": "Szybko rotująca namagnesowana gwiazda neutronowa", "de": "Schnell rotierender Neutronenstern", "es": "Estrella de neutrones pulsante", "fr": "Étoile à neutrons en rotation rapide", "he": "כוכב נייטרונים מסתובב הפולט קרינה"], subtextKey: "prompt_astro_astrophysics", symbolName: nil, symbolColorName: nil, answer: ["en": "Pulsar", "pl": "Pulsar", "de": "Pulsar", "es": "Púlsar", "fr": "Pulsar", "he": "פולסר"], distractorGroup: "astro_concept", level: .godlike),
        AstronomyItem(key: "astro_g_16", expression: "4.24 ly", questionText: ["en": "Distance to Proxima Centauri", "pl": "Odległość do Proxima Centauri", "de": "Entfernung zu Proxima Centauri", "es": "Distancia a Próxima Centauri", "fr": "Distance de Proxima du Centaure", "he": "המרחק לפרוקסימה קנטאורי"], subtextKey: "prompt_astro_astrophysics", symbolName: nil, symbolColorName: nil, answer: ["en": "~4.24 light-years", "pl": "~4,24 roku świetlnego", "de": "~4,24 Lichtjahre", "es": "~4,24 años luz", "fr": "~4,24 années-lumière", "he": "~4.24 שנות אור"], distractorGroup: "time_dist", level: .godlike),
        AstronomyItem(key: "astro_g_17", expression: "Kepler's 3rd law", questionText: ["en": "\u{2066}Orbital period P & semi-major axis a\u{2069}"], subtextKey: "prompt_astro_astrophysics", symbolName: nil, symbolColorName: nil, answer: ["en": "P² ∝ a³", "pl": "P² ∝ a³", "de": "P² ∝ a³", "es": "P² ∝ a³", "fr": "P² ∝ a³", "he": "P² ∝ a³"], distractorGroup: "kepler", level: .godlike)
    ]

    private static let astronomyExtraDistractors: [String: [[String: String]]] = [
        "moon_phase": [],
        "planet": [],
        "celestial_basic": [
            ["en": "Moon", "pl": "Księżyc", "de": "Mond", "es": "Luna", "fr": "Lune", "he": "הירח"],
            ["en": "Mars", "pl": "Mars", "de": "Mars", "es": "Marte", "fr": "Mars", "he": "מאדים"],
            ["en": "Jupiter", "pl": "Jowisz", "de": "Jupiter", "es": "Júpiter", "fr": "Jupiter", "he": "צדק"],
            ["en": "Saturn", "pl": "Saturn", "de": "Saturn", "es": "Saturno", "fr": "Saturne", "he": "שבתאי"]
        ],
        "moon": [
            ["en": "Triton", "pl": "Tryton", "de": "Triton", "es": "Tritón", "fr": "Triton", "he": "טריטון"],
            ["en": "Phobos", "pl": "Fobos", "de": "Phobos", "es": "Fobos", "fr": "Phobos", "he": "פובוס"],
            ["en": "Callisto", "pl": "Kallisto", "de": "Kallisto", "es": "Calisto", "fr": "Callisto", "he": "קליסטו"],
            ["en": "Enceladus", "pl": "Enceladus", "de": "Enceladus", "es": "Encélado", "fr": "Encelade", "he": "אנקלדוס"]
        ],
        "dwarf": [
            ["en": "Eris", "pl": "Eris", "de": "Eris", "es": "Eris", "fr": "Éris", "he": "אריס"],
            ["en": "Haumea", "pl": "Haumea", "de": "Haumea", "es": "Haumea", "fr": "Hauméa", "he": "האומיה"],
            ["en": "Makemake", "pl": "Makemake", "de": "Makemake", "es": "Makemake", "fr": "Makémaké", "he": "מאקה-מאקה"],
            ["en": "Ganymede", "pl": "Ganimedes", "de": "Ganymed", "es": "Ganímedes", "fr": "Ganymède", "he": "גנימד"]
        ],
        "constellation": [
            ["en": "Scorpius", "pl": "Skorpion", "de": "Skorpion", "es": "Escorpio", "fr": "Scorpion", "he": "עקרב"],
            ["en": "Lyra", "pl": "Lutnia", "de": "Leier", "es": "Lira", "fr": "Lyre", "he": "נבל"],
            ["en": "Cygnus", "pl": "Łabędź", "de": "Schwan", "es": "Cisne", "fr": "Cygne", "he": "ברבור"],
            ["en": "Leo", "pl": "Lew", "de": "Löwe", "es": "Leo", "fr": "Lion", "he": "אריה"]
        ],
        "time_dist": [
            ["en": "~1.3 s", "pl": "~1,3 s", "de": "~1,3 s", "es": "~1,3 s", "fr": "~1,3 s", "he": "~1.3 שנ'"],
            ["en": "~43 min", "pl": "~43 min", "de": "~43 min", "es": "~43 min", "fr": "~43 min", "he": "~43 דק'"],
            ["en": "~35 786 km", "pl": "~35 786 km", "de": "~35 786 km", "es": "~35 786 km", "fr": "~35 786 km", "he": "~35,786 ק\"מ"],
            ["en": "~384 400 km", "pl": "~384 400 km", "de": "~384 400 km", "es": "~384 400 km", "fr": "~384 400 km", "he": "~384,400 ק\"מ"]
        ],
        "unit": [
            ["en": "~3.26 × 10⁹ km", "pl": "~3,26 × 10⁹ km", "de": "~3,26 × 10⁹ km", "es": "~3,26 × 10⁹ km", "fr": "~3,26 × 10⁹ km", "he": "~3.26 × 10⁹ ק\"מ"],
            ["en": "~1.5 × 10⁶ km", "pl": "~1,5 × 10⁶ km", "de": "~1,5 × 10⁶ km", "es": "~1,5 × 10⁶ km", "fr": "~1,5 × 10⁶ km", "he": "~1.5 × 10⁶ ק\"מ"],
            ["en": "~10.0 light-years", "pl": "~10,0 lat świetlnych", "de": "~10,0 Lichtjahre", "es": "~10,0 años luz", "fr": "~10,0 années-lumière", "he": "~10.0 שנות אור"]
        ],
        "astronaut": [
            ["en": "Buzz Aldrin", "pl": "Buzz Aldrin", "de": "Buzz Aldrin", "es": "Buzz Aldrin", "fr": "Buzz Aldrin", "he": "באז אולדרין"],
            ["en": "John Glenn", "pl": "John Glenn", "de": "John Glenn", "es": "John Glenn", "fr": "John Glenn", "he": "ג'ון גלן"],
            ["en": "Alan Shepard", "pl": "Alan Shepard", "de": "Alan Shepard", "es": "Alan Shepard", "fr": "Alan Shepard", "he": "אלן שפרד"],
            ["en": "Valentina Tereshkova", "pl": "Walentina Tierieszkowa", "de": "Walentina Tereschkowa", "es": "Valentina Tereshkova", "fr": "Valentina Terechkova", "he": "ולנטינה טרשקובה"]
        ],
        "region": [
            ["en": "Asteroid Belt", "pl": "Pas planetoid", "de": "Asteroidengürtel", "es": "Cinturón de asteroides", "fr": "Ceinture d'astéroïdes", "he": "חגורת האסטרואידים"],
            ["en": "Roche Limit", "pl": "Granica Roche'a", "de": "Roche-Grenze", "es": "Límite de Roche", "fr": "Limite de Roche", "he": "גבול רוש"],
            ["en": "Lagrange Point L2", "pl": "Punkt Lagrange'a L2", "de": "Lagrange-Punkt L2", "es": "Punto de Lagrange L2", "fr": "Point de Lagrange L2", "he": "נקודת לגראנז' L2"]
        ],
        "spectral_seq": [
            ["en": "M K G F A B O", "pl": "M K G F A B O", "de": "M K G F A B O", "es": "M K G F A B O", "fr": "M K G F A B O", "he": "M K G F A B O"],
            ["en": "A B C D E F G", "pl": "A B C D E F G", "de": "A B C D E F G", "es": "A B C D E F G", "fr": "A B C D E F G", "he": "A B C D E F G"],
            ["en": "O A B G F K M", "pl": "O A B G F K M", "de": "O A B G F K M", "es": "O A B G F K M", "fr": "O A B G F K M", "he": "O A B G F K M"]
        ],
        "spectral_class": [
            ["en": "O5V", "pl": "O5V", "de": "O5V", "es": "O5V", "fr": "O5V", "he": "O5V"],
            ["en": "M2V", "pl": "M2V", "de": "M2V", "es": "M2V", "fr": "M2V", "he": "M2V"],
            ["en": "A0V", "pl": "A0V", "de": "A0V", "es": "A0V", "fr": "A0V", "he": "A0V"]
        ],
        "kepler": [
            ["en": "P ∝ a²", "pl": "P ∝ a²", "de": "P ∝ a²", "es": "P ∝ a²", "fr": "P ∝ a²", "he": "P ∝ a²"],
            ["en": "P³ ∝ a²", "pl": "P³ ∝ a²", "de": "P³ ∝ a²", "es": "P³ ∝ a²", "fr": "P³ ∝ a²", "he": "P³ ∝ a²"],
            ["en": "P ∝ a", "pl": "P ∝ a", "de": "P ∝ a", "es": "P ∝ a", "fr": "P ∝ a", "he": "P ∝ a"]
        ]
    ]

    func astronomyPool(for level: GameLevel) -> [AstronomyItem] {
        allAstronomyItems.filter { $0.level == level }
    }

    func localizedAstronomyAnswer(for item: AstronomyItem) -> String {
        let lang = currentPreferredLanguageCode()
        return item.answer[lang] ?? item.answer["en"] ?? item.expression
    }

    func localizedAstronomyQuestionText(for item: AstronomyItem) -> String {
        let lang = currentPreferredLanguageCode()
        return item.questionText[lang] ?? item.questionText["en"] ?? item.expression
    }

    func makeAstronomyQuestion(from item: AstronomyItem, maxTime: Double) -> Question {
        let lang = currentPreferredLanguageCode()
        let correctStr = localizedAstronomyAnswer(for: item)

        var distractors = allAstronomyItems
            .filter { $0.key != item.key && $0.distractorGroup == item.distractorGroup }
            .map { localizedAstronomyAnswer(for: $0) }

        if let extras = Self.astronomyExtraDistractors[item.distractorGroup] {
            distractors.append(contentsOf: extras.map { $0[lang] ?? $0["en"] ?? "" })
        }
        if distractors.count < 3 {
            distractors.append(contentsOf: allAstronomyItems.filter { $0.key != item.key && $0.level == item.level }.map { localizedAstronomyAnswer(for: $0) })
        }

        let options = makeStringOptions(correct: correctStr, distractors: distractors)
        let correctIdx = options.firstIndex(of: correctStr) ?? 0
        return Question(
            itemKey: item.key,
            text: localizedAstronomyQuestionText(for: item),
            subtext: NSLocalizedString(item.subtextKey, comment: ""),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime,
            promptSymbolName: item.symbolName,
            promptSymbolColorName: item.symbolColorName
        )
    }

    func generateAstronomy(level: GameLevel, maxTime: Double) -> Question {
        let pool = astronomyPool(for: level)
        guard let item = pool.randomElement() ?? allAstronomyItems.first else {
            return Question(text: "#1", options: ["Mercury", "Venus", "Earth", "Mars"], correctIndex: 0, maxTime: maxTime)
        }
        return makeAstronomyQuestion(from: item, maxTime: maxTime)
    }
}
