# Implementation Plan v10.3 — Track A (All 12 New Levels: A1–A12)

## Locked Decisions (v10.3)

* **Target Branch:** `feature/v10.3`
* **Scope:** **Track A** — all 12 new games (**A1–A12**), expanding `GameType` from **21 → 33** (`rawValue` `22...33`).
* **Engine Compatibility:** Preserves the existing 4-answer single-choice loop (15 questions/round, 6 difficulty tiers `Beginner` → `Godlike`, `maxTime` `20s → 45s`, `scoreMultiplier` `1.0× → 2.667×`) with minimal, backward-compatible visual prompt additions to `Question` and `GameView`.
* **Progression & Streak Cap:** Dynamically derived from `GameType.allCases.count` (growing from **21 → 33** days/games; total Gold Stars `33 × 6 = 198`).
* **Visual Assets Policy:** **Prefer SF Symbols** wherever native symbols are clear (`promptSymbolName` + `promptSymbolColorName`); use **Swift `CoreGraphics` generator scripts** emitting crisp `@2x`/`@3x` PNGs into `Imagea/AssetsV2.xcassets/` for **Analog Clocks (A2)**, **Country Silhouettes (A3)**, **Music Notation (A9)**, and **Road & Traffic Signs (A11)** (compositing SF Symbols inside Vienna Convention frames where possible).
* **Supported Platforms & Languages:** iOS, macOS, tvOS (including Focus Engine navigation & Dark/Light Mode); 6 languages (`en`, `pl`, `de`, `es`, `fr`, `he` with RTL safety).

---

## Complete Registry of All 12 New Games (`GameType` 22–33)

| Raw ID | `GameType` Case | Plan ID & Title | Category Color | SF Symbol (`systemIcon`) | Progress Tracking (`ProgressCategory`) | Prompt Mode | Localization Keys |
| :---: | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `22` | `.binaryNumbers` | **A1** — Binary & Hex Numbers | `.indigo` | `cpu.fill` | `.binaryNumbers` (~120 items + procedural Godlike) | Text | `game_binary_numbers` / `progress_cat_binary` |
| `23` | `.worldCurrencies` | **A4** — World Currencies | `.orange` | `banknote.fill` | `.worldCurrencies` (~100 currencies) | Text | `game_world_currencies` / `progress_cat_currencies` |
| `24` | `.greekAlphabet` | **A5** — Greek Alphabet & Science Symbols | `.indigo` | `sum` | `.greekAlphabet` (~72 items) | Text | `game_greek_alphabet` / `progress_cat_greek` |
| `25` | `.physicsFormulas` | **A6** — Physics Units & Formulas | `.teal` | `bolt.fill` | `.physicsFormulas` (~90 items) | Text | `game_physics_formulas` / `progress_cat_physics` |
| `26` | `.primesDivisibility` | **A8** — Primes, Divisibility & GCD/LCM | `.blue` | `number.square.fill` | `.primesDivisibility` (~90 items + procedural) | Text | `game_primes_divisibility` / `progress_cat_primes` |
| `27` | `.memorySequence` | **A12** — Memory: Sequence & Reverse | `.purple` | `arrow.uturn.backward.circle.fill` | `nil` (procedural, like existing memory games) | `memorySteps` | `game_memory_sequence` |
| `28` | `.geometry` | **A7** — Geometry: Angles, Shapes & Trig | `.blue` | `triangle.fill` | `.geometry` (~100 items + procedural) | SF Symbols + Text | `game_geometry` / `progress_cat_geometry` |
| `29` | `.astronomy` | **A10** — Solar System & Astronomy | `.indigo` | `moon.stars.fill` | `.astronomy` (~85 items) | SF Symbols + Text | `game_astronomy` / `progress_cat_astronomy` |
| `30` | `.analogClock` | **A2** — Analog Clock / Telling Time | `.teal` | `clock.fill` | `.analogClock` (~120 clock faces) | Generated PNG (`Clocks/`) + optional caption | `game_analog_clock` / `progress_cat_clock` |
| `31` | `.musicNotation` | **A9** — Music Notation — Visual | `.pink` | `music.note` | `.musicNotation` (~90 items) | Generated PNG (`Music/`) | `game_music_notation` / `progress_cat_music` |
| `32` | `.trafficSigns` | **A11** — Road & Traffic Signs | `.red` | `signpost.right.fill` | `.trafficSigns` (~80 signs) | Generated PNG w/ SF Symbols (`TrafficSigns/`) | `game_traffic_signs` / `progress_cat_traffic` |
| `33` | `.countrySilhouettes` | **A3** — Country Silhouettes | `.orange` | `map.fill` | `.countrySilhouettes` (203 countries) | Generated Template PNG (`Silhouettes/`) | `game_country_silhouettes` / `progress_cat_silhouettes` |

