# shabda — Roadmap

> What is still to do, in order. State lives in [`state.md`](state.md), shipped work in
> [`CHANGELOG.md`](../../CHANGELOG.md), and the reasons in [`docs/adr/`](../adr/).

**Build and test:** `cyrius deps`, `cyrius build src/main.cyr build/shabda`, `cyrius test tests`,
`cyrius fuzz`, `cyrius bench tests/shabda.bcyr`, `cyrius distlib`.

**Rules a change must meet.** `CLAUDE.md` has them. Two shape this list: a result is judged by
accuracy, not by what the Rust original did ([ADR-0002](../adr/0002-accuracy-over-rust-parity.md)),
and a conversion allocates only through the Allocator it is given (`tests/allocator.tcyr`). Agents
judge speech by numbers and write WAV files; listening is the maintainer's.

Numbers marked 2026-12-22 come from scratch programs on a busy machine. They are counts and lengths,
which a busy machine does not change. The running text was 15 public-domain books, mostly older
novels, 1.93 million words, so modern and technical text will differ.

## Start here

### 1. Keep the pronunciation measurement in the repository

**Wrong today.** The CHANGELOG says the English rules get 46.4 % of unseen words right, with 13.9 %
of phonemes wrong. The program behind it is not in the repository, so nobody can repeat it or see
whether a change helps. And nothing measures running text, which is what a listener hears.

