# Implementation Plan v10.5 — Remaining `TODO.txt` New Levels (Games 47–52)

> **Status:** Draft for Review — **Games `47–52` have NOT been implemented yet.**  
> Review the proposed mechanics, difficulty curves, SF Symbols, custom SwiftUI Canvas views, and review questions below before we start building.

---

## Locked Architecture Principles (v10.5)

* **Scope:** Expand `GameType` from **46 → 52** (`rawValue` `47...52`), implementing every remaining level listed in `TODO.txt`.
* **Compatibility:** 100% **iOS 15.6+**, **macOS 14+**, **tvOS 17+**. Every selected SF Symbol is verified in `CoreGlyphs` as iOS 13–15 compatible (`requiresIOS16 == false` for all 6 games).
* **Randomization First:** All 6 games sample or procedurally generate fresh combinations per play (`1–3` valid multi-select subsets, randomized coastal/river distractors, procedural fraction math, deterministic logic-verified scale puzzles, and multi-variant road scenes).
* **Rich Custom SwiftUI Views:** Instead of relying solely on pre-baked static PNGs, Games `50–52` add lightweight vector/Canvas components in `GameView` (`FractionVisualView`, `IntersectionTrafficView`, `BalanceScaleLogicView`), crisp in both Light Mode and Dark Mode across iPhone, iPad, Mac, and Apple TV.
* **Localization:** Full 6-language UI coverage (`de`, `en`, `es`, `fr`, `he`, `pl`), with RTL Left-to-Right isolates (`\u{2066}...\u{2069}`) around equations and ratios.

---

## Registry of Proposed Games (`47–52`)

| Raw ID | `GameType` Case | Title | Interaction Mode | SF Symbol (`iOS min`) | Color | `ProgressCategory` |
| :---: | :--- | :--- | :--- | :--- | :--- | :--- |
| `47` | `.riversCountries` | **Rivers & Countries** | Single-Choice (`Beg/Easy`) + Multi-Select (`Med–God`) | `drop.fill` (`iOS 14.0`) | `.teal` | `.riversCountries` (~60 rivers / country links) |
| `48` | `.seasCountries` | **Seas, Oceans & Coastlines** | Dynamic Multi-Select (`1–3` of `4` tiles + Confirm) | `globe.europe.africa.fill` (`iOS 15.0`) | `.blue` | `.seasCountries` (~36 seas & oceans) |
| `49` | `.englishSpelling` | **English Spelling Gaps** | Single-Choice + optional `AVSpeechSynthesizer` audio | `textformat.abc` (`iOS 13.0`) | `.purple` | `.englishSpelling` (96 words, 16/level) |
| `50` | `.fractionArithmetic` | **Visual & Math Fractions** | Custom SwiftUI `Canvas` + Procedural Random (`4` options) | `chart.pie.fill` (`iOS 13.0`) | `.blue` | `nil` (procedural random every play) |
| `51` | `.trafficPriority` | **Intersection Right-of-Way** | Custom `Canvas` Intersection + Single / `.tapToOrder` | `car.2.fill` (`iOS 14.0`) | `.red` | `.trafficPriority` (~48 verified scenarios) |
| `52` | `.weightLogic` | **Balance Scale Weights Logic** | Custom `Canvas` Tilted/Level Scales + Procedural Deduction | `scalemass.fill` (`iOS 14.0`) | `.orange` | `nil` (procedural solver every play) |

---

## Detailed Level Specifications

### 47. Geography — Rivers & Countries (`.riversCountries`)
* **Addressing `TODO.txt` rule:** Countries paired with major rivers are strictly capped at **max 3 major rivers per country** so every answer stays clear and undisputed.
* **Data Structure (`RiverChallengeItem`):**
  * Each river stores: `key` (`"river_danube"`), localized river names (`en, pl, de, es, fr, he`), ordered `countryNames` (matching existing `allCountries` localized helpers!), `regionPool`, and `level`.
  * Also reverse lookup table (`country -> [major rivers, max 3]`) for Beginner/Easy reverse questions.
