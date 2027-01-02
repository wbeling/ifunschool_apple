# Implementation Plan v10.4 — Track B (Engine Extensions & 12 New Levels: B1–B4)

## Locked Decisions (v10.4)

* **Target Branch:** `feature/v10.4` (branched from `feature/v10.3` / `e722c40`).
* **Scope:** All 4 **Track B** engine mechanics across **12 new games**, expanding `GameType` from **33 → 45** (`rawValue` `34...45`).
* **Compatibility:** 100% **iOS 15.6+**, **macOS 14+**, and **tvOS 17+** (D-pad Focus Engine friendly across every new interaction mode). Every chosen SF Symbol is verified iOS 13–15 compatible (`requiresIOS16` remains `false` for all 12 new games).
* **Audio Synthesis Policy (B1):** Pure native waveform & speech synthesis using `AVAudioEngine` (tones, intervals, chords, Morse beeps) and `AVSpeechSynthesizer` (spoken mental math across all 6 languages) — **zero external `.m4a` audio clip files**.
* **Dynamic Progression:** `GameListViewModel`, `ScoreStorage`, `StreakTracker`, `StreakView`, and `StoreKitService` scale dynamically via `GameType.availableCases.count` (`33 → 45`, max Gold Stars `45 × 6 = 270`; Game Center streak reporting remains capped at existing `streak1...streak30`).
* **Localization:** Full 6-language support (`en`, `pl`, `de`, `es`, `fr`, `he` with LTR `\u{2066}...\u{2069}` formula isolation).

---

## Complete Registry of All 12 Track B Games (`GameType` 34–45)

| Phase | Raw ID | `GameType` Case | Mechanics | Icon & Color | Progress Category |
| :---: | :---: | :--- | :--- | :--- | :--- |
| **1 (B2)** | `34` | `.countryBorders` | Multi-Select (`1–3` of 4 + Confirm) | `globe`, `.orange` | `.countryBorders` |
| **1 (B2)** | `35` | `.primeSieve` | Multi-Select (`1–3` of 4 + Confirm) | `circle.grid.3x3.fill`, `.blue` | `.primeSieve` |
| **1 (B2)** | `36` | `.elementFamilies` | Multi-Select (`1–3` of 4 + Confirm) | `circle.hexagongrid.fill`, `.green` | `.elementFamilies` |
| **2 (B3)** | `37` | `.reverseFlags` | Visual Option Tiles (`Flag`/`Symbol` answers, 4 or 6 options) | `flag.2.crossed.fill`, `.orange` | `.flags` (shared) or nil |
| **2 (B3)** | `38` | `.trueFalseBlitz` | 2-Option Rapid True/False (`maxTime * 0.45`) | `checkmark.seal.fill`, `.red` | `nil` (blitz) |
| **2 (B3)** | `39` | `.colorMatching` | Visual Color Swatch Tiles + Variable Counts (`4, 6`) | `eyedropper.halffull`, `.pink` | `.colorMatching` |
| **3 (B4)** | `40` | `.sortNumbers` | Tap-to-Order (`1→4` fractions, roots, mixed values) | `arrow.up.arrow.down.circle.fill`, `.blue` | `nil` (procedural) |
| **3 (B4)** | `41` | `.orderScience` | Tap-to-Order (`1→4` planets, atomic numbers, units, EM waves) | `list.bullet.rectangle.fill`, `.teal` | `.orderScience` |
| **3 (B4)** | `42` | `.historicalTimelines` | Tap-to-Order (`1→4` landmark events & inventions) | `hourglass`, `.indigo` | `.historicalTimelines` |
| **4 (B1)** | `43` | `.earTraining` | `AVAudioEngine` Sine/Piano Synth + Replay button | `tuningfork`, `.pink` | `.earTraining` |
| **4 (B1)** | `44` | `.morseCode` | `AVAudioEngine` Morse Tone Patterns + Replay button | `dot.radiowaves.left.and.right`, `.indigo` | `.morseCode` |
| **4 (B1)** | `45` | `.spokenMath` | `AVSpeechSynthesizer` Multi-Language Arithmetic + Replay | `speaker.wave.2.fill`, `.purple` | `nil` (procedural) |

---

## Phased Rollout

### Phase 1: B2 — Multi-Select (`correctIndices: Set<Int>`)
* **Engine (`QuestionGenerator`, `GameViewModel`, `GameView`):** Add `QuestionInteractionMode.multiSelect(correctIndices: Set<Int>)`, `selectedMultiIndices`, toggle-on-tap + `submitMultiSelectAnswer()`, checkbox tile badges + missed-correct green/orange feedback, and tvOS-focusable Confirm button.
* **Games (`34...36`):**
  * **34. Country Borders (`.countryBorders`):** 96 countries (16/level) with verified land-border lists; select all bordering countries from 4 options (with regional non-bordering traps).
  * **35. Prime & Factor Sieve (`.primeSieve`):** 96 trackable challenges (16/level) — multiples, primes (with semi-prime traps like 91, 119, 143), exact divisors, equivalent arithmetic/fraction forms, and modular congruences.
  * **36. Element Families (`.elementFamilies`):** 96 trackable challenges (16/level) — states of matter, noble gases, alkali/halogens, metalloids, radioactive, Latin symbols, synthetic elements (`Z > 92`), and symbol-only family identification.

