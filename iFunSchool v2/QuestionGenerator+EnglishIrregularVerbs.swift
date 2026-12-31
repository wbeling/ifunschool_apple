import Foundation

// MARK: - Game 46: English Irregular Verbs (162 Verbs × Compositional Context Sentences)

enum VerbSubjectGroup {
    case human
    case animal
    case nature
    case object
    case issue
    case structure
    case beSplit
}

struct IrregularVerbItem {
    let key: String
    let v1: String
    let v2: String
    let v2Plural: String?
    let v3: String
    let displayForms: String
    let subjectGroup: VerbSubjectGroup
    let complements: [String]
    let passivePatients: [String]
    let acceptedAlternates: Set<String>
    let confusableDistractors: [String]
    let syntheticDistractors: [String]
    let level: GameLevel
}

extension QuestionGenerator {

    func verbLTR(_ s: String) -> String {
        "\u{2066}\(s)\u{2069}"
    }

    var allIrregularVerbItems: [IrregularVerbItem] {
        Self.irregularVerbStorage
    }

    func irregularVerbsPool(for level: GameLevel) -> [IrregularVerbItem] {
        Self.irregularVerbStorage.filter { $0.level == level }
    }

    func generateIrregularVerbs(level: GameLevel, maxTime: Double) -> Question {
        let pool = irregularVerbsPool(for: level)
        let item = pool.randomElement() ?? Self.irregularVerbStorage[0]
        return makeIrregularVerbQuestion(from: item, level: level, maxTime: maxTime)
    }

    private static let pastFrontAnchors = [
        "Yesterday", "Last week", "Last month", "Last summer",
        "Two days ago", "Last Sunday", "Earlier today", "Last night",
        "Last Friday", "A few days ago", "On Monday", "Three days ago"
    ]

    private static let pastEndAnchors = [
        "yesterday", "last week", "two days ago", "last night",
        "last summer", "earlier today", "on Sunday", "a few days ago", "last month"
    ]

    private static let perfectAdverbs = [
        "already", "just", "recently", "finally", "already", "just"
    ]

    struct SubjectChoice {
        let capitalized: String
        let lowercased: String
        let isPluralOrI: Bool // uses "have" in Present Perfect (true for I/We/They/plural, false for 3rd singular)
        let usesWere: Bool    // strictly for `be` agreement

        var presentBe: String { capitalized == "I" ? "am" : (usesWere ? "are" : "is") }
        var pastBe: String { usesWere ? "were" : "was" }
        var presentHave: String { isPluralOrI ? "have" : "has" }
        func agree(_ base: String, _ thirdSingular: String) -> String { isPluralOrI ? base : thirdSingular }
    }

    private static let humanSubjects: [SubjectChoice] = [
        SubjectChoice(capitalized: "I", lowercased: "I", isPluralOrI: true, usesWere: false),
        SubjectChoice(capitalized: "She", lowercased: "she", isPluralOrI: false, usesWere: false),
        SubjectChoice(capitalized: "He", lowercased: "he", isPluralOrI: false, usesWere: false),
        SubjectChoice(capitalized: "Tom", lowercased: "Tom", isPluralOrI: false, usesWere: false),
        SubjectChoice(capitalized: "Maya", lowercased: "Maya", isPluralOrI: false, usesWere: false),
        SubjectChoice(capitalized: "Leo", lowercased: "Leo", isPluralOrI: false, usesWere: false),
        SubjectChoice(capitalized: "Anna", lowercased: "Anna", isPluralOrI: false, usesWere: false),
        SubjectChoice(capitalized: "We", lowercased: "we", isPluralOrI: true, usesWere: true),
        SubjectChoice(capitalized: "They", lowercased: "they", isPluralOrI: true, usesWere: true),
        SubjectChoice(capitalized: "My sister", lowercased: "my sister", isPluralOrI: false, usesWere: false),
        SubjectChoice(capitalized: "My friends", lowercased: "my friends", isPluralOrI: true, usesWere: true),
        SubjectChoice(capitalized: "Our neighbor", lowercased: "our neighbor", isPluralOrI: false, usesWere: false),
        SubjectChoice(capitalized: "The students", lowercased: "the students", isPluralOrI: true, usesWere: true)
    ]

    private static let beSingularSubjects: [SubjectChoice] = [
        SubjectChoice(capitalized: "I", lowercased: "I", isPluralOrI: true, usesWere: false),
        SubjectChoice(capitalized: "She", lowercased: "she", isPluralOrI: false, usesWere: false),
        SubjectChoice(capitalized: "He", lowercased: "he", isPluralOrI: false, usesWere: false),
        SubjectChoice(capitalized: "Tom", lowercased: "Tom", isPluralOrI: false, usesWere: false),
        SubjectChoice(capitalized: "Maya", lowercased: "Maya", isPluralOrI: false, usesWere: false),
        SubjectChoice(capitalized: "The weather", lowercased: "the weather", isPluralOrI: false, usesWere: false)
    ]

    private static let bePluralSubjects: [SubjectChoice] = [
        SubjectChoice(capitalized: "We", lowercased: "we", isPluralOrI: true, usesWere: true),
        SubjectChoice(capitalized: "They", lowercased: "they", isPluralOrI: true, usesWere: true),
        SubjectChoice(capitalized: "The kids", lowercased: "the kids", isPluralOrI: true, usesWere: true),
        SubjectChoice(capitalized: "My friends", lowercased: "my friends", isPluralOrI: true, usesWere: true),
        SubjectChoice(capitalized: "Our guests", lowercased: "our guests", isPluralOrI: true, usesWere: true)
    ]

    private static let animalSubjects: [SubjectChoice] = [
        SubjectChoice(capitalized: "The dog", lowercased: "the dog", isPluralOrI: false, usesWere: false),
        SubjectChoice(capitalized: "The stray cat", lowercased: "the stray cat", isPluralOrI: false, usesWere: false),
        SubjectChoice(capitalized: "The young bird", lowercased: "the young bird", isPluralOrI: false, usesWere: false),
        SubjectChoice(capitalized: "The squirrel", lowercased: "the squirrel", isPluralOrI: false, usesWere: false),
        SubjectChoice(capitalized: "Two horses", lowercased: "two horses", isPluralOrI: true, usesWere: true)
    ]

    private static let natureSubjects: [SubjectChoice] = [
        SubjectChoice(capitalized: "The sun", lowercased: "the sun", isPluralOrI: false, usesWere: false),
        SubjectChoice(capitalized: "The cold wind", lowercased: "the cold wind", isPluralOrI: false, usesWere: false),
        SubjectChoice(capitalized: "The river", lowercased: "the river", isPluralOrI: false, usesWere: false),
        SubjectChoice(capitalized: "Thick fog", lowercased: "thick fog", isPluralOrI: false, usesWere: false),
        SubjectChoice(capitalized: "Dark storm clouds", lowercased: "dark storm clouds", isPluralOrI: true, usesWere: true)
    ]