---

## Phase 0: Core Engine Prep, Dynamic Scaling (`21 → 33`) & Cleanups

### 1. Extend `Question` Model (`iFunSchool v2/QuestionGenerator.swift`)
Add optional, backward-compatible visual prompt fields with default values (leaving `flagImageName: String? = nil` untouched so all 21 existing games compile without changes):

```swift
struct Question {
    // ... existing properties ...
    let promptSymbolName: String?
    let promptSymbolColorName: String?
    let promptImageIsTemplate: Bool
    let promptImageCaption: String?

    init(
        itemKey: String = "",
        text: String,
        subtext: String? = nil,
        options: [String],
        correctIndex: Int,
        maxTime: Double,
        flagImageName: String? = nil,
        memorySteps: [String]? = nil,
        memoryGridItems: [MemoryGridItem]? = nil,
        memoryPreviewSeconds: Double? = nil,
        promptSymbolName: String? = nil,
        promptSymbolColorName: String? = nil,
        promptImageIsTemplate: Bool = false,
        promptImageCaption: String? = nil
    )
}
```

### 2. Update `GameView.swift` (`iFunSchool v2/GameView.swift`)
* **SF Symbol Prompt Rendering:** In `questionCard(...)`, check `if let symbolName = question.promptSymbolName` to render a large crisp SF Symbol (`Image(systemName: symbolName)`), tinted via `colorFromName(...)` when `promptSymbolColorName` is set or `.primary` otherwise.
* **Template Image Mode:** When rendering `question.flagImageName`, if `question.promptImageIsTemplate == true`, apply `.renderingMode(.template)` and `.foregroundColor(.primary)` (without a rectangular border frame) so **Country Silhouettes** adapt cleanly to Light and Dark Mode.
* **Optional Image Caption:** When `question.promptImageCaption` is non-nil, render a bold secondary/primary pill or caption label directly beneath the image (used by **Godlike Analog Clock** for `"+35 min"` / `"-20 min"` time-offset questions).
* **Bug Fix:** Fix the tvOS `flagMaxHeight` typo at line 1186 (`return 2102` → `return 210`).

### 3. Dynamic Game Count (`21` → `GameType.allCases.count`) Across 5 Files
Replace hardcoded `21`, `20`, and `126` constants so unlocking, star caps, and daily streaks automatically scale from `21` to `33` (and any future additions):

1. `iFunSchool v2/GameListViewModel.swift`:
   * Replace `private let gamesPerPage = 21` with `private var gamesPerPage: Int { GameType.allCases.count }`.
2. `iFunSchool v2/ScoreStorage.swift`:
   * Replace hardcoded `20` and `21` in `effectiveGoldStars` and `isStarLimitReached` with:
     ```swift
     let totalGames = GameType.allCases.count
     let maxFreeStars = (totalGames - 1) + min(StreakTracker.shared.streakCount, totalGames)
     ```
3. `iFunSchool v2/StreakTracker.swift`:
   * Replace hardcoded `21` (lines 114, 129, 171, 181) with:
     ```swift
     var maxStreakDays: Int { GameType.allCases.count }
     ```
4. `iFunSchool v2/StreakView.swift`:
   * Replace hardcoded `21` / `21.0` (lines 51, 77, 78, 83, 117, 130, 134) with `streakTracker.maxStreakDays` (`Double(streakTracker.maxStreakDays)` for percentages and progress bar ratio).
5. `iFunSchool v2/StoreKitService.swift`:
   * Replace `return 126` in `goldStarsLimit` (lines 81–83) with `GameType.allCases.count * GameLevel.allCases.count` (`33 × 6 = 198`).