### Phase 2: B3 — Variable Option Counts & Visual Option Tiles (`37...39`)
* **Engine:** `OptionVisual` / `AnswerLayout` supporting `2`, `4`, or `6` option tiles displaying PNG flag assets, SF Symbols, or RGB/Hex color swatches.
* **Games:** **37. Reverse Flags** (country name → tap matching flag from 4 or 6 flag tiles), **38. True / False Speed Blitz** (2 fast buttons for equations, geography, chemistry, primes, conversions), **39. Hex / RGB & Palette Matching** (name/hex/additive RGB → tap matching color swatch).

### Phase 3: B4 — Tap-to-Order Sequencing (`40...42`)
* **Engine:** `QuestionInteractionMode.tapToOrder(correctOrder: [Int])` where tapping options assigns/toggles order badges `① ② ③ ④` (auto-compactable + Reset/Confirm button, full D-pad support on tvOS).
* **Games:** **40. Sort Fractions, Roots & Powers**, **41. Science & Solar Sequences**, **42. Historical Timelines**.

### Phase 4: B1 — Native Audio Prompt Playback (`43+`, Saved Ideas)
* **Technical Engine Requirements:**
  1. **Zero external audio assets:** Extend `AudioService` with `AVAudioEngine` polyphonic/envelope synth (`AVAudioSourceNode` / `AVAudioPlayerNode`) for pure tones, harmonic ADSR envelopes, chords, click percussions, and Morse oscillations, plus `AVSpeechSynthesizer` for multilingual speech synthesis.
  2. **Respect sound & audio session settings:** Honor `isSoundEnabled` (show a clear visual mute prompt or fallback badge when muted rather than failing silently), configure `AVAudioSession` cleanly (`ambient`/`playback` as appropriate), and cancel all active synths/utterances immediately on answer, skip, pause, or quit.
  3. **UI & Replay Controls:** Add a dedicated Play/Replay Audio button with animated waveform/pulse visualizer in `GameView`, full keyboard/tvOS Focus support, and bounded replay count if desired by difficulty.
  4. **Timer Coordination:** Hold or synchronize the question countdown until the initial audio prompt finishes (or cap initial playback delay) so players aren't penalized while listening on `Ultimate`/`Godlike` speeds.
* **`AVAudioEngine` Procedural Synth Games (5 ideas):**
  1. **Musical Ear Training:** Hear single pitches, melodic/harmonic intervals (2 notes), or triads/chords (3–4 notes: Major, Minor, Diminished, Augmented, 7th) synthesized in real time and identify the note, interval, or chord quality.
  2. **Audio Morse Code:** Listen to authentic dit/dah 600–800 Hz sine-wave transmissions (scaling WPM/Farnsworth spacing by difficulty) and decode single letters, digits, or short common SOS/prosign words.
  3. **Rhythm & Meter:** Hear synthesized woodblock/metronome click patterns with accented downbeats and identify the time signature (`2/4`, `3/4`, `4/4`, `6/8`), tempo BPM range, or syncopation/subdivision pattern.
  4. **Sound & Acoustics:** Listen to generated acoustic phenomena — sine/square/sawtooth/triangle waveforms, pure Hz frequency comparisons (e.g., 440 Hz vs 880 Hz), octaves/beating detune, or amplitude/pitch sweeps — and match the wave shape, higher/lower pitch, or acoustic term.
  5. **Audio Melody Memory:** Listen to an expanding synthesized melody (Simon-says style; 3 notes at Beginner up to 7+ notes at Godlike) and pick or replay the matching solfege/note sequence or spot which note changed on the second pass.
* **`AVSpeechSynthesizer` Multilingual Speech Games (4 ideas):**
  6. **Spoken Mental Math:** Hear arithmetic expressions spoken aloud (`"Seventeen times four minus nine"`) in the user's selected locale without displaying the digits on screen, training auditory working memory.
  7. **Guess the Spoken Language:** Hear a short neutral greeting or proverb spoken via native `AVSpeechSynthesisVoice` across supported languages (`en`, `pl`, `de`, `es`, `fr`, `it`, `ja`, `pt`, etc.) and identify the language.
  8. **Foreign Numbers Listening:** Hear a number (`0`–`9999`) spoken in a target foreign language (`es`, `fr`, `de`, `pl`, `en`) and pick the matching numeral tile.
  9. **English / Polish Spelling Dictation:** Hear tricky homophones or commonly misspelled words spoken aloud (with optional spoken example sentence) and select the correctly spelled word from plausible phonetic distractors.