* **Difficulty Progression:**
  * **Beginner / Easy (Single-Choice):** Iconic rivers & single target matching (*"Which country does the Nile flow through?"* → Egypt / Sudan; *"Which river flows through Paris?"* → Seine; *"Through Poland?"* → Vistula / Oder).
  * **Medium / Hard (Multi-Select, 1–3 of 4):** Select all countries the river flows through (e.g., *Danube*, *Rhine*, *Elbe*, *Mekong*, *Amazon*, *Zambezi*) with same-continent decoys.
  * **Ultimate / Godlike (Multi-Select, tricky transcontinental & Asian/African rivers):** *Dnieper*, *Volga*, *Tigris*, *Euphrates*, *Indus*, *Brahmaputra*, *Congo*, *Niger*, *Limpopo*, *Murray*, *Orinoco*, *Rio Grande*, *Paraná*.
* **Progress View:** Shows River Name (`Danube`) + `Country Count / Sample Countries` (`10 countries` / `Germany, Austria…`), using the new tap-to-zoom sheet for full country lists!

---

### 48. Geography — Seas, Oceans & Coastlines (`.seasCountries`)
* **Addressing `TODO.txt` rule:** Each sea/ocean holds its verified list of coastal countries, and **each round samples 1–3 valid coastal countries + 1–3 distractors** out of `4` tiles (`Multi-Select`). Players can never meta-game *"always pick 2"* because `correctIndices.count` varies `1...3` (and optionally `1...4` if desired, though `4` total tiles keeps `2×2` UI consistent!).
* **Difficulty Progression:**
  * **Beginner:** Major Oceans & iconic seas (*Atlantic Ocean*, *Pacific Ocean*, *Mediterranean Sea*, *Baltic Sea*, *Red Sea*, *Caribbean Sea*).
  * **Easy:** *North Sea*, *Black Sea*, *Adriatic Sea*, *Arabian Sea*, *Gulf of Mexico*, *Bay of Bengal*.
  * **Medium:** *Aegean Sea*, *Tyrrhenian Sea*, *Irish Sea*, *Caspian Sea*, *Sea of Japan*, *Coral Sea*.
  * **Hard:** *Bering Sea*, *Tasman Sea*, *Norwegian Sea*, *Andaman Sea*, *Yellow Sea*, *South China Sea*.
  * **Ultimate–Godlike:** Landlocked & near-miss coastal traps (*Austria*, *Hungary*, *Czechia*, *Bolivia*, *Paraguay*, *Nepal*, *Switzerland*, *Serbia*) paired against similar neighbors (*Slovenia / Croatia / Montenegro*, *Peru / Ecuador*, *Laos / Vietnam / Cambodia*) on *Sea of Azov*, *Ionian Sea*, *Barents Sea*, *Kara Sea*, *Weddell Sea*, *Java Sea*, *Sulu Sea*, *Beaufort Sea*.

---

### 49. English Words Fill-in-the-Blank (`.englishSpelling`)
* **Addressing `TODO.txt` rule:** Designed for younger learners at Beginner–Easy and scales up cleanly for all ages.
* **UI Presentation:**
  * Main card shows the word with an underscore blank (`a _ _ l e` or `a __ le`) and **4 short letter-chunk tiles** (`p`, `pp`, `b`, `bb`).
  * Subtext asks *"Choose the missing letters"*, plus an **optional Speech button (`🔊`)** using existing `AudioService.shared.playAudioPrompt(.speech(...))` if the player wants to hear `"apple"` spoken (without holding the timer unless enabled).