**Approach.** One development program that reads a dictionary in CMUdict's format and a file of word
counts, and prints four numbers: words exactly right; words right without stress; the phoneme error
rate (edit distance to the nearest listed pronunciation); and the share of running words said wrong.
These are [the usual definitions](https://arxiv.org/abs/2004.06338), so the result can be set beside
published ones. Neither file is shipped. The counts can be made from public-domain texts.

**First step.** Write `programs/pronounce.cyr` (the folder is new) around `shabda_convert_with` and
shabdakosh's `shbdk_phoneme_to_arpabet`. Run it on the words at odd positions in shabdakosh's list,
with the dictionary switched off. There is no call for that: `shabda_g2p_new` puts the English
dictionary in the engine, so store an empty one (`shbdk_dict_new()`) at `SHABDA_ENGINE_DICT`.

**Done when** it gives 46.4 % and 13.9 % there, and `docs/` records the split, the scoring rule and
today's baseline (2026-12-22): of 12,000 words missing from the dictionary, 47.3 % exactly right and
53.2 % without stress; about 6.6 % of running words with a wrong sound. That last figure counts "mr"
and "mrs" without their full stop, about 0.3 points.

### 2. Say regular inflections from the dictionary's own words

**Wrong today.** Many missing words are plain inflections of words that are there. The rules guess
them from their spelling and say "eyes" as `IY S`, "days" as `D EY S` and "opened" as `OW P IY N D`.
Of the running words, 17.6 % are missing here but present in the full CMU dictionary. Taking off -s,
-'s, -ed, -ing or -ly reaches a word we have in 8.4 % of all running words, and a first version said
7.4 % exactly right (2026-12-22). This stays useful when shabdakosh's list grows, because no list
has every form.

**Approach.** Before the spelling rules, look the stem up. Put back a dropped e, undouble a
consonant, turn i back into y. Then add the ending by its sound: -s is S after a voiceless sound, Z
after a voiced one, `AH0 Z` after a hissing one; -ed is T, D, or a vowel and D. Some words need an
exception list: "says" is the second most frequent miss, and "including", "using", "falling",
"staring", "spirits", "wishes" and "ones" also came out wrong.

**First step.** In `_shabda_engine_lookup_a` (`src/engine.cyr`), where `shbdk_dict_lookup_entry` finds
nothing for an English word, call a new function in `src/rules.cyr` that tries the endings in a
fixed order. It takes the Allocator like the rest.

**Done when**, with the full CMU list as a development file and `IH0` and `AH0` counted as equal in
the endings, at least 84 % of the forms it reaches are right (the scratch rules got 11,396 of
13,455, or 84.7 %) and at least 93 % of running words that it reaches (93.4 %); and no word that is
in the dictionary changes.

**Tried.** 3.1.3 fixed the voicing of -ed after a silent e, inside the spelling rules only.
**Source:** [the full
dictionary](https://raw.githubusercontent.com/cmusphinx/cmudict/master/cmudict.dict), 126,052
different words.

## Waiting

### Questions, statements and phrase ends

Waits for svara to take a pitch line for the whole sentence (svara's roadmap, "Finish the planned
renderer"). shabda asks for it.

**Wrong today.** A conversion never asks `shabda_detect_intonation` what kind of sentence it has.
"You are going home on Monday morning." and the same words with a question mark give the
same 67,830 samples.

**Approach.** Keep the sentence type with the events, and mark which syllables carry word stress and
which one is the last stressed content word of its phrase. [Pierrehumbert's
rules](https://www.phon.ox.ac.uk/jpierrehumbert/publications/synthesizing_intonation.pdf) need no
more for a neutral statement. A question mark alone is not enough: a question that begins with who,
what, where, when, why or how normally falls. Its first word can decide that.

**First step, which does not wait.** A failing test in `tests/engine.tcyr`: the same words with "."
and "?" must not give equal samples. Then a form of `shabda_convert_with` with one more
out-parameter, for the intonation and the phrase boundaries. The present one stays as it is.

**Done when** the pitch on the last vowel is above the sentence's start for a yes/no question, and
below it for a statement and for a "where" question. hoosh hears no difference until it asks for the
new information too: it calls `shabda_convert` and renders the events itself.

### A speaking rate that means what it says

Waits for svara's timing fix (svara's roadmap, "Keep the time that crossfades take away").

**Wrong today.** `shabda_apply_rate` scales durations by 150 / the rate asked for, and the guide
says the default is 150 words a minute. Speech really comes out at about 376 (2026-12-22, svara
3.14.0), because svara's crossfades take time out of it. So asking for 150 changes nothing.

**Approach.** Do not tune the number to hide the loss. When svara keeps its durations, render ten
sentences, compute words a minute, and set `SHABDA_PROSODY_DEFAULT_WPM` (`src/prosody.cyr`) to what
comes out: about 175 by the planned lengths. **Done when** asking for 100, 150 and 200 gives each
within 10 % on those sentences. Watch the lowest lengths, 30 ms for a consonant and 50 ms for a
vowel. hoosh scales its own `speed` and needs the same check.

### Accuracy sweep: what 3.1.3 left open

3.1.3 went over all nine modules with `rust-old/` as the list of capabilities and accuracy as the
test ([ADR-0002](../adr/0002-accuracy-over-rust-parity.md)); its CHANGELOG entry has each change and
its measurement. Still open, each with what it waits for:

- **For another library:**
  - **shabdakosh: stress in a dictionary loaded from IPA, PLS or a varna lexicon.** It reads none
    from the IPA marks (ˈ ˌ), so those words take the stress rules.
  - **varna: inventory gaps** (2.7.0 closed English's). Validation reports Hindi /aː ɽ z q x ɣ/ and
    Sanskrit h, and passes over the German diphthongs /aɪ aʊ ɔɪ/, which have no symbol here until
    varna's German has them.
  - **varna: tables on the caller's heap.** varna builds each table at first use and keeps it, on
    whatever heap `alloc` serves at that moment, and stores the pointer with a plain store. shabda
    builds the ones it asks for on the freelist heap (`_shabda_kept0` in `src/error.cyr`). That does
    not help when other code had varna build a table inside an allocation scope, or when the first
    use comes after a thread has started and `alloc_reset()` follows: the validators and
    `shabda_detect_language` then read freed memory. No conversion does (the
    [audit](../audit/2026-12-25-audit.md), finding 9). When varna keeps its own tables safe, its
    functions need no wrapping.
  - **svara: no limit before rendering.** `svara_sequence_render` renders every phoneme and keeps
    the samples before it adds up whether the result fits. `shabda_speak_with` counts first (finding
    11). When svara does, that count can go.
- **For a program that speaks the language through shabda.** None does yet:
  - **Stress outside English:** Spanish's orthographic rule (an accent wins; else a word ending in a
    vowel, n or s stresses the penult, others the last), German stem stress with unstressed
    prefixes.
  - **Number and abbreviation reading in the other languages.** It is English everywhere.
  - **Unvocalized Arabic** (short vowels, shadda, diphthongs in monosyllables such as بيت).
  - **German lexical exceptions** (Mond, vielleicht, final-stress loans, compounds), Spanish x as
    the jota (México).
- **For a program that uses the markup:** SSML `<phoneme>`, `<sub>`, `<say-as>`, and breaks for
  `<p>` / `<s>`.
- **For the measurement above to show that they matter:** English 2-letter acronyms and AT&T. And
  the pause lengths (0.15 / 0.30 / 0.04 s), which have no source: settle them with the listening run
  on svara's roadmap.

### A trained letter-to-sound model for English

Waits for the measurement to show more than 2 % of running words still wrong after shabdakosh's list
has grown and the inflections are in. Those two fix most wrong words exactly and cost less.

The rules get 46.4 % of unseen words, and a word costs 17 to 22 µs; most errors left are stress
guesses. Decision trees trained in a scratch program on the same split (2026-12-22) reached 52.6 %
exact and 10.9 % phoneme error with all other CMU words, but needed 81,190 nodes; with 30,000 words
they reached 42.5 %, below the rules. If it is ever wanted, start with a joint letter-and-sound
n-gram: 24.5 % of words wrong on CMUdict, against 42.2 % for
[trees](https://www.cstr.ed.ac.uk/downloads/publications/1998/Black_1998_a.pdf), though several of
these papers leave stress out.

## Looked at and not worth it

- **A neural pronunciation model:** [2.4 million weights](https://arxiv.org/pdf/2004.06338) for 2.4
  points over the n-gram (22.1 against 24.5 % wrong), when a longer word list fixes the common words
  exactly.
- **More hand rules for English:** each now moves tenths of a percent, and the common wrong words
  are exceptions, not rules.

## Out of scope

- **Feature flags** (`std` / `varna` / `json` / `logging` / `full`) — CYRIUS has no feature flags,
  so the gates collapse: varna phoneme-inventory validation, language detection, and every other
  capability are always compiled into the one bundle.
- **`no_std` / serde plumbing** — dropped with the Rust crate machinery; serialization is
  hand-written where needed.
- **The Rust `cli` / examples binaries and criterion harness** — replaced by `.tcyr` test suites and
  `tests/shabda.bcyr` benchmarks.

## Small corrections to make

- `docs/guides/error-handling.md`, `logging.md` and `multi-language.md` still show the Rust crate.
  `logging.md` describes trace output that the port does not have, and `multi-language.md` leaves out
  Arabic and Sanskrit.
- `docs/guides/prosody-control.md` says "Default is 150 WPM". Correct the number after svara's timing
  fix.