### 4. Deduplicate Existing Switches
* `iFunSchool v2/GameRowView.swift`: Replace the duplicated `iconBackgroundColor` switch (lines 306–319) with `game.gameType.categoryColor`.
* `iFunSchool v2/ContentView.swift`: Replace the duplicated `categoryForGameType` switch (lines 591–607) with `gameType.progressCategory ?? .addition`.

### 5. Modular File Organization & Xcode Project Registration
* `QuestionGenerator.swift` is already 4,007 lines. Split new generators cleanly into 3 extension files:
  * `iFunSchool v2/QuestionGenerator+TrackAText.swift` (A1, A4, A5, A6, A8, A12)
  * `iFunSchool v2/QuestionGenerator+TrackASymbols.swift` (A7, A10)
  * `iFunSchool v2/QuestionGenerator+TrackAGraphics.swift` (A2, A3, A9, A11)
* > **Critical `project.pbxproj` Pitfall:** `iFunSchool v2/` is **not** a `PBXFileSystemSynchronizedRootGroup`. Every newly created `.swift` file **must** be registered in `iFunSchool.xcodeproj/project.pbxproj` across all **6 targets** (`iFunSchool_v2_iOS`, `iFunSchool_v2_macOS`, `iFunSchool_v2_tvOS`, `iFunSchool v2UITests`, and the macOS/tvOS UI test targets). By contrast, `Imagea/` **is** a `PBXFileSystemSynchronizedRootGroup`, so new `.imageset` folders inside `Imagea/AssetsV2.xcassets/` are discovered automatically by all targets.

---

## Phase 1: Pure Text & Memory Games (A1, A4, A5, A6, A8, A12)

> **RTL Hebrew Safety:** Wrap formulas, binary/hex strings, equations, and unit expressions in Unicode Left-to-Right Isolates (`\u{2066}...\u{2069}`) where needed so RTL layout never reverses bit order, minus signs, or operators.

### A1. Binary & Hex Numbers (`GameType.binaryNumbers = 22`, `ProgressCategory.binaryNumbers`)
* **Icon & Color:** `cpu.fill`, `.indigo`
* **Item Keys:** `bin_<id>` (~120 trackable items across Beginner–Ultimate; procedural on Godlike)
* **Difficulty Progression:**
  * **Beginner:** 4-bit binary → decimal (`0101₂ = ?`, values `0–15`).
  * **Easy:** Decimal → 4–5 bit binary (`13 = ?₂`) and 5-bit binary → decimal (`0–31`).
  * **Medium:** 6–8 bit binary ↔ decimal (`101101₂`, `11001000₂`).
  * **Hard:** Hexadecimal ↔ decimal (`0x2A = ?`, `255 = 0x?`).
  * **Ultimate:** Direct Binary ↔ Hexadecimal & Octal (`1111 0101₂ = 0x?`).
  * **Godlike:** Procedural bitwise / binary & hex arithmetic (`1011₂ + 0110₂`, `1101₂ XOR 0111₂`, `0x1F + 0x14`).
* **Anti-Meta-Gaming Distractors:** Single-bit flips, reversed bit strings, off-by-1 errors, power-of-2 shift errors (`×2`/`÷2`), and base-10/base-16 confusion traps (e.g., `0x10` vs `10`).

### A4. World Currencies (`GameType.worldCurrencies = 23`, `ProgressCategory.worldCurrencies`)
* **Icon & Color:** `banknote.fill`, `.orange`
* **Item Keys:** `curr_<ISO>` (~100 trackable currencies, mixing Country → Currency and Currency/ISO/Symbol → Country)
* **Difficulty Progression:**
  * **Beginner:** 20 major global currencies (`USD`, `EUR`, `GBP`, `JPY`, `PLN`, `CHF`, `CNY`, `CAD`, `AUD`, `SEK`, `NOK`, `CZK`, etc.).
  * **Easy:** 30 European & popular travel destinations (`HUF`, `TRY`, `EGP`, `THB`, `MXN`, `BRL`, `RON`, `ISK`, `ILS`, etc.).
  * **Medium:** Americas & Asia currencies (`KRW`, `INR`, `SGD`, `IDR`, `ARS`, `CLP`, `COP`, `VND`, `PHP`, `MYR`, etc.).
  * **Hard:** Middle East & Africa currencies (`SAR`, `AED`, `QAR`, `ZAR`, `NGN`, `KES`, `MAD`, `TND`, `ETB`, etc.).
  * **Ultimate:** Tricky/less-common currencies (`KZT`, `UAH`, `GEL`, `AMD`, `PEN`, `UYU`, `TWD`, `LKR`, `BDT`, etc.).
  * **Godlike:** Rare currencies + standalone symbol recognition (`₩`, `฿`, `₺`, `₴`, `₦`, `₪`, `₫`, `₱`, `₸`).