    private static let objectSubjects: [SubjectChoice] = [
        SubjectChoice(capitalized: "The jacket", lowercased: "the jacket", isPluralOrI: false, usesWere: false),
        SubjectChoice(capitalized: "The package", lowercased: "the package", isPluralOrI: false, usesWere: false),
        SubjectChoice(capitalized: "The new gadget", lowercased: "the new gadget", isPluralOrI: false, usesWere: false),
        SubjectChoice(capitalized: "The wooden boat", lowercased: "the wooden boat", isPluralOrI: false, usesWere: false)
    ]

    private static let issueSubjects: [SubjectChoice] = [
        SubjectChoice(capitalized: "A tough problem", lowercased: "a tough problem", isPluralOrI: false, usesWere: false),
        SubjectChoice(capitalized: "An urgent question", lowercased: "an urgent question", isPluralOrI: false, usesWere: false),
        SubjectChoice(capitalized: "Two unexpected issues", lowercased: "two unexpected issues", isPluralOrI: true, usesWere: true)
    ]

    private static let structureSubjects: [SubjectChoice] = [
        SubjectChoice(capitalized: "The stone bridge", lowercased: "the stone bridge", isPluralOrI: false, usesWere: false),
        SubjectChoice(capitalized: "The steel tower", lowercased: "the steel tower", isPluralOrI: false, usesWere: false),
        SubjectChoice(capitalized: "The old walls", lowercased: "the old walls", isPluralOrI: true, usesWere: true)
    ]

    func pickSubject(for group: VerbSubjectGroup) -> SubjectChoice {
        switch group {
        case .human:
            return Self.humanSubjects.randomElement()!
        case .animal:
            return (Self.animalSubjects + Array(Self.humanSubjects.prefix(3))).randomElement()!
        case .nature:
            return Self.natureSubjects.randomElement()!
        case .object:
            return Self.objectSubjects.randomElement()!
        case .issue:
            return Self.issueSubjects.randomElement()!
        case .structure:
            return Self.structureSubjects.randomElement()!
        case .beSplit:
            return Bool.random() ? Self.beSingularSubjects.randomElement()! : Self.bePluralSubjects.randomElement()!
        }
    }

    private enum VerbFrameMode {
        case pastSimple
        case presentPerfect
        case baseTrap
        case passiveVoice
    }

    func makeIrregularVerbQuestion(from item: IrregularVerbItem, level: GameLevel, maxTime: Double) -> Question {
        var allowedModes: [VerbFrameMode]
        let showBaseHint: Bool

        switch level {
        case .beginner:
            allowedModes = [.pastSimple]
            showBaseHint = true
        case .easy:
            allowedModes = [.pastSimple, .presentPerfect]
            showBaseHint = true
        case .medium:
            allowedModes = [.pastSimple, .presentPerfect, .baseTrap]
            showBaseHint = true
        case .hard:
            allowedModes = item.passivePatients.isEmpty
                ? [.pastSimple, .presentPerfect, .baseTrap]
                : [.pastSimple, .presentPerfect, .baseTrap, .passiveVoice]
            showBaseHint = false
        case .ultimate, .godlike:
            allowedModes = item.passivePatients.isEmpty
                ? [.pastSimple, .presentPerfect, .baseTrap]
                : [.pastSimple, .presentPerfect, .baseTrap, .passiveVoice]
            showBaseHint = false
        }

        let mode = allowedModes.randomElement() ?? .pastSimple
        let comp = item.complements.randomElement() ?? ""
        let subj = pickSubject(for: item.subjectGroup)

        let sentence: String
        let correctAnswer: String

        switch mode {
        case .pastSimple:
            if item.v1 == "be" {
                correctAnswer = subj.usesWere ? (item.v2Plural ?? "were") : item.v2
            } else {
                correctAnswer = item.v2
            }
            if Bool.random() {
                let front = Self.pastFrontAnchors.randomElement()!
                sentence = "\(front), \(subj.capitalized == "I" ? "I" : subj.lowercased) ___ \(comp)."
            } else {
                let end = Self.pastEndAnchors.randomElement()!
                sentence = "\(subj.capitalized) ___ \(comp) \(end)."
            }

        case .presentPerfect:
            correctAnswer = item.v3
            if item.v1 == "be" {
                let perfectPhrase = Bool.random() ? "to Japan" : "late this week"
                let adv = Bool.random() ? "never" : "already"
                let haveWord = subj.isPluralOrI ? "have" : "has"
                sentence = "\(subj.capitalized) \(haveWord) \(adv) ___ \(perfectPhrase)."
            } else if item.subjectGroup == .human && Int.random(in: 0..<5) == 0 {
                sentence = "Have you ever ___ \(comp)?"
            } else {
                let haveWord = subj.isPluralOrI ? "have" : "has"
                let adv = Self.perfectAdverbs.randomElement()!
                sentence = "\(subj.capitalized) \(haveWord) \(adv) ___ \(comp)."
            }

        case .baseTrap:
            correctAnswer = item.v1
            let end = Self.pastEndAnchors.randomElement()!
            if item.v1 == "be" {
                let baseComp = "ready for the trip"
                sentence = "\(subj.capitalized) will ___ \(baseComp) tomorrow."
            } else {
                let pattern = Int.random(in: 0..<3)
                if pattern == 0 {
                    let qSubj = subj.capitalized == "I" ? "you" : subj.lowercased
                    sentence = "Did \(qSubj) ___ \(comp) \(end)?"
                } else if pattern == 1 {
                    sentence = "\(subj.capitalized) didn't ___ \(comp) \(end)."
                } else {
                    sentence = "\(subj.capitalized) will ___ \(comp) tomorrow."
                }
            }

        case .passiveVoice:
            correctAnswer = item.v3
            let patient = item.passivePatients.randomElement() ?? "The work"
            let verbBe = patient.lowercased().hasPrefix("those ") || patient.lowercased().hasPrefix("the kids") || patient.lowercased().hasSuffix("s") && !patient.lowercased().hasSuffix("glass") && !patient.lowercased().hasSuffix("news")
                ? "were" : "was"
            if Bool.random() {
                let end = Self.pastEndAnchors.randomElement()!
                sentence = "\(patient) \(verbBe) ___ \(end)."
            } else {
                let hasHave = (verbBe == "were") ? "have" : "has"
                sentence = "\(patient) \(hasHave) just been ___."
            }
        }

        let distractors = pickVerbDistractors(for: item, correctAnswer: correctAnswer, level: level)
        var options = ([correctAnswer] + distractors)
        options.shuffle()
        let correctIdx = options.firstIndex(of: correctAnswer) ?? 0

        let subtext: String
        if showBaseHint {
            subtext = String(
                format: NSLocalizedString("prompt_irregular_verb_hint", comment: "Complete the sentence (to %@)"),
                item.v1
            )
        } else {
            subtext = NSLocalizedString("prompt_irregular_verb_no_hint", comment: "Choose the correct verb form")
        }

        return Question(
            itemKey: item.key,
            text: verbLTR(sentence),
            subtext: subtext,
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime * 1.2
        )
    }

