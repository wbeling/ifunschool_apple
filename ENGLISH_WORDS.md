# English Irregular Verbs (`GameType.irregularVerbs = 46`) — Word List, Sentence Parts & Implementation Plan

> **Status:** Implemented (**Game 46 — `GameType.irregularVerbs`**) in branch `feature/v10.4`.

---

## 1. Overview & Gameplay Design

* **Game Identity:** `GameType.irregularVerbs = 46`
* **Progress Category:** `ProgressCategory.irregularVerbs`
* **SF Symbol:** `text.book.closed.fill` (iOS 14.0+, macOS 11.0+, tvOS 14.0+ — 100% iOS 15.6+ safe; `requiresIOS16 == false`)
* **Category Color:** `.indigo` (or `.teal`)
* **Core Mechanic (Context-Driven Fill-in-the-Blank):**
  * Instead of rote questions (*"What is the past simple of swim?"*), every round assembles a **semi-random contextual sentence** with a blank `___` from modular parts: time anchors, subjects, tense frames, and verb-specific complements.
  * Example:
    * Play 1: *"Yesterday, I ___ in the sea."* → `swam` | `swum` | `swimmed` | `swim`
    * Play 2: *"Last week, Maya ___ in the pool."* → `swam` | `swum` | `swimmed` | `swim`
    * Play 3 (Easy+): *"Tom has already ___ across the lake."* → `swum` | `swam` | `swimmed` | `swim`
    * Play 4 (Medium+): *"Did you ___ with dolphins last summer?"* → `swim` | `swam` | `swum` | `swimmed`
* **Progress Grid Behavior (`ProgressGridView`):**
  * Tracks all **162** verbs individually (`verb_<base>` keys, e.g., `verb_swim`).
  * Displays **only the verb in all 3 forms** (`V1` on top + `V2 • V3` underneath, with green/red/unasked status badge).
  * **No sentences are shown in the Progress View** — sentences appear exclusively during active gameplay.

### Tense & Difficulty Progression (6 Levels × 27 Verbs = 162 Total)

| Level | Verb Pool Range | Allowed Tenses / Frames | Base Hint `(to ...)` | Distractor Style |
| :--- | :--- | :--- | :--- | :--- |
| **1. Beginner** | Verbs `1–27` | Past Simple (`V2`) with clear time anchors (`Yesterday`, `Last week`, `Two days ago`) | Shown in subtext | `V1`, `V3`, plausible over-regularized `*V1+ed` |
| **2. Easy** | Verbs `28–54` (+ review `1–27` if adaptive) | Past Simple (`V2`) + Present Perfect (`V3`: `has / have already ___`) | Shown in subtext | `V1`, swapped `V2`/`V3`, fake `*V1+ed` / `*V1+en` |
| **3. Medium** | Verbs `55–81` | `V2` + `V3` + Base-form auxiliary traps (`Did you ___?`, `didn't ___`, `will ___`) | Shown in subtext | Tests `did/didn't + V1` vs `V2/V3` |
| **4. Hard** | Verbs `82–108` | `V1` + `V2` + `V3` + **Passive Voice** (`was ___ yesterday`, `has been ___`) for transitive verbs | Optional / hidden | Tight vowel shifts + regular traps |
| **5. Ultimate** | Verbs `109–135` | All active & passive frames + irregular/confusable neighbors | Hidden | Includes confusables (`fall/feel`, `flee/fly`, `lie/lay`) |
| **6. Godlike** | Verbs `136–162` | All frames (formal, literary, passive, mixed time clauses) at faster timer | Hidden | Literary irregular pairs + confusable distractors |