* **Anti-Meta-Gaming Distractors:** Same-name & regional clusters (Dollar variants, Peso variants, Rupee/Rupiah, Dinar/Dirham, Krone/Krona/Koruna, Franc variants).

### A5. Greek Alphabet & Science Symbols (`GameType.greekAlphabet = 24`, `ProgressCategory.greekAlphabet`)
* **Icon & Color:** `sum`, `.indigo`
* **Item Keys:** `greek_<id>` (~72 trackable items)
* **Difficulty Progression:**
  * **Beginner:** Most famous symbols (`α`, `β`, `γ`, `Δ`, `π`, `Ω`, `Σ`, `μ`).
  * **Easy:** All 24 lowercase Greek letters (`α–ω` → name).
  * **Medium:** All 24 uppercase Greek letters (`Α–Ω` → name).
  * **Hard:** Reverse mode: Name → Symbol (with visual traps like `ν`/`υ`, `ξ`/`ζ`, `η`/`ν`, `Π`/`Γ`).
  * **Ultimate:** Math & logic symbols (`∞`, `≈`, `≠`, `≤`, `∑`, `∫`, `∂`, `∇`, `∀`, `∃`, `∈`, `∪`, `∩`, `⊥`, `∥`).
  * **Godlike:** Standard science/physics meaning (`λ` → Wavelength, `ρ` → Density, `Ω` → Resistance, `η` → Efficiency, `ω` → Angular velocity).
* **Anti-Meta-Gaming Distractors:** Visual-lookalike Greek/Latin traps and adjacent alphabet/operator pairs.

### A6. Physics Units & Formulas (`GameType.physicsFormulas = 25`, `ProgressCategory.physicsFormulas`)
* **Icon & Color:** `bolt.fill`, `.teal`
* **Item Keys:** `phys_<id>` (~90 trackable items; complements `unitConversions` by testing quantities, derived SI units, formulas, and constants)
* **Difficulty Progression:**
  * **Beginner:** SI base units (`m`, `kg`, `s`, `K`, `A`, `mol`, `cd`) + everyday units (`N`, `°C`, `km/h`).
  * **Easy:** Derived SI units (`J` → Energy, `W` → Power, `Pa` → Pressure, `Hz` → Frequency, `V`, `Ω`, `C`).
  * **Medium:** Core mechanics formulas (`v = s / t`, `F = m · a`, `ρ = m / V`, `p = F / A`, `W = F · s`).
  * **Hard:** Electricity, optics & waves (`U = I · R`, `P = U · I`, `v = λ · f`, `E_k = ½mv²`, `E_p = mgh`, `Q = mcΔT`).
  * **Ultimate:** SI base unit equivalence (`1 N = kg·m/s²`, `1 J = N·m`, `1 W = J/s`, `1 Pa = N/m²`, `1 V = J/C`).
  * **Godlike:** Physical constants & mental physics calculations (`g ≈ 9.81 m/s²`, `c ≈ 3×10⁸ m/s`, `F = 6 kg × 3 m/s² = ?`).
* **Anti-Meta-Gaming Distractors:** Inverted ratios (`s · t` vs `s / t`), missing exponents (`mv` vs `½mv²`), and related-quantity unit swaps (`W` vs `J`, `V` vs `A`).