    private func pickVerbDistractors(for item: IrregularVerbItem, correctAnswer: String, level: GameLevel) -> [String] {
        var forbiddenLower = Set<String>()
        forbiddenLower.insert(correctAnswer.lowercased())
        for alt in item.acceptedAlternates {
            forbiddenLower.insert(alt.lowercased())
        }

        var rawPool: [String] = []
        if let v2p = item.v2Plural {
            rawPool.append(v2p)
        }
        rawPool.append(contentsOf: [item.v1, item.v2, item.v3])

        if level == .hard || level == .ultimate || level == .godlike {
            rawPool.append(contentsOf: item.confusableDistractors.shuffled())
            rawPool.append(contentsOf: item.syntheticDistractors.shuffled())
        } else {
            rawPool.append(contentsOf: item.syntheticDistractors.shuffled())
            rawPool.append(contentsOf: item.confusableDistractors.shuffled())
        }

        // Programmatic fallback regularizations in case any item needs more unique candidates
        rawPool.append(contentsOf: ["\(item.v1)ed", "\(item.v1)d", "\(item.v1)en", "\(item.v1)s"])

        var chosen: [String] = []
        for candidate in rawPool {
            let trim = candidate.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trim.isEmpty else { continue }
            let low = trim.lowercased()
            if !forbiddenLower.contains(low) && !chosen.contains(where: { $0.lowercased() == low }) {
                chosen.append(trim)
                if chosen.count >= 3 { break }
            }
        }

        return chosen
    }

    // MARK: - Compact Builder Helper

    private static func verb(
        _ v1: String,
        _ v2: String,
        _ v3: String,
        _ level: GameLevel,
        _ group: VerbSubjectGroup = .human,
        v2Plural: String? = nil,
        displayForms: String? = nil,
        alts: [String] = [],
        conf: [String] = [],
        syn: [String]? = nil,
        passive: [String] = [],
        comp: [String]
    ) -> IrregularVerbItem {
        let formsText = displayForms ?? "\(v2) • \(v3)"
        let autoSyn: [String] = syn ?? [
            "\(v1)ed",
            "\(v1)en",
            v1.hasSuffix("e") ? "\(v1)d" : "\(v1)ing"
        ]
        return IrregularVerbItem(
            key: "verb_\(v1)",
            v1: v1,
            v2: v2,
            v2Plural: v2Plural,
            v3: v3,
            displayForms: formsText,
            subjectGroup: group,
            complements: comp,
            passivePatients: passive,
            acceptedAlternates: Set(alts),
            confusableDistractors: conf,
            syntheticDistractors: autoSyn,
            level: level
        )
    }

    // MARK: - Master Storage: 162 Verbs (27 per Level × 6 Levels)