* **Difficulty Progression (96 curated words = 16/level):**
  * **Beginner (Double consonants & clear vowels):** `a__le` (`pp`), `ha__y` (`pp`), `su__er` (`mm`), `ki__en` (`tt`), `b_ll` (`a`), `tr_e` (`ee`), `bo_k` (`oo`), `sh_p` (`ee`/`i` unambiguous only — e.g. pick blanks with **1 uniquely valid English word**!).
  * **Easy (Digraphs & blends):** `__air` (`ch` / `sh` — guarded so distractors never form another real English word like `chair` vs `hair`!), `fi__` (`sh`), `__one` (`ph`? guarded!), `du__` (`ck`), `tra__` (`ck`/`in` avoided → `clo__` → `ck`), `br__d` (`ea`).
  * **Medium (Silent letters & `-ight/-ough`):** `_nife` (`k`), `i_land` (`s`), `cas_le` (`t`), `li__t` (`gh`), `w_ite` (`r`), `_hour`? → `_our` (`h`, vs `s` — wait: check word uniqueness!).
  * **Hard–Godlike (`ie/ei`, `-able/-ible`, double-letter stems):** `rec__ve` (`ei`), `bel__ve` (`ie`), `be__tiful` (`au`), `ac__mmodate` (`co`), `ne__ssary` (`ce`), `r_ythm` (`h`), `sep_rate` (`a`), `def_nitely` (`i`).
  * **Critical Rule:** Automated validation in `QuestionGeneratorTests` (or curated distractor arrays) ensures **none of the 3 wrong chunks accidentally forms another real English word** (e.g., never use `c` as a wrong option for `_at` if `cat/bat/hat/mat` are real words — keep per-word curated distractors like `pp / bb / dd / kk`!).

---

### 50. Visual & Arithmetic Fractions (`.fractionArithmetic`)
* **Distinction from Game 19 (`.fractions`):** Game 19 converts decimals/percents ↔ fractions (`0.25 = 1/4`); **Game 50** teaches **visual fraction literacy + procedural fraction math** via a custom SwiftUI `Canvas` graphic on lower levels and randomized arithmetic on upper levels.
* **Custom Graphic Component (`FractionVisualView`):**
  * Draws crisp **Pie Sectors** (circle divided into `N` equal wedges with `K` shaded), **Fraction Bars**, or **Comparison Pairs** side-by-side (`Canvas` vector rendering, Light/Dark adaptive).
* **Difficulty Progression (100% Procedural Random):**
  * **Beginner:** Visual pie/bar (`denom` `2...6`) → *"What fraction is shaded?"* (`3/4`, `2/5`, `5/6`), plus equal fraction recognition.
  * **Easy:** Compare shaded regions or simplify a random fraction (`6/8 → 3/4`, `10/15 → 2/3`) with optional visual strip.
  * **Medium:** Same-denominator add/subtract + visual `1/2 + 1/4` (`2/7 + 3/7`, `7/8 - 3/8`, reduced to lowest terms).
  * **Hard:** Unlike-denominator add/subtract (`1/3 + 1/4 = 7/12`, `5/6 - 1/2 = 1/3`).
  * **Ultimate:** Multiply & divide random fractions (`3/5 × 10/9 = 2/3`, `4/7 ÷ 2/7 = 2`).
  * **Godlike:** 3-term mixed fraction expressions & compound fractions (`(2/3 + 1/6) × 3/5 = 1/2`), simplified automatically via `gcd`.

---

### 51. Intersection Right-of-Way (`.trafficPriority`)
* **Addressing `TODO.txt` rule:** Custom SwiftUI `Canvas` renders a clean top-down 4-way or T-intersection showing:
  * **Vehicles (`A`, `B`, `C`, optional `D` tram)** positioned on North/East/South/West approaches with distinct colors and clear painted turn arrows (straight, left turn, right turn).
  * **Traffic Controls** matching Vienna Convention iconography: Priority Road diamond (with thick/thin turning priority sub-panel when applicable), Yield triangle (`▽`), Stop octagon, Red/Green lights, and Tram tracks.
* **Difficulty Progression (~48 rule-verified scenarios, rotated/mirrored `0°/90°/180°/270°` every round!):**
  * **Rotating/relabeling trick:** A scenario defined canonically (`North/East/South/West` + `A/B/C`) is randomly **rotated by `0°, 90°, 180°, or 270°`** and vehicle labels (`A, B, C, D` colors/letters) are shuffled on every play — turning 48 curated rule-verified situations into **~768 visual variants** with zero ambiguity!
  * **Beginner:** 2 cars, clear Priority vs Yield or unmarked right-hand rule (*"Which car goes FIRST?"* — Single-Choice `A / B` or `2–4` options).
  * **Easy:** 2–3 cars with oncoming left-turn rule & Priority vs Stop.
  * **Medium:** 3 cars combining right-hand rule + left turn → **Tap-to-Order (`A → B → C`)** or *"Who goes first?"*
  * **Hard / Ultimate:** 3–4 vehicles with bending Priority Road (`thick black elbow` sign) + Yield/Stop + Tram priority → **Tap-to-Order (`1 → 3/4`)**.
  * **Godlike (4-Way Deadlock Included!):** Mixes complex bending-priority / tram intersections with true **4-way all-equal simultaneous arrivals** where the correct answer is **"No strict priority (Mutual agreement)"** (`traffic_no_strict_priority`), fulfilling *"sometimes there is no good answer"*.