### A8. Primes, Divisibility & GCD/LCM (`GameType.primesDivisibility = 26`, `ProgressCategory.primesDivisibility`)
* **Icon & Color:** `number.square.fill`, `.blue`
* **Item Keys:** `prime_<id>` (~90 trackable prime/divisibility items for `ProgressGridView` + procedural GCD/LCM/modular variants)
* **Difficulty Progression:**
  * **Beginner:** Divisibility rules (2, 3, 5, 10) — "Which number is divisible by 3?"
  * **Easy:** Identify the prime number up to 50.
  * **Medium:** Prime factorization (`36 = ?` → `2² × 3²`).
  * **Hard:** `GCD(a, b)` & `LCM(a, b)` of two numbers.
  * **Ultimate:** Larger primes up to 200 with classic semi-prime distractors (`91 = 7×13`, `119 = 7×17`, `143 = 11×13`, `161 = 7×23`).
  * **Godlike:** Modular arithmetic (`47 mod 6 = ?`) & `GCD`/`LCM` of 3 numbers.
* **Anti-Meta-Gaming Distractors:** Odd composites ending in `1, 3, 7, 9`, swapped GCD/LCM values, and off-by-1 prime exponent mistakes.

### A12. Memory: Sequence & Reverse (`GameType.memorySequence = 27`, `progressCategory = nil`)
* **Icon & Color:** `arrow.uturn.backward.circle.fill`, `.purple`
* **Engine Reuse:** Uses `Question.memorySteps` and existing sequential flashing phase in `GameViewModel` & `GameView` (zero new assets).
* **Difficulty Progression:**
  * **Beginner:** 3 items (digits/letters) — "What was #2?" / "First" / "Last".
  * **Easy:** 4 items — position recall (`#1–#4`).
  * **Medium:** 5 items — "What came right after `M`?"
  * **Hard:** 5 items — "What is the sequence in **reverse**?" (4 sequence strings as options).
  * **Ultimate:** 7 items — mixed position / reverse / "Which item was **NOT** shown?"
  * **Godlike:** 8–10 items (scaling with `questionIndex`, matching `memoryAdd` pattern) — reverse order or missing-item recall.
* **Anti-Meta-Gaming Distractors:** Adjacent-item swaps, single-element substitutions, and partial-prefix matches so players cannot deduce the answer from first/last characters alone.

---

## Phase 2: SF Symbol Visual Games (A7 Geometry, A10 Solar System & Astronomy)

Both games use `promptSymbolName` + `promptSymbolColorName` so crisp vector graphics render natively across iOS, macOS, and tvOS in both Light and Dark Mode with zero extra image weight.

### A7. Geometry: Angles, Shapes & Trig (`GameType.geometry = 28`, `ProgressCategory.geometry`)
* **Icon & Color:** `triangle.fill`, `.blue`
* **Item Keys:** `geo_<id>` (~100 trackable items + procedural angle/area/Pythagorean questions)
* **Verified SF Symbols (iOS 16+ / macOS 13+ / tvOS 16+):**
  `triangle.fill`, `square.fill`, `rectangle.fill`, `pentagon.fill`, `hexagon.fill`, `octagon.fill`, `diamond.fill`, `circle.fill`, `capsule.fill`, `cube.fill`, `cylinder.fill`, `cone.fill`, `angle`
* **Difficulty Progression:**
  * **Beginner:** Polygon identification from SF Symbol + side counts + angle types (acute, right, obtuse, straight, full).
  * **Easy:** Missing angle in a triangle / straight line (`180° - 65° - 45° = ?`), complementary/supplementary angles.
  * **Medium:** Perimeter & area of rectangles, triangles, parallelograms, trapezoids.
  * **Hard:** Circle formulas (`C = 2πr`, `A = πr²`) & Pythagorean triples (`3, 4 → ?`, `5, 12 → ?`, `8, 15 → ?`).
  * **Ultimate:** 3D solid identification (`cube.fill`, `cylinder.fill`, `cone.fill`) + volume/surface formulas & Euler's characteristic.
  * **Godlike:** Exact trigonometry values (`sin 30°`, `cos 60°`, `tan 45°`, `sin 60°`) & degrees ↔ radians (`π/3 = 60°`).

### A10. Solar System & Astronomy (`GameType.astronomy = 29`, `ProgressCategory.astronomy`)
* **Icon & Color:** `moon.stars.fill`, `.indigo`
* **Item Keys:** `astro_<id>` (~85 trackable items)
* **Verified SF Symbols (iOS 16+ / macOS 13+ / tvOS 16+):**
  `moonphase.new.moon`, `moonphase.waxing.crescent`, `moonphase.first.quarter`, `moonphase.waxing.gibbous`, `moonphase.full.moon`, `moonphase.waning.gibbous`, `moonphase.last.quarter`, `moonphase.waning.crescent`, `sun.max.fill`, `globe.americas.fill`, `sparkles`, `star.fill`