    static let irregularVerbStorage: [IrregularVerbItem] = [
        // =========================================================================
        // LEVEL 1: BEGINNER (1–27)
        // =========================================================================
        verb("be", "was", "been", .beginner, .beSplit, v2Plural: "were", displayForms: "was/were • been",
             conf: ["are", "is"], syn: ["beed", "wasn"],
             comp: ["at home all day", "very happy", "ready on time", "at the park"]),
        verb("have", "had", "had", .beginner,
             syn: ["haved", "hadden", "has"],
             comp: ["breakfast at 7 a.m.", "a great idea", "two concert tickets", "plenty of time"]),
        verb("do", "did", "done", .beginner,
             syn: ["doed", "didden", "does"],
             passive: ["The project", "All the homework"],
             comp: ["the science project", "all the chores", "the dishes", "a great job"]),
        verb("go", "went", "gone", .beginner,
             conf: ["goed"], syn: ["goed", "wenten", "goned"],
             comp: ["to the cinema", "for a long walk", "home early", "to the beach"]),
        verb("come", "came", "come", .beginner,
             syn: ["comed", "camen", "camed"],
             comp: ["home before dinner", "to visit", "by train", "into the hall"]),
        verb("see", "saw", "seen", .beginner,
             conf: ["sawed"], syn: ["seed", "sawn", "sawed"],
             passive: ["The bright comet", "A shooting star"],
             comp: ["a shooting star", "an old friend", "that new movie", "a bright rainbow"]),
        verb("eat", "ate", "eaten", .beginner,
             syn: ["eated", "aten", "eatten"],
             passive: ["The whole pie", "All the strawberries"],
             comp: ["a warm croissant", "fresh strawberries", "pizza for lunch", "the whole pie"]),
        verb("drink", "drank", "drunk", .beginner,
             syn: ["drinked", "dranken", "drankened"],
             passive: ["Cold lemonade"],
             comp: ["a glass of water", "hot green tea", "fresh orange juice", "cold lemonade"]),
        verb("sleep", "slept", "slept", .beginner,
             syn: ["sleeped", "slapt", "slepten"],
             comp: ["for nine hours", "on the soft sofa", "under the stars", "until noon"]),
        verb("run", "ran", "run", .beginner,
             syn: ["runned", "ranned", "raned"],
             comp: ["five kilometers", "through the park", "to catch the bus", "along the river"]),
        verb("swim", "swam", "swum", .beginner,
             syn: ["swimmed", "swammen", "swummed"],
             comp: ["in the sea", "in the pool", "across the lake", "near the reef"]),
        verb("write", "wrote", "written", .beginner,
             syn: ["writed", "wroten", "writted"],
             passive: ["The letter", "That short story"],
             comp: ["a long letter", "a short email", "a funny story", "a thank-you note"]),
        verb("read", "read", "read", .beginner,
             syn: ["readed", "rodden", "raed"],
             passive: ["The notice", "The instructions"],
             comp: ["an exciting chapter", "the morning paper", "three comic books", "the instructions"]),
        verb("speak", "spoke", "spoken", .beginner,
             syn: ["speaked", "spoked", "spokken"],
             passive: ["Three languages"],
             comp: ["with the coach", "three languages", "clearly in class", "about the plan"]),
        verb("give", "gave", "given", .beginner,
             syn: ["gived", "gaven", "gaved"],
             passive: ["The top prize", "Clear directions"],
             comp: ["a birthday gift", "a helpful hint", "a warm smile", "the puppy a treat"]),
        verb("take", "took", "taken", .beginner,
             syn: ["taked", "tooken", "takeded"],
             passive: ["Ten photos", "All precautions"],
             comp: ["the early train", "a deep breath", "ten great photos", "a spare jacket"]),
        verb("make", "made", "made", .beginner,
             syn: ["maked", "maden", "makeded"],
             passive: ["Chocolate pancakes", "This birdhouse"],
             comp: ["chocolate pancakes", "a paper plane", "a clever joke", "a wooden birdhouse"]),
        verb("get", "got", "got", .beginner,
             alts: ["gotten"], syn: ["getted", "gotted", "gat"],
             comp: ["a funny postcard", "the top prize", "a brand-new backpack", "home safely"]),
        verb("buy", "bought", "bought", .beginner,
             conf: ["brought"], syn: ["buyed", "boughten", "baught"],
             passive: ["The train tickets", "A warm scarf"],
             comp: ["fresh apples", "two train tickets", "a warm scarf", "an acoustic guitar"]),
        verb("find", "found", "found", .beginner,
             conf: ["founded", "finded"], syn: ["finded", "founden", "fand"],
             passive: ["The missing key", "An old silver coin"],
             comp: ["a silver coin", "the missing key", "a quiet cafe", "an old treasure map"]),
        verb("know", "knew", "known", .beginner,
             syn: ["knowed", "knewed", "knowen"],
             passive: ["The answer"],
             comp: ["the right answer", "the secret code", "the whole story", "about the surprise"]),
        verb("say", "said", "said", .beginner,
             syn: ["sayed", "saided", "saidest"],
             comp: ["nothing at all", "a kind word", "good luck softly", "the magic words"]),
        verb("tell", "told", "told", .beginner,
             syn: ["telled", "tolden", "talled"],
             passive: ["The story"],
             comp: ["a funny story", "the whole truth", "everyone the news", "a campfire tale"]),
        verb("sit", "sat", "sat", .beginner,
             conf: ["set"], syn: ["sitted", "satten", "sitteded"],
             comp: ["near the window", "on the wooden bench", "by the fireplace", "in the front row"]),
        verb("sing", "sang", "sung", .beginner,
             syn: ["singed", "sangen", "sunged"],
             passive: ["The national anthem", "That chorus"],
             comp: ["a cheerful song", "in the choir", "around the campfire", "a birthday tune"]),
        verb("put", "put", "put", .beginner,
             syn: ["putted", "putten", "pat"],
             passive: ["The books"],
             comp: ["the books on the shelf", "the milk in the fridge", "the key inside", "on a warm coat"]),
        verb("cut", "cut", "cut", .beginner,
             syn: ["cutted", "cutten", "cat"],
             passive: ["The ribbon", "The wedding cake"],
             comp: ["the fresh bread", "the birthday cake", "some colorful paper", "the rope cleanly"]),

        // =========================================================================
        // LEVEL 2: EASY (28–54)
        // =========================================================================
        verb("begin", "began", "begun", .easy,
             syn: ["beginned", "beganed", "begunned"],
             comp: ["the piano lesson", "writing a diary", "the mountain hike", "training early"]),
        verb("break", "broke", "broken", .easy,
             syn: ["breaked", "broked", "breaken"],
             passive: ["The kitchen window", "The old vase", "The world record"],
             comp: ["the kitchen window", "a phone screen", "the world record", "a porcelain cup"]),
        verb("bring", "brought", "brought", .easy,
             conf: ["bought"], syn: ["bringed", "brang", "brung"],
             passive: ["The board game", "Extra snacks"],
             comp: ["homemade cookies", "an extra charger", "the board game", "sunny flowers"]),
        verb("build", "built", "built", .easy,
             syn: ["builded", "builted", "builden"],
             passive: ["The wooden bridge", "A cozy cabin"],
             comp: ["a tall sandcastle", "a wooden bridge", "a LEGO spaceship", "a cozy cabin"]),
        verb("catch", "caught", "caught", .easy,
             syn: ["catched", "caughted", "catchen"],
             passive: ["The big fish"],
             comp: ["the morning bus", "a bright butterfly", "the flying ball", "a quick train"]),
        verb("choose", "chose", "chosen", .easy,
             syn: ["choosed", "chosed", "choosen"],
             passive: ["The winning team", "The blue backpack"],
             comp: ["the blue backpack", "a window seat", "the hardest puzzle", "a mystery novel"]),
        verb("draw", "drew", "drawn", .easy,
             syn: ["drawed", "drewed", "drawen"],
             passive: ["A detailed map", "The curtains"],
             comp: ["a detailed map", "a pencil portrait", "a friendly dragon", "the curtains shut"]),
        verb("drive", "drove", "driven", .easy,
             syn: ["drived", "droven", "driveded"],
             comp: ["across the bridge", "an electric car", "to the coast", "along the highway"]),
        verb("fall", "fell", "fallen", .easy,
             conf: ["felt", "felled"], syn: ["falled", "fallen", "felled"],
             comp: ["off the bicycle", "asleep on the sofa", "onto the soft snow", "behind in the race"]),
        verb("feel", "felt", "felt", .easy,
             conf: ["fell"], syn: ["feeled", "felted", "falen"],
             comp: ["much better", "proud of the team", "the cold ocean breeze", "super excited"]),
        verb("fly", "flew", "flown", .easy,
             conf: ["fled", "flied"], syn: ["flyed", "flied", "flowed"],
             comp: ["over the Alps", "to London", "high above the clouds", "a bright kite"]),
        verb("forget", "forgot", "forgotten", .easy,
             syn: ["forgetted", "forgotted", "forgetten"],
             passive: ["That old rule"],
             comp: ["the Wi-Fi password", "to lock the door", "a packed lunchbox", "the meeting time"]),
        verb("hear", "heard", "heard", .easy,
             syn: ["heared", "hearded", "hearen"],
             passive: ["A strange noise", "The warning bell"],
             comp: ["a strange noise", "the church bells", "that fun rumor", "the owls outside"]),
        verb("keep", "kept", "kept", .easy,
             syn: ["keeped", "kepted", "keepen"],
             passive: ["The secret safe", "Every receipt"],
             comp: ["the big secret safe", "every paper receipt", "a travel journal", "a solemn promise"]),
        verb("leave", "left", "left", .easy,
             syn: ["leaved", "lefted", "leaven"],
             comp: ["the house at dawn", "an umbrella on the bus", "early for school", "a polite message"]),
        verb("lose", "lost", "lost", .easy,
             conf: ["loosed"], syn: ["losed", "losted", "loosen"],
             passive: ["The final match", "The keys"],
             comp: ["the house keys", "the chess match", "track of time", "a favorite scarf"]),
        verb("meet", "met", "met", .easy,
             syn: ["meeted", "metted", "meeten"],
             comp: ["outside the museum", "a famous astronaut", "near the fountain", "for iced coffee"]),
        verb("pay", "paid", "paid", .easy,
             syn: ["payed", "paided", "payen"],
             passive: ["The phone bill", "All the tickets"],
             comp: ["by credit card", "for the movie tickets", "the utility bill", "close attention"]),
        verb("ride", "rode", "ridden", .easy,
             syn: ["rided", "roded", "riddened"],
             comp: ["a mountain bike", "a brown horse", "the roller coaster", "the subway downtown"]),
        verb("sell", "sold", "sold", .easy,
             syn: ["selled", "solded", "sellen"],
             passive: ["All the lemonade", "The concert tickets"],
             comp: ["all the lemonade", "an old skateboard", "concert tickets", "jars of honey"]),
        verb("send", "sent", "sent", .easy,
             syn: ["sended", "sented", "senden"],
             passive: ["A postcard from Spain", "The package"],
             comp: ["a postcard from Spain", "an urgent email", "a funny photo", "the parcel by air"]),
        verb("stand", "stood", "stood", .easy,
             syn: ["standed", "stooded", "standen"],
             comp: ["in a long line", "on top of the hill", "by the front gate", "in quiet awe"]),
        verb("win", "won", "won", .easy,
             syn: ["winned", "woned", "winnen"],
             passive: ["The gold medal", "The science fair"],
             comp: ["the gold medal", "the science fair", "the final match", "first prize"]),
        verb("think", "thought", "thought", .easy,
             syn: ["thinked", "thoughted", "thank"],
             comp: ["about the riddle", "it was a joke", "carefully before acting", "of a clever plan"]),
        verb("teach", "taught", "taught", .easy,
             syn: ["teached", "taughed", "teachen"],
             passive: ["French", "Coding"],
             comp: ["us a new guitar chord", "French at school", "a dog a cool trick", "coding to beginners"]),
        verb("spend", "spent", "spent", .easy,
             syn: ["spended", "spented", "spanden"],
             passive: ["Every coin"],
             comp: ["the weekend hiking", "all the pocket money", "two hours reading", "a day at the zoo"]),
        verb("wear", "wore", "worn", .easy,
             syn: ["weared", "wored", "wearen"],
             passive: ["A warm coat"],
             comp: ["a bright yellow raincoat", "warm wool gloves", "sunglasses outside", "a bike helmet"]),

        // =========================================================================
        // LEVEL 3: MEDIUM (55–81)
        // =========================================================================
        verb("become", "became", "become", .medium,
             syn: ["becomed", "becamed", "becomen"],
             comp: ["a skilled pilot", "suddenly quiet", "famous overnight", "great friends"]),
        verb("bite", "bit", "bitten", .medium, .animal,
             syn: ["bited", "bittened", "bat"],
             passive: ["The rubber ball"],
             comp: ["into a crisp apple", "a brown leather shoe", "on a hard walnut", "a slice of cheese"]),
        verb("blow", "blew", "blown", .medium, .nature,
             syn: ["blowed", "blewed", "blowen"],
             passive: ["Ten balloons"],
             comp: ["across the open bay", "all night long", "the dry leaves away", "against the tall pines"]),
        verb("burn", "burnt", "burnt", .medium,
             alts: ["burned"], syn: ["burnted", "barn", "burnen"],
             passive: ["The garlic toast"],
             comp: ["the garlic toast", "dry oak logs", "a tiny hole in paper", "too much candle wax"]),
        verb("cost", "cost", "cost", .medium, .object,
             syn: ["costed", "cast", "costen"],
             comp: ["almost fifty euros", "far too much", "about twenty dollars", "half as much"]),
        verb("dream", "dreamt", "dreamt", .medium,
             alts: ["dreamed"], syn: ["dreamted", "dramt", "dreamen"],
             comp: ["about flying over clouds", "of visiting Mars", "about winning the cup", "something really wild"]),
        verb("feed", "fed", "fed", .medium,
             syn: ["feeded", "fedded", "faden"],
             passive: ["The hungry ducks", "The stray cat"],
             comp: ["the hungry ducks", "the stray cat", "fresh hay to the pony", "the goldfish twice"]),
        verb("fight", "fought", "fought", .medium,
             syn: ["fighted", "foughted", "faught"],
             comp: ["bravely in the final round", "off a strong flu", "for cleaner rivers", "through the snowstorm"]),
        verb("grow", "grew", "grown", .medium,
             syn: ["growed", "grewed", "growen"],
             passive: ["Tall sunflowers", "Fresh tomatoes"],
             comp: ["tall sunflowers", "sweet basil indoors", "four centimeters taller", "tomatoes on the balcony"]),
        verb("hide", "hid", "hidden", .medium,
             syn: ["hided", "hidded", "hiden"],
             passive: ["The treasure chest", "The spare key"],
             comp: ["behind the curtain", "the treasure chest", "under the wooden bed", "the spare key safely"]),
        verb("hit", "hit", "hit", .medium,
             syn: ["hitted", "hat", "hitten"],
             passive: ["The target", "The snooze button"],
             comp: ["the target cleanly", "a massive home run", "the snooze button", "the brakes quickly"]),
        verb("hold", "held", "held", .medium,
             syn: ["holded", "helded", "holden"],
             passive: ["The ceremony", "The heavy trophy"],
             comp: ["the heavy trophy", "an umbrella aloft", "the heavy door open", "the rope tightly"]),
        verb("hurt", "hurt", "hurt", .medium,
             syn: ["hurted", "hart", "hurten"],
             comp: ["an ankle on the trail", "an elbow on the desk", "a knee in practice", "a wrist during tennis"]),
        verb("learn", "learnt", "learnt", .medium,
             alts: ["learned"], syn: ["learnted", "larn", "learnen"],
             comp: ["fifty new verbs", "how to juggle", "to play the cello", "a valuable lesson"]),
        verb("lend", "lent", "lent", .medium,
             syn: ["lended", "lented", "landed"],
             passive: ["The blue pen", "A camping tent"],
             comp: ["a blue fountain pen", "a spare raincoat", "ten dollars for lunch", "a camping tent"]),
        verb("let", "let", "let", .medium,
             syn: ["letted", "lat", "letten"],
             comp: ["the dog out outside", "the guests in early", "the balloons float up", "the soup cool down"]),
        verb("mean", "meant", "meant", .medium,
             syn: ["meaned", "meanted", "man"],
             comp: ["every single word", "no harm at all", "something totally new", "well from the start"]),
        verb("ring", "rang", "rung", .medium, .object,
             syn: ["ringed", "ranged", "ringed"],
             passive: ["The church bells"],
             comp: ["loudly at noon", "twice before breakfast", "through the quiet hall", "for thirty seconds"]),
        verb("shine", "shone", "shone", .medium, .nature,
             alts: ["shined"], syn: ["shoned", "shinen", "shan"],
             comp: ["brightly all afternoon", "over the calm bay", "through the mist", "like polished silver"]),
        verb("show", "showed", "shown", .medium,
             alts: ["showed"], syn: ["shew", "showden", "shone"],
             passive: ["The short film", "The painting"],
             comp: ["everybody the shortcut", "great courage today", "the secret sketchbook", "the museum tickets"]),
        verb("shut", "shut", "shut", .medium,
             syn: ["shutted", "shat", "shutten"],
             passive: ["All the windows", "The wooden gate"],
             comp: ["the wooden gate", "all the windows", "the laptop loudly", "down the old server"]),
        verb("steal", "stole", "stolen", .medium,
             syn: ["stealed", "stoled", "stealen"],
             passive: ["The priceless painting", "Two bicycles"],
             comp: ["the priceless painting", "cookies from the jar", "second base cleanly", "the whole spotlight"]),
        verb("throw", "threw", "thrown", .medium,
             syn: ["throwed", "threwed", "throwen"],
             passive: ["The frisbee"],
             comp: ["the frisbee far away", "a pebble into the pond", "the ball cleanly", "a paper airplane"]),
        verb("understand", "understood", "understood", .medium,
             syn: ["understanded", "understoo", "understanden"],
             passive: ["The safety rules"],
             comp: ["the tricky math proof", "every word in French", "the map immediately", "all safety rules"]),
        verb("wake", "woke", "woken", .medium,
             alts: ["waked"], syn: ["wokened", "wokeed", "wak"],
             passive: ["The campers"],
             comp: ["up before sunrise", "to the sound of rain", "early on Sunday", "after a short nap"]),
        verb("sweep", "swept", "swept", .medium,
             syn: ["sweeped", "swapt", "swepten"],
             passive: ["The dusty porch"],
             comp: ["all the autumn leaves", "the dusty front porch", "every corner clean", "snow off the steps"]),
        verb("swing", "swung", "swung", .medium,
             syn: ["swinged", "swang", "swang"],
             comp: ["from the rope ladder", "the tennis racket", "on the park swing", "the heavy gate open"]),

        // =========================================================================
        // LEVEL 4: HARD (82–108)
        // =========================================================================
        verb("beat", "beat", "beaten", .hard,
             syn: ["beated", "beaten", "bat"],
             passive: ["The champions", "The egg whites"],
             comp: ["the defending champions", "the egg whites stiff", "the old lap record", "on the brass drum"]),
        verb("bend", "bent", "bent", .hard,
             syn: ["bended", "bented", "band"],
             passive: ["The copper wire"],
             comp: ["the copper wire", "down to pick up shells", "the metal rod gently", "the rules slightly"]),
        verb("bet", "bet", "bet", .hard,
             alts: ["betted"], syn: ["batted", "betten", "bit"],
             comp: ["five dollars on red", "on the underdog team", "all the tokens", "that it would snow"]),
        verb("bleed", "bled", "bled", .hard,
             syn: ["bleeded", "blod", "bleeden"],
             comp: ["slightly after the fall", "for about a minute", "onto the clean cloth", "much less today"]),
        verb("deal", "dealt", "dealt", .hard,
             syn: ["dealed", "dealed", "dal"],
             passive: ["The playing cards"],
             comp: ["out the playing cards", "with the sudden rush", "fairly with everyone", "with every request"]),
        verb("dig", "dug", "dug", .hard, conf: ["digged"], syn: ["digged", "dag", "duggen"],
             passive: ["A deep trench"],
             comp: ["a deep hole outside", "through the snowdrift", "for ancient fossils", "up a buried jar"]),
        verb("forgive", "forgave", "forgiven", .hard,
             syn: ["forgived", "forgiven", "forgaveed"],
             passive: ["The mistake"],
             comp: ["that silly mistake", "the rude remark", "everyone right away", "the late arrival"]),
        verb("freeze", "froze", "frozen", .hard,
             syn: ["freezed", "frozed", "freezen"],
             passive: ["Fresh berries", "The pipes"],
             comp: ["fresh berries for pie", "water into clear ice", "soup in glass jars", "the vegetables quickly"]),
        verb("hang", "hung", "hung", .hard,
             alts: ["hanged"], syn: ["hunged", "hangen", "hing"],
             passive: ["The framed photo", "Paper lanterns"],
             comp: ["the framed photo up", "wet coats by the fire", "bright lanterns outside", "a poster on the wall"]),
        verb("lay", "laid", "laid", .hard,
             conf: ["lain", "layed", "lie"], syn: ["layed", "laided", "layen"],
             passive: ["A soft blanket", "The stone tiles"],
             comp: ["the keys on the table", "a blanket on the grass", "bricks for the patio", "two plates cleanly"]),
        verb("lead", "led", "led", .hard,
             conf: ["lead", "leaded"], syn: ["leaded", "ladden", "lead"],
             passive: ["The expedition"],
             comp: ["the hikers up the ridge", "the band gracefully", "the league by six points", "the group safely home"]),
        verb("lie", "lay", "lain", .hard,
             conf: ["laid", "lied", "layed"], syn: ["lied", "layed", "lien"],
             comp: ["on the warm sofa", "awake hearing owls", "quietly in the shade", "still for ten minutes"]),
        verb("light", "lit", "lit", .hard,
             alts: ["lighted"], syn: ["litted", "laught", "lighted"],
             passive: ["Ten candles", "The campfire"],
             comp: ["ten small candles", "the wooden campfire", "up the dark hallway", "the outdoor lanterns"]),
        verb("rise", "rose", "risen", .hard, .nature,
             conf: ["raised", "rised"], syn: ["rised", "rosed", "raised"],
             comp: ["behind the misty hills", "above the tall pines", "fast after midnight", "into the morning sky"]),
        verb("set", "set", "set", .hard,
             syn: ["setted", "sat", "setten"],
             passive: ["The dinner table", "The alarm clock"],
             comp: ["a new world record", "the alarm for 6:00", "the table for guests", "down the heavy crate"]),
        verb("shake", "shook", "shaken", .hard,
             syn: ["shaked", "shooked", "shaken"],
             passive: ["The juice bottle"],
             comp: ["the bottle well", "hands warmly", "snow off the boots", "the dusty rug"]),
        verb("shoot", "shot", "shot", .hard,
             syn: ["shooted", "shotted", "shooten"],
             passive: ["A nature film"],
             comp: ["a short documentary", "the puck into the net", "past the finish line", "a brilliant goal"]),
        verb("sink", "sank", "sunk", .hard, .object,
             alts: ["sunk"], syn: ["sinked", "sanken", "sanked"],
             comp: ["beneath the icy waves", "slowly in deep mud", "toward the sandy floor", "far out in the bay"]),
        verb("slide", "slid", "slid", .hard,
             syn: ["slided", "slidded", "sladen"],
             passive: ["The glass door"],
             comp: ["across the frozen pond", "under the wooden fence", "open the glass door", "down the snowy hill"]),
        verb("smell", "smelt", "smelt", .hard,
             alts: ["smelled"], syn: ["smelted", "smalt", "smellen"],
             comp: ["smoke from a campfire", "fresh rain outdoors", "baking bread nearby", "pine trees in the woods"]),
        verb("stick", "stuck", "stuck", .hard,
             syn: ["sticked", "stack", "stucken"],
             passive: ["A bright note"],
             comp: ["a stamp on the letter", "a note on the fridge", "flags into the sand", "together as a team"]),
        verb("sting", "stung", "stung", .hard, .animal,
             syn: ["stinged", "stang", "stunged"],
             passive: ["The careless hiker"],
             comp: ["twice near the hive", "sharply like a wasp", "a runner on the arm", "during the hike"]),
        verb("strike", "struck", "struck", .hard,
             syn: ["striked", "strucked", "strook"],
             passive: ["The old clock tower"],
             comp: ["a golden piano chord", "the wooden gong", "a match for the stove", "the target twice"]),
        verb("swear", "swore", "sworn", .hard,
             syn: ["sweared", "swored", "swearen"],
             passive: ["A solemn oath"],
             comp: ["to keep the secret", "under formal oath", "to protect the forest", "to always tell truth"]),
        verb("tear", "tore", "torn", .hard,
             syn: ["teared", "tored", "tearen"],
             passive: ["The envelope", "A notebook page"],
             comp: ["a page from the book", "the letter into strips", "a sleeve on a branch", "the ribbon open"]),
        verb("spread", "spread", "spread", .hard,
             syn: ["spreaded", "sprad", "spreaden"],
             passive: ["A picnic blanket", "The warm butter"],
             comp: ["butter on warm toast", "a blanket on the lawn", "the large map flat", "butter across the roll"]),
        verb("split", "split", "split", .hard,
             syn: ["splitted", "splat", "splitten"],
             passive: ["The restaurant bill", "The team"],
             comp: ["the pizza into slices", "the lunch bill evenly", "the group into pairs", "the dry log cleanly"]),

        // =========================================================================
        // LEVEL 5: ULTIMATE (109–135)
        // =========================================================================
        verb("awake", "awoke", "awoken", .ultimate,
             alts: ["awaked"], syn: ["awokened", "awakeded", "awokeed"],
             comp: ["to birdsong at dawn", "from a vivid dream", "at the crack of dawn", "before the first bell"]),
        verb("bear", "bore", "borne", .ultimate,
             alts: ["born"], syn: ["beared", "bored", "baren"],
             passive: ["The heavy burden"],
             comp: ["the heavy oak beam", "no grudge at all", "the freezing wind", "the weight quietly"]),
        verb("bind", "bound", "bound", .ultimate,
             syn: ["binded", "bounden", "band"],
             passive: ["The old manuscripts"],
             comp: ["old papers in leather", "the broken oar", "both teams by contract", "the pages neatly"]),
        verb("breed", "bred", "bred", .ultimate,
             syn: ["breeded", "brod", "bredden"],
             passive: ["Rare orchids"],
             comp: ["rare mountain ponies", "fast carrier pigeons", "award-winning roses", "hardy desert plants"]),
        verb("broadcast", "broadcast", "broadcast", .ultimate,
             alts: ["broadcasted"], syn: ["broadcost", "broadcasten", "broadcest"],
             passive: ["The live concert", "The eclipse"],
             comp: ["the concert live", "the eclipse globally", "an emergency alert", "the championship game"]),
        verb("burst", "burst", "burst", .ultimate,
             syn: ["bursted", "barst", "bursten"],
             comp: ["into loud laughter", "through closed doors", "into bright song", "with sudden energy"]),
        verb("cast", "cast", "cast", .ultimate,
             conf: ["cost"], syn: ["casted", "casten", "cest"],
             passive: ["The final vote", "Long shadows"],
             comp: ["a fishing line far out", "long shadows outdoors", "an early ballot", "the bronze statue"]),
        verb("creep", "crept", "crept", .ultimate,
             syn: ["creeped", "crapt", "crepten"],
             comp: ["quietly up the stairs", "through the tall grass", "closer to the fire", "past the sleeping dog"]),
        verb("flee", "fled", "fled", .ultimate,
             conf: ["flew", "flown", "fleed"], syn: ["fleed", "flad", "fledden"],
             comp: ["before the rising flood", "into the dense forest", "from the storm clouds", "across the valley"]),
        verb("forbid", "forbade", "forbidden", .ultimate,
             syn: ["forbidded", "forbaded", "forbiden"],
             passive: ["Flash photography", "Mobile phones"],
             comp: ["phones in the theater", "anyone on the roof", "swimming in storms", "flash photography"]),
        verb("forecast", "forecast", "forecast", .ultimate,
             alts: ["forecasted"], syn: ["forecest", "forecasten", "forecost"],
             passive: ["Heavy snow"],
             comp: ["heavy snow for Friday", "a sharp price drop", "calm seas all weekend", "record summer heat"]),
        verb("kneel", "knelt", "knelt", .ultimate,
             alts: ["kneeled"], syn: ["knelted", "knalt", "kneelen"],
             comp: ["beside the puppy", "down in the soft mud", "on the garden pad", "near the campfire"]),
        verb("leap", "leapt", "leapt", .ultimate,
             alts: ["leaped"], syn: ["leapted", "lapt", "leapen"],
             comp: ["over the wooden hurdle", "across the clear stream", "into the cool water", "onto the high rock"]),
        verb("overcome", "overcame", "overcome", .ultimate,
             syn: ["overcomed", "overcamed", "overcomen"],
             passive: ["Every obstacle"],
             comp: ["a fear of heights", "every tough hurdle", "the steep snow pass", "a nagging injury"]),
        verb("quit", "quit", "quit", .ultimate,
             alts: ["quitted"], syn: ["quited", "quat", "quitten"],
             comp: ["the noisy job in May", "right before finals", "after three attempts", "at the end of June"]),
        verb("seek", "sought", "sought", .ultimate,
             conf: ["seeked"], syn: ["seeked", "saught", "soughten"],
             passive: ["Expert advice"],
             comp: ["shelter from the hail", "expert advice early", "clues in the archive", "a quieter town"]),
        verb("sew", "sewed", "sewn", .ultimate,
             alts: ["sewed"], syn: ["sewned", "seweded", "sawed"],
             passive: ["A winter cloak", "The torn sail"],
             comp: ["a silver button on", "the torn sail tightly", "a warm winter cloak", "patches on denim"]),
        verb("shrink", "shrank", "shrunk", .ultimate, .object,
             alts: ["shrunk"], syn: ["shrinked", "shranked", "shrunken"],
             comp: ["in the hot wash", "to half its size", "during the dry heat", "under cold water"]),
        verb("spell", "spelt", "spelt", .ultimate,
             alts: ["spelled"], syn: ["spelted", "spalt", "spellen"],
             passive: ["The tricky word"],
             comp: ["the last name wrong", "the tricky word right", "out every letter", "trouble for the crew"]),
        verb("spill", "spilt", "spilt", .ultimate,
             alts: ["spilled"], syn: ["spilted", "spalt", "spillen"],
             passive: ["Hot tea"],
             comp: ["hot tea on the desk", "the green paint pot", "milk on the cloth", "cold juice on the rug"]),
        verb("spin", "spun", "spun", .ultimate,
             syn: ["spinned", "span", "spunned"],
             passive: ["Fine wool yarn"],
             comp: ["a silver web nearby", "the bike wheel fast", "across the ice rink", "fine wool into yarn"]),
        verb("spit", "spat", "spat", .ultimate,
             alts: ["spit"], syn: ["spitted", "spatten", "spoot"],
             comp: ["out the bitter seed", "sparks into the night", "out a sour cherry pit", "onto the dusty track"]),
        verb("spoil", "spoilt", "spoilt", .ultimate,
             alts: ["spoiled"], syn: ["spoilted", "spalt", "spoilen"],
             passive: ["The surprise ending"],
             comp: ["the surprise ending", "the mountain picnic", "the whole batch of milk", "a quiet evening"]),
        verb("spring", "sprang", "sprung", .ultimate,
             alts: ["sprung"], syn: ["springed", "spranged", "sprungen"],
             comp: ["to life in April", "from behind the bush", "onto the stone ledge", "up without warning"]),
        verb("stink", "stank", "stunk", .ultimate, .object,
             alts: ["stunk"], syn: ["stinked", "stanked", "stunken"],
             comp: ["like roasted garlic", "of burnt rubber", "after days in heat", "inside the wet bag"]),
        verb("weave", "wove", "woven", .ultimate,
             syn: ["weaved", "woved", "weaven"],
             passive: ["A warm wool rug"],
             comp: ["a warm wool rug", "a reed basket", "clever clues into stories", "through the busy crowd"]),
        verb("weep", "wept", "wept", .ultimate,
             syn: ["weeped", "wapt", "wepten"],
             comp: ["tears of pure joy", "openly at the finale", "silently in the rain", "after the farewell"]),

        // =========================================================================
        // LEVEL 6: GODLIKE (136–162)
        // =========================================================================
        verb("arise", "arose", "arisen", .godlike, .issue,
             conf: ["rose", "arised"], syn: ["arised", "arosed", "arisened"],
             comp: ["during the audit", "from the long debate", "at the last moment", "out of pure curiosity"]),
        verb("cling", "clung", "clung", .godlike,
             syn: ["clinged", "clang", "clunged"],
             comp: ["tightly to the rail", "to a last faint hope", "to the floating log", "to ancient customs"]),
        verb("dwell", "dwelt", "dwelt", .godlike,
             alts: ["dwelled"], syn: ["dwelted", "dwall", "dwellen"],
             comp: ["on that small error", "inside stone caves", "upon the distant past", "near the pine forest"]),
        verb("fling", "flung", "flung", .godlike,
             syn: ["flinged", "flang", "flunged"],
             passive: ["The heavy shutters"],
             comp: ["open the shutters", "a heavy pack down", "wet sand in the air", "a cloak over the chair"]),
        verb("forsake", "forsook", "forsaken", .godlike,
             syn: ["forsaked", "forsooked", "forsoken"],
             passive: ["The old castle"],
             comp: ["quiet village life", "bad habits for good", "an old promise", "comfort for adventure"]),
        verb("grind", "ground", "ground", .godlike,
             conf: ["grinded"], syn: ["grinded", "grand", "grounden"],
             passive: ["Fresh coffee beans"],
             comp: ["fresh coffee beans", "spices in a mortar", "the dull axe sharp", "wheat into fine flour"]),
        verb("mow", "mowed", "mown", .godlike,
             alts: ["mowed"], syn: ["mew", "mowden", "mawn"],
             passive: ["The steep front lawn", "The soccer pitch"],
             comp: ["the steep front lawn", "two acres of wheat", "the soccer pitch flat", "tall weeds down"]),
        verb("outgrow", "outgrew", "outgrown", .godlike,
             syn: ["outgrowed", "outgrewed", "outgrowen"],
             passive: ["Those winter boots"],
             comp: ["those winter boots", "childhood fears", "the tiny workshop", "the old bicycle"]),
        verb("overtake", "overtook", "overtaken", .godlike,
             syn: ["overtaked", "overtooked", "overtaken"],
             passive: ["The slow convoy"],
             comp: ["the slow truck uphill", "the leader on lap ten", "rivals in precision", "the freight train"]),
        verb("saw", "sawed", "sawn", .godlike,
             alts: ["sawed"], conf: ["seen"], syn: ["sawden", "sew", "sow"],
             passive: ["The fallen oak log", "Two thick planks"],
             comp: ["the fallen oak log", "two thick planks", "off a dead branch", "the iron pipe cleanly"]),
        verb("shed", "shed", "shed", .godlike,
             syn: ["shedded", "shad", "shedden"],
             passive: ["Bright light"],
             comp: ["its winter fur coat", "light on the mystery", "countless dry leaves", "a single quiet tear"]),
        verb("slay", "slew", "slain", .godlike,
             syn: ["slayed", "slewed", "slayen"],
             passive: ["The mythical dragon"],
             comp: ["the mythical dragon", "the fierce monster", "the stone giant", "the shadow beast"]),
        verb("sling", "slung", "slung", .godlike,
             syn: ["slinged", "slang", "slunged"],
             passive: ["A canvas hammock"],
             comp: ["a guitar across a shoulder", "a pack over one arm", "a hammock between pines", "mud onto the tires"]),
        verb("sow", "sowed", "sown", .godlike,
             alts: ["sowed"], syn: ["sew", "sowden", "sawn"],
             passive: ["Wildflower seeds", "Winter wheat"],
             comp: ["fresh wildflower seeds", "winter wheat early", "clover in the meadow", "seeds of curiosity"]),
        verb("stride", "strode", "stridden", .godlike,
             syn: ["strided", "stroded", "strodden"],
             comp: ["boldly onto the stage", "across the stone square", "past the tall gates", "toward the summit"]),
        verb("strive", "strove", "striven", .godlike,
             alts: ["strived"], syn: ["striveded", "stroved", "strivened"],
             comp: ["for total accuracy", "against steep odds", "to refine every draft", "for lasting harmony"]),
        verb("swell", "swelled", "swollen", .godlike, .nature,
             alts: ["swelled"], syn: ["swollened", "swoll", "swelted"],
             comp: ["after three days of rain", "high above the dock", "with melting snow", "beyond its steep banks"]),
        verb("thrust", "thrust", "thrust", .godlike,
             syn: ["thrusted", "thrast", "thrusten"],
             passive: ["The heavy door"],
             comp: ["hands into coat pockets", "the paddle underwater", "forward through waves", "the heavy door ajar"]),
        verb("tread", "trod", "trodden", .godlike,
             alts: ["trod"], syn: ["treaded", "trodded", "traden"],
             passive: ["A forgotten path"],
             comp: ["carefully on thin ice", "lightly on soft moss", "an uncharted forest path", "past fragile shells"]),
        verb("undergo", "underwent", "undergone", .godlike,
             syn: ["undergoed", "underwenten", "undergoned"],
             passive: ["A full inspection"],
             comp: ["a thorough safety check", "a bold transformation", "months of training", "three major upgrades"]),
        verb("undertake", "undertook", "undertaken", .godlike,
             syn: ["undertaked", "undertooken", "undertakeded"],
             passive: ["A polar voyage"],
             comp: ["a polar sea voyage", "complex bridge repairs", "an ambitious survey", "careful field research"]),
        verb("uphold", "upheld", "upheld", .godlike,
             syn: ["upholded", "uphelded", "upholden"],
             passive: ["The safety code", "The original ruling"],
             comp: ["the strict safety code", "an ancient tradition", "high ethical standards", "the original ruling"]),
        verb("wind", "wound", "wound", .godlike,
             conf: ["winded"], syn: ["winded", "wounded", "wand"],
             passive: ["The antique watch", "Yarn"],
             comp: ["up the pocket watch", "yarn into a neat ball", "a scarf tightly around", "wire around the coil"]),
        verb("withdraw", "withdrew", "withdrawn", .godlike,
             syn: ["withdrawed", "withdrewed", "withdrawen"],
             passive: ["The proposal"],
             comp: ["from the chess open", "all cash before Friday", "an earlier proposal", "smoothly from the race"]),
        verb("withhold", "withheld", "withheld", .godlike,
             syn: ["withholded", "withhelded", "withholden"],
             passive: ["Key evidence"],
             comp: ["key evidence initially", "the final signature", "raw figures from press", "the test results"]),
        verb("withstand", "withstood", "withstood", .godlike, .structure,
             syn: ["withstanded", "withstooded", "withstanden"],
             comp: ["hurricane-force winds", "extreme arctic cold", "decades of traffic", "intense sea pressure"]),
        verb("wring", "wrung", "wrung", .godlike,
             syn: ["wringed", "wrang", "wrunged"],
             passive: ["The soaked towel"],
             comp: ["out the soaked towel", "water from the sweater", "every drop from cloth", "wet sleeves dry"])
    ]
}