---

### 52. Balance Scale Weights Logic (`.weightLogic`)
* **Addressing `TODO.txt` line 16:** Players inspect 1–3 balance scales loaded with colored geometric shapes (`● Circle`, `▲ Triangle`, `■ Square`, `★ Star`, `◆ Diamond`, `⬣ Hexagon`) and deduce which figure is **Heaviest** (or **Lightest**).
* **Custom Vector Renderer (`BalanceScaleLogicView`):**
  * Draws 1, 2, or 3 clean stacked balance beam scales using `GeometryShapeView` / SwiftUI `Canvas`:
    * Level beam (`=`) when weights match (`● ● = ▲`),
    * Tilted beam (`↙` / `↗`) pointing lower on the heavier side (`■ ★ > ■ ●`, `▲ < ● ●`).
* **100% Procedural Constraint-Solver Generator (Zero Bad Puzzles Guaranteed!):**
  1. Assign hidden positive integer weights `w[0..<k]` to `k` distinct shapes (`3` shapes on Beginner/Easy, `4` on Medium/Hard, `4–5` on Ultimate/Godlike) — strictly ensuring a **unique maximum** (when asking *Heaviest*) or **unique minimum** (when asking *Lightest*).
  2. Sample `1–3` balanced/tilted equations matching those hidden weights.
  3. **Run an exact Brute-Force Solver** over all candidate weight assignments (`1...8`): verify that across EVERY weight assignment satisfying the displayed scale equations, the **same single shape** is always the unique heaviest (or lightest)! Only emit puzzles that pass unique-deduction verification!
* **Difficulty Progression:**
  * **Beginner:** 1–2 simple scales, `3` shapes (*direct comparison*: `▲ > ●`, `● > ■` → Heaviest/Lightest).
  * **Easy:** 2 scales, `3` shapes with simple multiples (`▲ = ● ●`, `● > ■`).
  * **Medium:** 2–3 scales, `3–4` shapes combining equality + tilt (`▲ + ■ = ● + ●`, `▲ > ●` → cancel & deduce!).
  * **Hard:** 3 scales, `4` shapes with multi-object sums (`▲ ▲ = ■ ●`, `■ > ●`, `▲ > ◆`).
  * **Ultimate / Godlike:** 3 scales, `4–5` shapes mixing *"Heaviest"* and *"Lightest"*, algebraic cancellations (`▲ + ● > ■ + ★`, `■ = ●`, `★ = ● ●`) and indirect chain deductions — freshly solved & verified every round!

---

## Suggested Rollout Phases

* **Phase A (Geography & Spelling Pack — Fast Win, Reuses Existing B2/B3 Engines):** Games **47 (Rivers)**, **48 (Seas)**, and **49 (English Spelling Gaps)**.
* **Phase B (Visual & Logic Pack — Custom `Canvas` Views & Solvers):** Games **50 (Visual & Arithmetic Fractions)**, **51 (Intersection Right-of-Way)**, and **52 (Balance Scale Weights)**.

---

## Review Questions Before Building

1. **Both Phases or One First?** Should we implement **Phase A (`47–49`)** first or all **6 games (`47–52`)** sequentially after approval?
2. **Intersection Priority Rule Standard (`51`):** Follow standard European / **Vienna Convention** right-hand priority + bending priority road + tram rules? (Matches existing Traffic Signs game!)
3. **English Spelling (`49`):** Auto-play spoken English word automatically (if sound on), or only speak when tapping an optional **🔊 Listen** button inside the card?
4. **Fractions (`50`):** Share `ProgressCategory.fractions` or keep `.fractions` as conversion mastery while Game `50` stays pure procedural blitz (`progressCategory = nil`)?