* **Difficulty Progression:**
  * **Beginner:** 8 planets order & visual Moon phases using `moonphase.*` SF Symbols.
  * **Easy:** Planet traits (largest, hottest, rings, Red Planet, closest to Sun, tilts on its side).
  * **Medium:** Major moons & dwarf planets (Titan, Europa, Io, Ganymede, Phobos, Pluto, Ceres, Eris).
  * **Hard:** Famous constellations, brightest stars (Sirius, Polaris, Betelgeuse, Vega, Rigel), solar/lunar eclipses.
  * **Ultimate:** Astronomical units (AU, light-year, parsec), landmark space missions (Apollo 11, Voyager, Hubble, Webb).
  * **Godlike:** Spectral classes (`O B A F G K M`), Messier/deep-sky facts, surface gravity & orbital period comparisons.

---

## Phase 3: Generated Graphics Games (A2, A9, A11, A3)

All four games use **Swift `CoreGraphics` / `AppKit` build-time generator scripts** stored under `scripts/` (runnable directly via `swift scripts/<name>.swift` on macOS with zero third-party dependencies). Scripts generate `@2x` and `@3x` PNGs + `Contents.json` directly into `Imagea/AssetsV2.xcassets/`.

### Asset Generator Scripts (`scripts/`)

1. **`scripts/generate_clocks.swift` → `Imagea/AssetsV2.xcassets/Clocks/clock_<id>.imageset`**
   * Emits crisp `@2x` (440×440) and `@3x` (660×660) circular dials with a clean high-contrast light face (consistent across Light/Dark Mode), distinct hour/minute hands, and three face styles: numbered (`1–12`), minimalist (ticks only), and Roman (`I–XII`).
2. **`scripts/generate_music.swift` → `Imagea/AssetsV2.xcassets/Music/music_<id>.imageset`**
   * Emits clean high-contrast 5-line staves on a crisp card background with treble/bass clefs, noteheads, stems, beams, rests, accidentals (`♯`, `♭`, `♮`), key signatures, intervals, and triads.
3. **`scripts/generate_traffic_signs.swift` → `Imagea/AssetsV2.xcassets/TrafficSigns/sign_<id>.imageset`**
   * Emits Vienna Convention frames (red warning triangles, red prohibition rings, blue mandatory circles, yellow priority diamonds, red STOP octagon, blue rectangular info signs), compositing native `NSImage(systemSymbolName:)` glyphs inside the signs for crisp vector quality.
4. **`scripts/generate_silhouettes.swift` → `Imagea/AssetsV2.xcassets/Silhouettes/silhouette_<Country_Name>.imageset`**
   * Emits `"template-rendering-intent": "template"` PNGs (`Contents.json` with `template` intent) so `GameView` renders silhouettes tinted with `.foregroundColor(.primary)` in both Light and Dark Mode.
   * **Input Data Requirement:** Requires public-domain (CC0) Natural Earth 50m/110m country polygons (GeoJSON) as build-time input, plus an explicit name-mapping & fallback table covering all **203 entries** in `QuestionGenerator.allCountries` — including microstates (`Vatican City`, `Monaco`, `San Marino`, `Singapore`, `Malta`, `Andorra`, `Liechtenstein`) and partially recognized / special territories (`Abkhazia`, `Somaliland`, `Transnistria`, `Nagorno-Karabakh`, `South Ossetia`, `Turkish Republic of Northern Cyprus`, `Western Sahara`, `Kosovo`).

### Level Details (A2, A9, A11, A3)

#### A2. Analog Clock / Telling Time (`GameType.analogClock = 30`, `ProgressCategory.analogClock`)
* **Icon & Color:** `clock.fill`, `.teal`
* **Item Keys:** `clock_<id>` (~120 clock faces)
* **Difficulty Progression:**
  * **Beginner:** Full hours & half hours (`3:00`, `7:30`) on a numbered dial.
  * **Easy:** Quarter hours (`:15`, `:45`) + 10-minute marks.
  * **Medium:** Any 5-minute interval (`4:25`, `11:55`).
  * **Hard:** Exact 1-minute precision (`6:37`, `10:08`).
  * **Ultimate:** Minimalist dial (tick marks only, no digits) or Roman-numeral dial.
  * **Godlike:** Time offset on a minimalist dial using `promptImageCaption` (e.g., `"+35 min"` or `"-20 min"` from the shown clock).