> **Adaptive Review Note:** In `generateGameQuestions`, all 27 verbs of the selected difficulty tier are prioritized via `selectPrioritizedItems` (so a 15-question round draws 15 distinct verbs from that level's 27-verb bucket, never repeating a verb in one game).

---

## 2. Linguistic & Quality Safety Rules

1. **`be` (`was` vs `were` agreement):**
   * Singular subjects (`I`, `She`, `He`, `Tom`, `The train`) bind strictly to `was`.
   * Plural subjects (`We`, `They`, `My friends`, `The kids`) bind strictly to `were`.
   * Negative/question/infinitive `be` binds to `be` (`will ___`, `didn't ___` → avoided or paired with `to ___` / `will ___`).
2. **Invariant Verbs (`cut`, `put`, `cost`, `hit`, `hurt`, `let`, `shut`, `bet`, `set`, `spread`, `split`, `burst`, `cast`, `broadcast`, `forecast`, `quit`, `shed`, `thrust`):**
   * Because `V1 == V2 == V3`, distractors can never duplicate the correct word. Each invariant verb defines 3 explicitly wrong synthetic distractors (e.g., `cutted`, `cat`, `cutten`; `costed`, `cast`, `costen`; `putted`, `pat`, `putten`) so all 4 tiles remain unique.
3. **Pronunciation Shift on `read` (`read / read / read`):**
   * Always includes realistic fake forms as distractors (`readed`, `red`, `rodden`) rather than competing valid spellings.
4. **Dual UK / US Valid Forms (`burnt/burned`, `learnt/learned`, `dreamt/dreamed`, `smelt/smelled`, `spelt/spelled`, `spilt/spilled`, `spoilt/spoiled`, `got/gotten`, `lit/lighted`, `knelt/kneeled`, `leapt/leaped`, `dwelt/dwelled`, `sawn/sawed`, `sewn/sewed`, `sown/sowed`, `mown/mowed`, `shined/shone`, `shrunk/shrank`, `sprung/sprang`, `sunk/sank`, `stunk/stank`, `hung/hanged`):**
   * Every `VerbEntry` tracks an `acceptedAlternates: Set<String>` list.
   * No form inside `acceptedAlternates` may EVER appear as a wrong distractor (e.g., if `burnt` is the correct option, `burned` is forbidden as a distractor; if `got` is correct for Present Perfect, `gotten` is forbidden as a distractor).
5. **Transitive vs Intransitive (`allowsPassive: Bool`):**
   * Only verbs marked `allowsPassive = true` paired with a passive patient noun (e.g., `"The window"`, `"The letter"`, `"The bridge"`, `"The cake"`) can ever spawn Passive Voice sentences (`"The window was ___ yesterday."`). Intransitive verbs (`swim`, `go`, `sleep`, `come`, `fall`, `arise`, `cling`) strictly stay in active frames.
6. **Confusable Pairs Protected:**
   * `lie` (*lie/lay/lain* — intransitive, recline) vs `lay` (*lay/laid/laid* — transitive, place something down).
   * `rise` (*rise/rose/risen* — intransitive) vs `raise` (regular distractor).
   * `hang` (*hang/hung/hung* — objects/pictures).
   * `fall` (*fall/fell/fallen*) vs `feel` (*feel/felt/felt*).

---

## 3. Technical Implementation Plan (Post-Review)

When this document is approved, implementation will span these files:
1. **`iFunSchool v2/GameModel.swift`**: Add `ProgressCategory.irregularVerbs` and `GameType.irregularVerbs = 46` (`systemIcon: "text.book.closed.fill"`, `categoryColor: .indigo`, `requiresIOS16: false`).
2. **`iFunSchool v2/QuestionGenerator+EnglishIrregularVerbs.swift`**: New extension holding the `IrregularVerbItem` model, all 162 verbs (`27` per `GameLevel`), shared modular sentence parts (`TimeAnchor`, `SubjectGroup`, `TenseFrame`, `VerbComplement`), distractor generator respecting `acceptedAlternates`, and `generateIrregularVerbs` / `makeIrregularVerbQuestion`.
3. **`iFunSchool v2/QuestionGenerator.swift`**: Wire `.irregularVerbs` in `generateQuestion`, `itemKeysForLevel`, and `generateGameQuestions`.
4. **`iFunSchool v2/ProgressGridView.swift`**: Add `.irregularVerbs` category icon and 162 compact verb cells (`V1` headline + `V2 • V3` subtitle — **no sentences**).
5. **`Localizable.xcstrings`**: Add localized UI strings (`game_irregular_verbs`, `progress_cat_irregular_verbs`, `prompt_irregular_verb_hint`, `prompt_irregular_verb_no_hint`) across all 6 app languages (`de`, `en`, `es`, `fr`, `he`, `pl`), wrapping English fill-in-the-blank sentences safely with `\u{2066}...\u{2069}` for RTL Hebrew layout.
6. **`iFunSchool.xcodeproj/project.pbxproj`**: Register `QuestionGenerator+EnglishIrregularVerbs.swift` across all 6 iOS, macOS, tvOS, and UITest targets.
7. **`iFunSchool v2UITests/QuestionGeneratorTests.swift`**: Update dynamic game count assertions (`46` / `45` pre-iOS 16) and add `testIrregularVerbsAllLevelsAndProgress` verifying 162 unique verbs (`27`/level), 4 unique non-empty options, zero valid alternate forms inside wrong distractors, and 15 distinct verbs per session.

---

## 4. Modular Sentence Building Blocks (Shared Parts)

### A. Time Anchors
* **Past Simple Front Anchors:** `Yesterday`, `Last week`, `Last month`, `Last summer`, `Two days ago`, `Last Sunday`, `Earlier today`, `Last night`, `Three years ago`, `Last Friday`, `On Monday`, `Back in 2019`, `A few days ago`, `In the morning`, `After lunch`.
* **Past Simple End Anchors:** `yesterday`, `last week`, `two days ago`, `last night`, `last summer`, `earlier today`, `on Sunday`, `a few days ago`, `last month`.
* **Present Perfect Adverbs:** `already`, `just`, `recently`, `finally`, `nearly`, `already` (plus negative `never` in non-negative complements, and question opener `Have you ever ___ ...?`).
* **Future / Trap Anchors (`V1`):** `tomorrow`, `next week`, `this evening`, `soon` (with `will ___` or `going to ___`) and past negative/question (`didn't ___ ... yesterday`, `Did ... ___ ... last week?`).

### B. Subject Groups (Matched by Verb Semantic Tag)
* **`humanStandard`** (Past & Perfect):
  * Singular: `I`, `She`, `He`, `Tom`, `Maya`, `Leo`, `Anna`, `My sister`, `My friend`, `Our teacher`, `The chef`, `Sam` *(Perf helper: `has` except `I` uses `have`)*
  * Plural: `We`, `They`, `My friends`, `The students`, `The twins`, `Our neighbors`, `The players` *(Perf helper: `have`)*
* **`singularSubject`** *(paired strictly with `was`)*: `I`, `She`, `He`, `Tom`, `Maya`, `The weather`, `The museum`, `That movie`
* **`pluralSubject`** *(paired strictly with `were`)*: `We`, `They`, `The kids`, `My parents`, `Those cookies`, `The streets`
* **`animalSubject`**: `The dog`, `The cat`, `The bird`, `The horse`, `The squirrel`, `The eagle`, `The bee`
* **`natureSubject`**: `The sun`, `The wind`, `The river`, `The tide`, `The storm`, `The smoke`, `The water`, `The fog`
* **`objectSubject`**: `The phone`, `The alarm`, `The jacket`, `The balloon`, `The boat`, `The candle`, `The glass`

### C. Sentence Frame Templates
1. **Past Simple (`V2`) — Front Anchor:** `"{PastFront}, {Subj} ___ {complement}."`
2. **Past Simple (`V2`) — End Anchor:** `"{Subj} ___ {complement} {pastEnd}."`
3. **Present Perfect (`V3`) — Statement:** `"{Subj} {haveHas} {perfAdv} ___ {complement}."`
4. **Present Perfect (`V3`) — Question:** `"Have {youTheyPlural} ever ___ {complement}?"` *(selected complements only)*
5. **Base Form (`V1`) — Past Auxiliary Trap:** `"{Subj} didn't ___ {complement} {pastEnd}."` or `"Did {subjLower} ___ {complement} {pastEnd}?"`
6. **Base Form (`V1`) — Future Trap:** `"{Subj} will ___ {complement} tomorrow."`
7. **Passive Voice (`V3`, `allowsPassive == true` only):** `"{PassivePatient} was ___ {pastEnd}."` or `"{PassivePatient} has just been ___."`

### D. Worked Combinatorial Examples

1. **`swim` (`swim / swam / swum`, Intransitive)**
   * Subject group: `humanStandard` | Complements: `in the sea`, `in the pool`, `across the lake`, `with dolphins`
   * Generated variations:
     * Beg (`V2`): `"Yesterday, I ___ in the sea."` → **swam** *(options: `swam`, `swum`, `swimmed`, `swim`)*
     * Beg (`V2`): `"Maya ___ in the pool last week."` → **swam**
     * Easy (`V3`): `"We have already ___ across the lake."` → **swum**
     * Med (`V1`): `"Did Leo ___ in the sea yesterday?"` → **swim**
2. **`break` (`break / broke / broken`, Transitive)**
   * Active complements: `the kitchen window`, `his phone screen`, `the world record`, `a glass mug`
   * Passive patients: `The old vase`, `The kitchen window`, `The secret code`
   * Generated variations:
     * Easy (`V2`): `"Two days ago, Tom ___ his phone screen."` → **broke**
     * Easy (`V3`): `"Someone has already ___ the kitchen window."` → **broken**
     * Hard (`V3` Passive): `"The old vase was ___ last night."` → **broken**
3. **`cut` (`cut / cut / cut`, Invariant Transitive)**
   * Active complements: `the fresh bread`, `the birthday cake`, `some colorful paper`, `the tall grass`
   * Passive patients: `The ribbon`, `The wedding cake`, `The budget`
   * Generated variations:
     * Beg (`V2`): `"Yesterday, the chef ___ the fresh bread."` → **cut** *(options: `cut`, `cutted`, `cat`, `cutten`)*
4. **`be` (`be / was, were / been`, Singular/Plural Split)**
   * Singular (`V2 = was`): `"Yesterday, Tom ___ at home all day."` / `"Last night, she ___ very tired."` → **was** *(options: `was`, `were`, `been`, `be`)*
   * Plural (`V2 = were`): `"Last week, my friends ___ in the mountains."` → **were** *(options: `were`, `was`, `been`, `be`)*
   * Perfect (`V3 = been`): `"We have never ___ to Japan."` / `"She has already ___ late twice."` → **been** *(options: `been`, `was`, `were`, `being`)*
5. **`lie` vs `lay` (`Hard` Tier)**
   * `lie` (*lie/lay/lain* — intransitive): `"Yesterday, the cat ___ on the warm sofa."` → **lay** *(distractors: `lain`, `laid`, `lied`)*
   * `lay` (*lay/laid/laid* — transitive): `"She carefully ___ the keys on the counter yesterday."` → **laid** *(distractors: `lay`, `lain`, `layed`)*

---

## 5. Complete Master Word List (`162` Verbs Across 6 Levels × 27 Verbs)

### Level 1: Beginner (`1–27`) — High-Frequency Everyday Verbs

| # | V1 (Base) | V2 (Past Simple) | V3 (Past Participle) | Notes / Variants | Sample Complements (Sentence Parts) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | **be** | was / were | been | Singular `was` / plural `were` split | `at home all day`, `very tired`, `late for school`, `in Paris` (`V3`: `to Rome`) |
| 2 | **have** | had | had | Active possession & meals | `breakfast at 7 a.m.`, `a great idea`, `two tickets`, `no time to wait` |
| 3 | **do** | did | done | Main verb `do` (not auxiliary) | `all the homework`, `a science project`, `the dishes`, `a great job` |
| 4 | **go** | went | gone | Intransitive (`V3` uses `gone`) | `to the cinema`, `for a long walk`, `home early`, `to the beach` |
| 5 | **come** | came | come | Intransitive | `home before dinner`, `to visit us`, `by train`, `into the room` |
| 6 | **see** | saw | seen | Transitive (`Passive`: event/comet) | `a shooting star`, `an old friend`, `that new movie`, `a rainbow` |
| 7 | **eat** | ate | eaten | Transitive | `a warm croissant`, `fresh strawberries`, `pizza for lunch`, `the whole pie` |
| 8 | **drink** | drank | drunk | Transitive | `a glass of water`, `hot green tea`, `fresh orange juice`, `cold lemonade` |
| 9 | **sleep** | slept | slept | Intransitive | `for nine hours`, `on the soft sofa`, `under the stars`, `until noon` |
| 10 | **run** | ran | run | Intransitive / distance | `five kilometers`, `through the park`, `to catch the bus`, `along the river` |
| 11 | **swim** | swam | swum | Intransitive | `in the sea`, `in the pool`, `across the lake`, `near the coral reef` |
| 12 | **write** | wrote | written | Transitive (`Passive`: book/song) | `a long letter`, `an email`, `a short story`, `a thank-you note` |
| 13 | **read** | read | read | Invariant spelling; pronunciation shift | `an exciting chapter`, `the morning paper`, `three comic books`, `the instructions` |
| 14 | **speak** | spoke | spoken | Active & language | `with the manager`, `three languages`, `clearly to the class`, `about the plan` |
| 15 | **give** | gave | given | Transitive | `a birthday gift`, `a helpful hint`, `her seat on the bus`, `the dog a treat` |
| 16 | **take** | took | taken | Transitive | `the early train`, `a deep breath`, `ten photos`, `my umbrella` |
| 17 | **make** | made | made | Transitive | `chocolate pancakes`, `a paper plane`, `a clever joke`, `a wooden birdhouse` |
| 18 | **get** | got | got | UK `got` / US `gotten` protected | `a funny postcard`, `the top prize`, `lost in the mall`, `a new backpack` |
| 19 | **buy** | bought | bought | Transitive | `fresh apples`, `train tickets`, `a warm scarf`, `a guitar` |
| 20 | **find** | found | found | Transitive (`find ≠ found`) | `a silver coin`, `the missing key`, `a quiet cafe`, `an old map` |
| 21 | **know** | knew | known | Stative / Transitive | `the right answer`, `her phone number`, `the whole story`, `about the surprise` |
| 22 | **say** | said | said | Transitive | `nothing at all`, `a kind word`, `"good luck" softly`, `the magic words` |
| 23 | **tell** | told | told | Transitive | `a funny story`, `the whole truth`, `everyone the news`, `a campfire tale` |
| 24 | **sit** | sat | sat | Intransitive (`sit ≠ set`) | `near the window`, `on the wooden bench`, `by the fireplace`, `in the front row` |
| 25 | **sing** | sang | sung | Active / Transitive | `a cheerful song`, `in the choir`, `around the campfire`, `under the shower` |
| 26 | **put** | put | put | Invariant verb | `the books on the shelf`, `the milk in the fridge`, `the key in his pocket`, `on a warm coat` |
| 27 | **cut** | cut | cut | Invariant verb | `the fresh bread`, `the birthday cake`, `some colorful paper`, `the rope cleanly` |

---

### Level 2: Easy (`28–54`) — Core School & Everyday Irregulars

| # | V1 (Base) | V2 (Past Simple) | V3 (Past Participle) | Notes / Variants | Sample Complements (Sentence Parts) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 28 | **begin** | began | begun | `i -> a -> u` pattern | `the piano lesson`, `writing a diary`, `the mountain hike`, `to rain heavily` |
| 29 | **break** | broke | broken | Transitive & Passive | `the kitchen window`, `his phone screen`, `the world record`, `a porcelain cup` |
| 30 | **bring** | brought | brought | `-ought` cluster | `homemade cookies`, `an extra charger`, `sunny weather`, `the board game` |
| 31 | **build** | built | built | Transitive & Passive | `a tall sandcastle`, `a wooden bridge`, `a LEGO spaceship`, `a cozy cabin` |
| 32 | **catch** | caught | caught | `-aught` cluster | `the morning bus`, `a bright butterfly`, `the flying ball`, `a sudden cold` |
| 33 | **choose** | chose | chosen | Transitive & Passive | `the blue backpack`, `a window seat`, `the toughest level`, `her favorite book` |
| 34 | **draw** | drew | drawn | Transitive & Passive | `a detailed map`, `a portrait in pencil`, `a cute dragon`, `the curtains shut` |
| 35 | **drive** | drove | driven | Active & Transitive | `across the bridge`, `an electric car`, `to the coast`, `along the highway` |
| 36 | **fall** | fell | fallen | Intransitive (`fall ≠ feel`) | `off the bicycle`, `asleep on the sofa`, `onto the soft snow`, `from the tall oak` |
| 37 | **feel** | felt | felt | Stative / Linking (`feel ≠ fall`) | `much better`, `proud of the team`, `the cold ocean breeze`, `super excited` |
| 38 | **fly** | flew | flown | Intransitive (`fly ≠ flee`) | `over the Alps`, `to London`, `high in the sky`, `a colorful kite` |
| 39 | **forget** | forgot | forgotten | Transitive | `the Wi-Fi password`, `to lock the door`, `his lunchbox`, `my birthday` |
| 40 | **hear** | heard | heard | Transitive (`hear ≠ here`) | `a strange noise`, `the church bells`, `that rumor`, `the birds singing` |
| 41 | **keep** | kept | kept | Transitive & Passive | `the secret safe`, `every receipt`, `a travel journal`, `his promise` |
| 42 | **leave** | left | left | Intransitive / Transitive | `the house at dawn`, `an umbrella on the train`, `early for work`, `a polite message` |
| 43 | **lose** | lost | lost | Transitive (`lose ≠ loose`) | `her house keys`, `the chess match`, `track of time`, `his favorite scarf` |
| 44 | **meet** | met | met | Transitive (`meet ≠ meat`) | `outside the museum`, `an astronaut`, `near the fountain`, `for coffee` |
| 45 | **pay** | paid | paid | Orthographic `-ay -> -aid` | `by credit card`, `for the movie tickets`, `the electricity bill`, `close attention` |
| 46 | **ride** | rode | ridden | Transitive | `a mountain bike`, `a brown horse`, `the roller coaster`, `the subway downtown` |
| 47 | **sell** | sold | sold | Transitive & Passive | `all the lemonade`, `his old skateboard`, `concert tickets`, `fresh honey` |
| 48 | **send** | sent | sent | Transitive & Passive | `a postcard from Spain`, `an urgent email`, `a funny photo`, `the package by air` |
| 49 | **stand** | stood | stood | Intransitive | `in a long line`, `on top of the hill`, `by the front gate`, `in silence` |
| 50 | **win** | won | won | Transitive & Passive | `the gold medal`, `the science fair`, `the final match`, `first prize` |
| 51 | **think** | thought | thought | `-ought` cluster | `about the puzzle`, `it was a joke`, `carefully before speaking`, `of a clever plan` |
| 52 | **teach** | taught | taught | `-aught` cluster | `us a new chord`, `French at school`, `her dog a trick`, `coding to beginners` |
| 53 | **spend** | spent | spent | Transitive (`-d -> -t`) | `the weekend at grandma's`, `all her pocket money`, `two hours studying`, `a day at the zoo` |
| 54 | **wear** | wore | worn | Transitive & Passive | `a bright yellow raincoat`, `warm wool gloves`, `sunglasses inside`, `a vintage helmet` |

---

### Level 3: Medium (`55–81`) — Common Narrative & Dual-Pattern Verbs

| # | V1 (Base) | V2 (Past Simple) | V3 (Past Participle) | Notes / Variants | Sample Complements (Sentence Parts) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 55 | **become** | became | become | Linking verb (`V1 == V3`) | `a skilled pilot`, `very quiet`, `famous overnight`, `best friends` |
| 56 | **bite** | bit | bitten | Animal/human subjects | `into a crisp apple`, `the mail carrier's shoe`, `on a hard walnut`, `his lip nervously` |
| 57 | **blow** | blew | blown | Wind/human subjects | `out the birthday candles`, `strong gusts across the bay`, `the dry leaves away`, `up ten balloons` |
| 58 | **burn** | burnt / burned | burnt / burned | Accepted alt protected (`burned`) | `the garlic toast`, `brightly in the fireplace`, `a hole in the paper`, `too much fuel` |
| 59 | **cost** | cost | cost | Invariant (`Object` subjects) | `almost fifty euros`, `way too much`, `a small fortune`, `half as much` |
| 60 | **dream** | dreamt / dreamed | dreamt / dreamed | Accepted alt protected (`dreamed`) | `about flying over clouds`, `of visiting Mars`, `about winning the cup`, `something bizarre` |
| 61 | **feed** | fed | fed | Transitive & Passive | `the hungry ducks`, `the stray cat`, `fresh hay to the pony`, `the fish twice` |
| 62 | **fight** | fought | fought | `-ought` cluster | `bravely in the final round`, `off a strong flu`, `for clean rivers`, `through the snowstorm` |
| 63 | **grow** | grew | grown | Active & Transitive | `tall sunflowers`, `three centimeters taller`, `much darker outside`, `tomatoes on the balcony` |
| 64 | **hide** | hid | hidden | Transitive & Reflexive | `behind the curtain`, `the treasure chest`, `under the bed`, `the spare key safely` |
| 65 | **hit** | hit | hit | Invariant Transitive | `the target cleanly`, `a massive home run`, `the snooze button`, `the brakes quickly` |
| 66 | **hold** | held | held | Transitive & Passive | `the heavy trophy`, `an umbrella over us`, `the door open`, `her breath for ten seconds` |
| 67 | **hurt** | hurt | hurt | Invariant verb | `his left ankle`, `my elbow on the desk`, `for a few days`, `her feelings accidentally` |
| 68 | **learn** | learnt / learned | learnt / learned | Accepted alt protected (`learned`) | `fifty new words`, `how to juggle`, `to play the cello`, `a valuable lesson` |
| 69 | **lend** | lent | lent | `lend ≠ borrow` (`-d -> -t`) | `me a blue pen`, `his raincoat to Sam`, `ten dollars to Alex`, `us a camping tent` |
| 70 | **let** | let | let | Invariant verb | `the dog out into the yard`, `her try again`, `the balloons float up`, `us enter early` |
| 71 | **mean** | meant | meant | `-ea-` vowel shift | `every single word`, `no harm at all`, `something totally different`, `the end of summer` |
| 72 | **ring** | rang | rung | Sound/bell subjects | `the loud doorbell`, `twice before noon`, `through the quiet hall`, `the alarm clock` |
| 73 | **shine** | shone | shone | Nature/light (`shined` protected) | `brightly all afternoon`, `a flashlight into the cave`, `over the calm bay`, `like polished silver` |
| 74 | **show** | showed | shown | `V2` regular `-ed`, `V3` `-n` | `us her sketchbook`, `everybody the shortcut`, `great courage`, `the secret room` |
| 75 | **shut** | shut | shut | Invariant Transitive | `the wooden gate`, `all the windows`, `his laptop loudly`, `down the old server` |
| 76 | **steal** | stole | stolen | Transitive & Passive | `the priceless painting`, `the cookies from the jar`, `second base`, `the spotlight` |
| 77 | **throw** | threw | thrown | Transitive & Passive | `the frisbee across the field`, `a surprise party`, `a pebble into the pond`, `the ball cleanly` |
| 78 | **understand** | understood | understood | Transitive & Passive | `the tricky math proof`, `every word in French`, `the map immediately`, `the safety rules` |
| 79 | **wake** | woke | woken | Active / Phrasal `up` | `up before sunrise`, `to the sound of rain`, `everyone in the tent`, `up early on Sunday` |
| 80 | **sweep** | swept | swept | `-eep -> -ept` pattern | `all the autumn leaves`, `the dusty porch`, `across the valley`, `every corner clean` |
| 81 | **swing** | swung | swung | `V2 == V3 = swung` (NO *swang*) | `from the rope ladder`, `the tennis racket`, `on the playground seat`, `the heavy gate open` |

---

### Level 4: Hard (`82–108`) — Passive Voice, Confusables & Vowel Shifts

| # | V1 (Base) | V2 (Past Simple) | V3 (Past Participle) | Notes / Variants | Sample Complements (Sentence Parts) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 82 | **beat** | beat | beaten | `V1 == V2`, distinct `V3` | `the defending champions`, `the egg whites`, `his own time record`, `on the brass drum` |
| 83 | **bend** | bent | bent | `-d -> -t` | `the copper wire`, `down to tie his shoe`, `under the heavy snow`, `the rules slightly` |
| 84 | **bet** | bet | bet | Invariant (`betted` synthetic decoy forbidden? `bet` only) | `five dollars on the match`, `on the underdog`, `all his chips`, `that it would snow` |
| 85 | **bleed** | bled | bled | `-ee- -> -e-` | `slightly after the scrape`, `for a minute`, `onto the clean bandage`, `red ink` |
| 86 | **deal** | dealt | dealt | Transitive & Passive | `out the playing cards`, `with the sudden rush`, `fairly with everyone`, `a tough blow` |
| 87 | **dig** | dug | dug | `V2 == V3 = dug` | `a deep hole in the garden`, `through the snowdrift`, `for ancient fossils`, `up a buried jar` |
| 88 | **forgive** | forgave | forgiven | Prefix `for-` + `give` | `her friend's mistake`, `the rude remark`, `everyone right away`, `the late arrival` |
| 89 | **freeze** | froze | frozen | Weather & Transitive/Passive | `over the whole pond`, `fresh berries for winter`, `in total surprise`, `the pipes overnight` |
| 90 | **hang** | hung | hung | Object hanging (`hanged` avoided) | `the framed photo on the wall`, `her wet coat by the stove`, `colorful lanterns outside`, `upside down` |
| 91 | **lay** | laid | laid | Transitive (`lay ≠ lie`) | `the keys on the counter`, `a soft blanket on the grass`, `the foundations of the house`, `down her violin` |
| 92 | **lead** | led | led | `V2/V3 = led` (`lead` metal trap) | `the hikers up the ridge`, `the orchestra gracefully`, `the league by six points`, `to a dead end` |
| 93 | **lie** | lay | lain | Intransitive (`lie ≠ lay`) | `on the warm sofa`, `awake listening to owls`, `quietly in the shade`, `snow-covered all January` |
| 94 | **light** | lit | lit | Accepted alt protected (`lighted`) | `ten small candles`, `the wooden campfire`, `up the dark hallway`, `the stage with lanterns` |
| 95 | **rise** | rose | risen | Intransitive (`rise ≠ raise`) | `behind the misty hills`, `above the treetops`, `sharply this week`, `like warm steam` |
| 96 | **set** | set | set | Invariant Transitive & Sun | `behind the western cliffs`, `a new world record`, `the alarm for 6:00`, `the table for guests` |
| 97 | **shake** | shook | shaken | Transitive & Passive | `the bottle before pouring`, `hands warmly`, `during the tiny tremor`, `the snow off his boots` |
| 98 | **shoot** | shot | shot | Sports/photo focus | `a stunning documentary`, `the puck into the top corner`, `past the finish line`, `a brilliant goal` |
| 99 | **sink** | sank | sunk | `i -> a -> u` (`sank/sunk` protected) | `beneath the icy waves`, `into the soft armchair`, `the wooden ship in storms`, `slowly into the mud` |
| 100 | **slide** | slid | slid | `-i- -> -i-` short vowel | `across the frozen pond`, `under the wooden fence`, `open the heavy glass door`, `down the snowy hill` |
| 101 | **smell** | smelt / smelled | smelt / smelled | Accepted alt protected (`smelled`) | `like freshly baked bread`, `smoke from a campfire`, `the rain before it fell`, `terrible in the fridge` |
| 102 | **stick** | stuck | stuck | `V2 == V3 = stuck` | `a stamp onto the envelope`, `in heavy traffic`, `a bright note on the fridge`, `together during hard times` |
| 103 | **sting** | stung | stung | Insect/jellyfish subjects | `him on the thumb`, `his eyes from the cold wind`, `anyone near the hive`, `sharply like a wasp` |
| 104 | **strike** | struck | struck | Clock/lightning/idea | `the old oak tree`, `twelve times at midnight`, `everyone as genius`, `a golden chord` |
| 105 | **swear** | swore | sworn | `V2 -ore`, `V3 -orn` | `to keep the promise`, `under oath`, `loudly when he tripped`, `never to tell anyone` |
| 106 | **tear** | tore | torn | `V2 tore`, `V3 torn` (NO *teared*) | `a page out of the notebook`, `her coat on a branch`, `the letter into strips`, `the ribbon open` |
| 107 | **spread** | spread | spread | Invariant Transitive | `butter on the warm toast`, `a picnic blanket outside`, `rapidly across the town`, `its wide wings` |
| 108 | **split** | split | split | Invariant Transitive | `the pizza into eight slices`, `the bill evenly`, `open like a ripe pod`, `the team into pairs` |

---

### Level 5: Ultimate (`109–135`) — Upper-Intermediate & Confusable Irregulars

| # | V1 (Base) | V2 (Past Simple) | V3 (Past Participle) | Notes / Variants | Sample Complements (Sentence Parts) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 109 | **awake** | awoke | awoken | Formal/literary (`awaked` avoided) | `to birdsong at sunrise`, `from a vivid dream`, `the sleeping dragon`, `at the crack of dawn` |
| 110 | **bear** | bore | borne | Carry/endure (`born` protected) | `the heavy wooden beam`, `a striking resemblance`, `no grudge at all`, `the cold wind bravely` |
| 111 | **bind** | bound | bound | `-ind -> -ound` | `the old manuscripts in leather`, `the broken oar with rope`, `both sides to the contract`, `the loose pages neatly` |
| 112 | **breed** | bred | bred | `-ee- -> -e-` | `rare mountain ponies`, `tame carrier pigeons`, `deep mistrust`, `award-winning orchids` |
| 113 | **broadcast** | broadcast | broadcast | Invariant (`-ed` avoided) | `the concert live`, `the eclipse around the world`, `an emergency alert`, `the championship final` |
| 114 | **burst** | burst | burst | Invariant (`bursted` wrong!) | `into loud laughter`, `through the closed doors`, `like an overfull balloon`, `into bright flames` |
| 115 | **cast** | cast | cast | Invariant | `long shadows across the lawn`, `his fishing line far out`, `a spell over the valley`, `her vote early` |
| 116 | **creep** | crept | crept | `-eep -> -ept` | `quietly up the stairs`, `through the tall grass`, `closer to the campfire`, `slowly over the hills` |
| 117 | **flee** | fled | fled | `flee ≠ fly` | `before the rising flood`, `into the dense forest`, `from the burning barn`, `across the border` |
| 118 | **forbid** | forbade | forbidden | Formal (`forbade` V2) | `phones inside the theater`, `anyone from climbing the roof`, `swimming during the storm`, `flash photography` |
| 119 | **forecast** | forecast | forecast | Invariant (`forecasted` protected) | `heavy snow for Friday`, `a sharp drop in prices`, `calm seas all weekend`, `record summer heat` |
| 120 | **kneel** | knelt / kneeled | knelt / kneeled | Accepted alt protected (`kneeled`) | `beside the injured puppy`, `down in the mud`, `on the garden cushion`, `near the fireplace` |
| 121 | **leap** | leapt / leaped | leapt / leaped | Accepted alt protected (`leaped`) | `over the wooden hurdle`, `across the narrow stream`, `to her feet happily`, `into the clear water` |
| 122 | **overcome** | overcame | overcome | `V1 == V3` | `his fear of heights`, `every technical hurdle`, `the steep mountain pass`, `a tough injury` |
| 123 | **quit** | quit | quit | Invariant (`quitted` protected) | `his job in May`, `smoking for good`, `right before the finish`, `after three tries` |
| 124 | **seek** | sought | sought | `-ought` pattern | `shelter from the hail`, `expert medical advice`, `answers in the archive`, `a quieter neighborhood` |
| 125 | **sew** | sewed | sewn | `V2` `-ed`, `V3` `-n` (`sewed` alt alt) | `a silver button back on`, `the torn sail tightly`, `her own winter cloak`, `two patches onto his jeans` |
| 126 | **shrink** | shrank | shrunk | `i -> a -> u` (`shrunk` alt) | `in the hot wash`, `under the bright spotlight`, `to half its size`, `during the drought` |
| 127 | **spell** | spelt / spelled | spelt / spelled | Accepted alt protected (`spelled`) | `my last name wrong`, `the tricky word correctly`, `trouble for the crew`, `out every letter` |
| 128 | **spill** | spilt / spilled | spilt / spilled | Accepted alt protected (`spilled`) | `hot tea over the keyboard`, `the paint bucket`, `milk on the tablecloth`, `over the rim` |
| 129 | **spin** | spun | spun | `V2 == V3 = spun` | `a silver web in the corner`, `the bicycle wheel fast`, `across the icy rink`, `an amazing yarn` |
| 130 | **spit** | spat | spat | `V2 = spat / spit` (`spit` alt protected) | `out the bitter seed`, `sparks into the night`, `rain against the glass`, `onto the dusty ground` |
| 131 | **spoil** | spoilt / spoiled | spoilt / spoiled | Accepted alt protected (`spoiled`) | `the surprise ending`, `in the warm heat`, `our mountain picnic`, `the whole batch of milk` |
| 132 | **spring** | sprang | sprung | `i -> a -> u` (`sprung` alt) | `to life in April`, `out from behind the bush`, `onto the kitchen counter`, `a sudden leak` |
| 133 | **stink** | stank | stunk | `i -> a -> u` (`stunk` alt) | `like rotten garlic`, `up the whole locker room`, `after days in the sun`, `of burnt rubber` |
| 134 | **weave** | wove | woven | `weaved` wrong here | `a warm wool rug`, `a basket out of reeds`, `clever clues into the plot`, `through the heavy crowd` |
| 135 | **weep** | wept | wept | `-eep -> -ept` | `tears of pure joy`, `openly at the finale`, `silently into her scarf`, `over the lost kitten` |

---

### Level 6: Godlike (`136–162`) — Literary, Advanced & Formal Irregulars

| # | V1 (Base) | V2 (Past Simple) | V3 (Past Participle) | Notes / Variants | Sample Complements (Sentence Parts) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 136 | **arise** | arose | arisen | Formal Intransitive (`arise ≠ rise`) | `unexpectedly from the debate`, `during the software audit`, `at the very last moment`, `out of pure curiosity` |
| 137 | **cling** | clung | clung | `V2 == V3 = clung` | `tightly to the cliff rail`, `to his last hope`, `like wet snow to boots`, `to the floating log` |
| 138 | **dwell** | dwelt / dwelled | dwelt / dwelled | Accepted alt protected (`dwelled`) | `on that small mistake`, `deep inside stone caves`, `upon the distant past`, `near the pine forest` |
| 139 | **fling** | flung | flung | `V2 == V3 = flung` | `open the heavy shutters`, `his backpack onto the bed`, `wet sand into the air`, `the cloak over his shoulders` |
| 140 | **forsake** | forsook | forsaken | Formal / Literary | `his quiet village life`, `old habits for good`, `his loyal friends`, `comfort for adventure` |
| 141 | **grind** | ground | ground | `-ind -> -ound` | `fresh espresso beans`, `to a sudden halt`, `spices in a stone mortar`, `the rusty axe blade sharp` |
| 142 | **mow** | mowed | mown | `V2` `-ed`, `V3` `mown` (`mowed` alt) | `the steep front lawn`, `two acres of golden wheat`, `the soccer pitch neatly`, `the tall weeds down` |
| 143 | **outgrow** | outgrew | outgrown | Prefix `out-` + `grow` | `his winter boots by March`, `childhood fears`, `the tiny startup office`, `his older bike` |
| 144 | **overtake** | overtook | overtaken | Prefix `over-` + `take` | `the slow truck on the hill`, `the leader on the last lap`, `their rivals in sales`, `dark clouds above us` |
| 145 | **saw** | sawed | sawn | `saw` V1 ≠ `saw` (V2 of `see`!) | `the fallen oak log`, `two thick planks cleanly`, `off the broken branch`, `the metal pipe in half` |
| 146 | **shed** | shed | shed | Invariant (`shedded` wrong) | `its silver winter coat`, `bright light on the case`, `countless dry leaves`, `a quiet tear` |
| 147 | **slay** | slew | slain | Formal / Epic | `the mythical dragon`, `the fierce beast`, `the ancient giant`, `evil shadows in the legend` |
| 148 | **sling** | slung | slung | `V2 == V3 = slung` | `his guitar across his back`, `a heavy pack over one arm`, `mud onto the fenders`, `a hammock between two pines` |
| 149 | **sow** | sowed | sown | `V3 sown` (`sowed` alt protected) | `fresh wildflower seeds`, `winter wheat before frost`, `confusion among the team`, `clover across the meadow` |
| 150 | **stride** | strode | stridden | Intransitive | `confidently onto the stage`, `across the cobblestone square`, `past the stunned guards`, `toward the summit` |
| 151 | **strive** | strove | striven | Formal (`strived` protected) | `for total accuracy`, `against steep odds`, `to improve every draft`, `for lasting peace` |
| 152 | **swell** | swelled | swollen | `V2 swelled`, `V3 swollen` | `after the ankle sprain`, `with sudden pride`, `from three days of rain`, `far beyond its banks` |
| 153 | **thrust** | thrust | thrust | Invariant | `his hands deep into pockets`, `the heavy paddle underwater`, `forward through the waves`, `the wooden door ajar` |
| 154 | **tread** | trod | trodden | Formal (`trod` alt protected) | `carefully across thin ice`, `lightly on the mossy path`, `a forgotten trail`, `on fragile seashells` |
| 155 | **undergo** | underwent | undergone | Prefix `under-` + `go` | `a thorough safety check`, `a stunning transformation`, `months of rigorous training`, `three major upgrades` |
| 156 | **undertake** | undertook | undertaken | Prefix `under-` + `take` | `a daring polar voyage`, `complex bridge repairs`, `an ambitious study`, `careful field research` |
| 157 | **uphold** | upheld | upheld | Legal / Formal | `the strict safety code`, `an ancient tradition`, `their high standards`, `the original ruling` |
| 158 | **wind** | wound | wound | Pronounced `/waɪnd/` → `/waʊnd/` | `up the antique pocket watch`, `along the steep mountain road`, `yarn into a neat ball`, `down the steep river bend` |
| 159 | **withdraw** | withdrew | withdrawn | Prefix `with-` + `draw` | `from the tennis open`, `all cash before Friday`, `their earlier proposal`, `troops from the ridge` |
| 160 | **withhold** | withheld | withheld | Formal Transitive | `key evidence until trial`, `his final approval`, `salary details from press`, `vital test results` |
| 161 | **withstand** | withstood | withstood | Object/Structure subjects | `hurricane-force winds`, `extreme arctic cold`, `decades of heavy traffic`, `intense ocean pressure` |
| 162 | **wring** | wrung | wrung | `V2 == V3 = wrung` | `out the soaked towel`, `his cold hands nervously`, `every drop from the sponge`, `water from the wool sweater` |

---

## 6. Quick Review Questions Before Implementation

Please check and let me know if you want any adjustments before I build this:

1. **Verb List & Tiers:** Are **162 verbs (27 per level)** good, or would you like any specific verbs added, removed, or moved between tiers?
2. **UK vs US Variant Preference:** Is preferring **standard international / British** forms as primary display where split (`got/got` with `gotten` accepted as non-distractor; `burnt/learned` protected against alternate traps) good, or do you prefer pure **American (`gotten`, `learned`, `dreamed`, `burned`)** or **British (`got`, `learnt`, `dreamt`, `burnt`)** display?
3. **Base Verb Hint `(to swim)`:** Plan puts `(to swim)` in the subtext on **Beginner / Easy / Medium**, and hides it on **Hard / Ultimate / Godlike**. Prefer always shown, or graduated like that?
4. **Audio Integration (Optional Bonus):** Since `AVSpeechSynthesizer` is already built in Game 45, would you like an optional **"Speak Completed Sentence"** button in the feedback / detail state, or keep Game 46 purely text-based?