* **Anti-Meta-Gaming Distractors:** Swapped hour/minute hands, off by ±5 min / ±1 min, off by ±1 hour, reading the minute hand position as an hour digit.

#### A9. Music Notation — Visual (`GameType.musicNotation = 31`, `ProgressCategory.musicNotation`)
* **Icon & Color:** `music.note`, `.pink`
* **Item Keys:** `music_<id>` (~90 items)
* **Difficulty Progression:**
  * **Beginner:** Basic musical symbols (treble/bass clef, sharp, flat, natural, whole/half/quarter/eighth notes & rests).
  * **Easy:** Treble clef notes (`C4–G5`), with localized note naming (`B` vs. `H` in `pl`/`de`).
  * **Medium:** Bass clef notes + time signatures (`3/4`, `4/4`, `6/8`) + dynamics (`pp`, `mf`, `ff`).
  * **Hard:** Key signatures (number of `♯`/`♭` → Major key) + ledger-line notes.
  * **Ultimate:** Visual intervals on a staff + Italian tempo terms (`Largo`, `Andante`, `Allegro`, `Presto`).
  * **Godlike:** Triads & 7th chords shown on a staff (Major, Minor, Diminished, Augmented).

#### A11. Road & Traffic Signs (`GameType.trafficSigns = 32`, `ProgressCategory.trafficSigns`)
* **Icon & Color:** `signpost.right.fill`, `.red`
* **Item Keys:** `sign_<id>` (~80 Vienna Convention signs)
* **Difficulty Progression:**
  * **Beginner:** Stop, Yield, No Entry, Pedestrian Crossing, Speed Limit, Parking.
  * **Easy:** Warning triangles (slippery road, sharp curve, children, roadworks, wildlife, traffic signals).
  * **Medium:** Prohibitory & mandatory signs (no overtaking, no U-turn, roundabout, cycle path, one-way).
  * **Hard:** Priority road, end of priority, highway, expressway, living street, level crossing.
  * **Ultimate:** Lookalike traps (No Parking vs. No Stopping, Priority over Oncoming vs. Give Way to Oncoming).
  * **Godlike:** Specialized restrictions (axle load, vehicle height/width, hazmat, tunnel categories).

#### A3. Country Silhouettes (`GameType.countrySilhouettes = 33`, `ProgressCategory.countrySilhouettes`)
* **Icon & Color:** `map.fill`, `.orange`
* **Item Keys:** `sil_<Country>` (all 203 countries from `QuestionGenerator.allCountries`)
* **Localization:** **Zero new translations** — reuses existing `country_*` localization keys!
* **Difficulty Progression:**
  * **Beginner:** 25 iconic shapes (Italy, Japan, Australia, USA, Brazil, UK, France, India, Chile, Poland, Greece, etc.).
  * **Easy:** 50 well-known countries.
  * **Medium:** Europe & Americas pools.
  * **Hard:** Asia & Middle East pools.
  * **Ultimate:** Africa pool.
  * **Godlike:** Island nations, microstates, and commonly confused shapes (Austria vs. Hungary, Vietnam vs. Laos, Togo vs. Benin, Colorado/Wyoming-like rectangles).
* **Distractors:** Reuses `pickCountryDistractors(...)` + silhouette shape-similarity clusters.

---

## Phase 4: Progress Grid, 6-Language Localization, Game Center & Verification

### 1. `ProgressGridView.swift` Updates
* Add all 11 new `ProgressCategory` cases (`binaryNumbers`, `worldCurrencies`, `greekAlphabet`, `physicsFormulas`, `primesDivisibility`, `geometry`, `astronomy`, `analogClock`, `musicNotation`, `trafficSigns`, `countrySilhouettes`).
* Add reusable, tvOS-focusable cell renderers (`genericSymbolCell`, `genericImageCell`, and `mathGridCell` reuse) so all 11 new categories render cleanly without code duplication.

### 2. `Localizable.xcstrings` (All 6 Languages: `en`, `pl`, `de`, `es`, `fr`, `he`)
* Add `game_*` titles for all 12 games, `progress_cat_*` titles for all 11 tracked categories, and `prompt_*` prompt strings.
* Add localized item labels for World Currencies, Greek/Science symbols, Physics quantities, Geometry shapes/terms, Astronomy objects, Music symbols/notes (respecting `B` vs `H` in `pl`/`de`), and Traffic Signs.
* **Country Silhouettes (A3)** requires **zero new country translations** (reuses existing `country_*` keys).
* Wrap formulas/symbols inside Hebrew (`he`) translations with LTR isolates where appropriate.

### 3. Game Center & Achievements Note (`AchievementService.swift`)
* `AchievementService.swift` currently evaluates Game Center achievement IDs `pl.beling.ifunschool.streak1` through `streak30`.
* With `maxStreakDays` growing from `21 → 33` in `StreakTracker` / `StreakView`, keep Game Center reporting capped at existing IDs `1...30` (unless `streak31...streak33` and new category/star milestones are later registered in `GameCenterResources.gamekit` and App Store Connect).

### 4. Automated Tests (`iFunSchool v2UITests/QuestionGeneratorTests.swift`)
* Update and expand tests to cover **all 33 games × 6 levels × `[0, 7, 14]`**:
  * Non-empty prompt (`text`, `promptSymbolName`, or `flagImageName`), 4 unique options, valid `correctIndex` (`0...3`), positive `maxTime`.
  * Full 15-question session generation (`generateGameQuestions`) for all 33 games across `Beginner`, `Hard`, and `Godlike`.
  * Dedicated tests per new game verifying item pool counts, unique `itemKey`s in sessions, distractor diversity, and generated asset existence for `analogClock`, `musicNotation`, `trafficSigns`, and all 203 `countrySilhouettes`.
  * Dynamic scaling tests verifying `StreakTracker.shared.maxStreakDays == 33`, `StoreKitService.shared.goldStarsLimit == 198`, and `GameListViewModel` / `ScoreStorage` scaling.

### 5. Verification Commands (During Implementation)
* **Unit Tests:**
  ```bash
  xcodebuild test -project iFunSchool.xcodeproj -scheme "iFunSchool v2UITests" \
    -destination 'platform=iOS Simulator,name=iPhone 17' \
    -only-testing:"iFunSchool v2UITests/QuestionGeneratorTests"
  ```
* **Multi-Platform Builds:**
  ```bash
  xcodebuild build -project iFunSchool.xcodeproj -scheme "iFunSchool_v2_iOS" -destination 'generic/platform=iOS Simulator'
  xcodebuild build -project iFunSchool.xcodeproj -scheme "iFunSchool_v2_macOS" -destination 'platform=macOS'
  xcodebuild build -project iFunSchool.xcodeproj -scheme "iFunSchool_v2_tvOS" -destination 'generic/platform=tvOS Simulator'
  ```
* **Manual Verification:** Check Grid & List home views, expanded 6-difficulty rows, `ProgressGridView` chips/cells, `StreakView` 33-day grid, Light/Dark mode rendering (especially template silhouettes), RTL Hebrew layout, and tvOS focus navigation.

---

## Appendix: Future Track B Backlog (v10.4+)

Engine extensions deferred to v10.4+ once Track A (v10.3) ships:
* **B1 — Audio Prompt Playback:** `AVAudioEngine` procedural tone/Morse synth, `AVSpeechSynthesizer` spoken mental math & language guesser, and `.m4a` clips (unlocks Ear Training, Instruments, Animal Sounds, Audio Morse, Spoken Mental Math).
* **B2 — Multi-Select (`correctIndices: Set<Int>`):** "Select all that apply" with Confirm button (unlocks Country Borders, Prime Sieve, Element Families, Equivalent Math).
* **B3 — Variable Option Counts (2, 4, 6, 8) & Visual Options:** Image/symbol/color-swatch answer tiles (unlocks Reverse Flags, True/False Speed Blitz, Visual Pattern Matrix, Hex/RGB Color Matching).
* **B4 — Tap-to-Order (4-Item Sequencing):** Numbered tap ordering compatible with tvOS D-pad (unlocks Sort Fractions, Planet Order, Historical Timelines).
