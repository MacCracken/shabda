# shabda

[![version](https://img.shields.io/badge/version-3.6.1-blue.svg)](VERSION)
[![license](https://img.shields.io/badge/license-GPL--3.0--only-green.svg)](LICENSE)
[![language](https://img.shields.io/badge/language-CYRIUS-orange.svg)](cyrius.cyml)

**shabda** (Sanskrit: *word / sound*) — the grapheme→phoneme (G2P) engine for
[AGNOS](https://github.com/MacCracken) text-to-speech. A **CYRIUS** (`.cyr`)
library: it turns text into a sequence of [svara](https://github.com/MacCracken/svara)
`SVARA_PH_*` `PhonemeEvent`s ready for synthesis, driving a
normalize → dictionary lookup ([shabdakosh](https://github.com/MacCracken/shabdakosh))
/ letter-to-sound rules fallback → syllabify → prosody pipeline, with an SSML
subset, heteronym disambiguation, and [varna](https://github.com/MacCracken/varna)
phoneme-inventory validation.

> shabda is a full-parity **CYRIUS port** of a ~5,000-line Rust library. It is no
> longer a Rust crate: the API is flat, `shabda_`-prefixed C-style functions
> (`shabda_g2p_new`, `shabda_convert`, `shabda_speak`, …) — no methods, traits,
> generics, `Cargo.toml`, or crates.io. Consumers pull `dist/shabda.cyr`. The parity is in
> capabilities: where the Rust's output was inaccurate, shabda's is accurate instead, and the
> CHANGELOG lists each difference ([ADR-0002](docs/adr/0002-accuracy-over-rust-parity.md)).

## Features

- **G2P pipeline** — normalize → dictionary lookup (shabdakosh, 22,985 words) / letter-to-sound rules fallback → syllabify (Maximal Onset Principle) → prosody → svara `PhonemeEvent`s. One call, `shabda_convert`.
- **Languages** — English (dictionary + rules) and Spanish / German / Hindi / Arabic / Sanskrit (rules; native scripts + romanized fallback). `shabda_detect_language` picks a language from script. The English letter-to-sound rules are NRL's (1976), tuned on CMUdict; every language's rules use the phonemes its phonology has (3.1.3, measured against gold data in the CHANGELOG).
- **Normalization** — abbreviation expansion (Dr.→doctor), acronym heuristic (NASA→word, FBI→spelled out), number-to-words (42→"forty two"), foreign-word diacritic detection, and emphasis markers (ALL-CAPS / `*asterisk*`).
- **Prosody & SSML** — dictionary stress (CMUdict's digits, through shabdakosh) and English / syllable-weight stress rules for other words, emphasis, speaking-rate clamp (50–300 WPM), a `TimingProfile` for independent vowel/consonant/pause scaling, intonation mapping, and an SSML subset (`<break>`, `<emphasis>`, `<prosody>`) via `shabda_convert_ssml`.
- **Heteronym disambiguation** — context triggers pick the right pronunciation for `read`, `lead`, `live`, `wind`, …
- **Validation** — varna-backed phoneme-inventory and phonotactics validation with per-language IPA mapping (always compiled — no feature gate).
- **Streaming & audio** — `shabda_convert_streaming` runs a word-by-word `fnptr` callback; `shabda_speak` renders straight to audio samples through svara in one call.
- **Server use** — `shabda_convert_a` / `shabda_convert_with_a` draw every allocation from a caller's Allocator, so an arena reset per request gets all of it back. A conversion only reads the engine, so threads can share one, each converting into its own arena. The other calls can run inside an allocation scope (`alloc_push`, cyrius 6.7.19): the tables shabda keeps between calls stay out of it. What a text from outside can cost is under [Text from outside](#text-from-outside).
- **Sakshi errors** — fallible functions return a sakshi packed-i64 code (`0 == ok`, test with `shabda_is_err`) and write their result to an out-param pointer. No text makes a call fail in any other way, and a conversion that runs out of memory returns an error too.

## Quick Start

```sh
cyrius deps                              # resolve dependencies (shabdakosh, svara, varna, stdlib)
cyrius build src/main.cyr build/shabda   # compile the smoke binary
cyrius test tests/engine.tcyr            # run one suite
cyrius test tests                        # run all .tcyr suites
cyrius fuzz                              # run the fuzz harness
cyrius bench tests/shabda.bcyr           # run benchmarks
cyrius distlib                           # regenerate dist/shabda.cyr
```

## Usage

Names are flat and `shabda_`-prefixed. Fallible functions follow the CYRIUS
out-param convention: they return a packed shabda error (`0 == ok`) and write the
result vec to a caller-provided slot. `shabda_convert` writes the events vec.

```cyrius
# Build an engine for a language. It loads nothing: a conversion looks its words up in the program.
var g = shabda_g2p_new(SHABDA_LANG_ENGLISH);

# Convert text -> vec of svara PhonemeEvents (out-param convention).
var slot = alloc(8);
var err = shabda_convert(g, "hello world", slot);
if (shabda_is_err(err) == 1) {
    println(shabda_err_name(err));
} else {
    var events = load64(slot);          # vec of svara PhonemeEvent handles
    println_int(vec_len(events));
}

# With options: emphasis + a slower rate.
var opts = shabda_convert_options_new();
opts = shabda_convert_options_with_emphasis(opts, 1);
opts = shabda_convert_options_with_speaking_rate(opts, 100.0);
shabda_convert_with(g, "HELLO world", opts, slot);

# In a server: convert into an arena and reset it per request. Nothing reaches
# the default heap, which never frees. One engine serves every thread; give
# each thread its own arena.
var arena = arena_allocator_growable(65536);
reset_via(arena);                        # at the start of each request
shabda_convert_a(arena, g, "hello world", slot);

# SSML input.
shabda_convert_ssml(g, "Hello <break time=\"300ms\"/> <emphasis level=\"strong\">world</emphasis>", slot);

# Straight to audio through svara.
var voice = svara_voice_new_male();
var samples = alloc(8);
shabda_speak(g, "hello world", voice, 44100.0, samples);
```

## Text from outside

A text can hold any bytes. No text is known to make shabda read or write outside its buffers, crash, or
hang; [the audit](docs/audit/2026-12-25-audit.md) of 3.3.0 says what was tried. Its length is the
caller's to limit, because a text costs what it asks for:

- **Time and memory grow with the length, and no faster.** The most that was found for one byte of
  text is 11.5 events and 3.2 KB of memory. English prose gives about one event and 0.2 KB.
- **A text of more than 256 MB is that error too**, whatever the Allocator: its characters go into one vec with room
  for one a byte, and a vec holds 268,435,456. So are more events than that.
- **Limit the events, or the seconds of audio, as well as the bytes.** Groups of digits are the
  densest text: 4,085 bytes of `777777777777777777 ` are 43,644 events, where prose of that length has
  about 3,700.
- **`shabda_speak` keeps its samples in memory**, and refuses speech longer than one vec of samples
  holds: 268,435,456 of them, 101 minutes at 44.1 kHz. A text just short of that takes several
  gigabytes.
- **A conversion whose memory is refused returns `shabda_err_out_of_memory()`** (3.5.0), so an arena can be the limit.
  Not covered is what svara allocates in `shabda_speak`: a refusal there gives an error code or a fault. [The guide on errors](docs/guides/error-handling.md) has the rest.
- **An SSML document sets its own pauses.** One `<break>` can ask for 49 days. `shabda_convert_ssml`
  gives the event it asks for; add up the durations before rendering a document that comes from
  outside. (`shabda_speak` takes plain text, and counts by itself.)
- **Bytes that are not UTF-8** are left out of the words around them, one bad sequence at a time.
- **An argument of 0** is an `InvalidInput` error where the function returns errors, and otherwise the
  empty text, the empty list or the default options. Only the functions that read a field of a handle
  (an engine, a timing profile, a heteronym rule, a syllable or an SSML node) need a handle, and
  `shabda_ws_len_at` and `shabda_ws_len_before` the buffer whose bounds they are given.

## Architecture

The pipeline (`src/engine.cyr`) ties the modules together:

```text
Input text
    |
    v
Normalize (src/normalize.cyr)
    |-- abbreviation expansion (Dr. -> doctor)
    |-- acronym handling (FBI -> f b i, NASA -> nasa)
    |-- number expansion (42 -> "forty two")
    |-- lowercase, punctuation -> phrase markers, emphasis markers
    v
G2P core (src/engine.cyr)
    |-- heteronym check          (src/heteronym.cyr — context-based)
    |-- dictionary lookup        (shabdakosh, 22,985 words)
    |-- foreign-word detection   (strip diacritics, retry)
    |-- letter-to-sound rules    (src/rules.cyr — per-language fallback)
    v
Syllabify (src/syllable.cyr — Maximal Onset Principle)
    |
    v
Prosody (src/prosody.cyr — stress, emphasis, rate, timing, intonation)
    |
    v
vec of svara PhonemeEvents  ->  shabda_speak renders audio via svara
```

`src/ssml.cyr` (the SSML subset parser) feeds the pipeline, `src/validate.cyr`
(varna inventory + phonotactics) checks phonemes for a caller that asks, and
`src/error.cyr` carries the sakshi-backed error surface, the UTF-8 decoder and the
allocation helpers.

## Module Overview

Include order from `src/main.cyr` (modules never include each other — the entry
orders them; stdlib + shabdakosh/svara/varna auto-resolve from `cyrius.cyml`):

```text
src/
├── error.cyr        sakshi-backed error surface (shabda_err_*, shabda_is_err); From<ShabdakoshError> map
├── normalize.cyr    text normalization, abbreviation/acronym/number expansion, foreign-word + emphasis markers
├── syllable.cyr     syllabify() via Maximal Onset Principle with sonority constraints
├── heteronym.cyr    heteronym disambiguation with context triggers
├── ssml.cyr         SSML subset parser (break / emphasis / prosody)
├── rules.cyr        letter-to-sound rules — English, Spanish, German, Hindi, Arabic, Sanskrit
├── prosody.cyr      stress assignment, emphasis, speaking rate, timing profiles, intonation mapping
├── validate.cyr     phoneme -> IPA mapping (per-language), varna inventory + phonotactic validation
└── engine.cyr       G2PEngine, Language, ConvertOptions, TimingProfile; convert*/speak*; detect_language, phoneme_inventory
```

## Consuming the distlib

Downstream AGNOS components (dhvani, vansh, and any TTS consumer) pull the
concatenated bundle `dist/shabda.cyr` rather than rebuilding from `src/`. Point
`cyrius deps` at it as a git+tag dependency. There is no `dist/shabda.deps`
sidecar: the stdlib leaves the bundle uses arrive with the sidecars of its
dependencies (`unicode` with shabdakosh's, `freelist` with svara's). The bundle's
module order is the `[lib].modules` list in [`cyrius.cyml`](cyrius.cyml).
Regenerate it with `cyrius distlib`.

> **Consumers**: shabda resolves as a plain `[deps]` entry, and since 3.3.0 it
> brings the whole chain. Include the bundles in dependency order: hisab, goonj,
> naad, svara, varna, **shabdakosh**, then shabda. If your manifest names svara,
> varna or shabdakosh itself, give them the tags below: the four move together.
> Since 3.3.0 the chain needs cyrius 6.7.23 or later (hisab's floor; it was 6.7.2).
> shabda itself pins 6.7.24.

Direct dependencies (git+tag):

- **shabdakosh** 3.5.0 — pronunciation dictionary (`shbdk_*`; dict lookup, ARPABET/IPA, heteronym pronunciations, lexical stress).
- **svara** 3.15.0 — `SVARA_PH_*` phoneme identities, `PhonemeEvent`, and the sequence/voice/render surface for `speak()`. Brings hisab 3.6.0 / naad 2.3.6 / goonj 2.4.0.
- **varna** 2.7.0 — phoneme inventories, phonotactics, and script detection (self-contained on the stdlib folds).

## Tests & Benchmarks

- **1,849 assertions** across 16 `.tcyr` suites — error (25), normalize (122), syllable (96), heteronym (58), ssml (97), rules (293), prosody (91), validate (251), engine (402), crate-level shabda (37), allocator (9, including four threads converting at once), scope (18, the tables kept across a caller's allocation scopes), refused (40, every allocation of 25 texts refused in turn), dictionary (44, an engine with and without the dictionary loaded), first_use (52, the tables of the first engine refused in turn), hostile (214, the [audit](docs/audit/2026-12-25-audit.md)'s findings). All green, plus the fuzz harness (`cyrius fuzz`): every shape that produced a defect, and some 9,000 seeded cases of random bytes, markup, bad UTF-8, digit strings, nested SSML, refused allocations and speech, checking among other things that `shabda_convert_a` matches `shabda_convert`, keeps nothing on the default heap, and gives no more than 12 events for a byte.
- **Benchmarks** (`tests/shabda.bcyr`, x86_64, cyrius 6.7.24, fastest of 24 on a busy machine): `g2p_hello_world` 10.0 µs, `g2p_sentence` 48.6 µs, `g2p_sentence_arena` (through `shabda_convert_a`) 44.7 µs, `speak_hello` 3.41 ms, `speak_sentence` 10.7 ms, `dict_english_construction` 14.6 ms (no engine does it since 3.6.0), `dict_lookup_hit` 148 ns, `dict_lookup_miss` 158 ns. Figures from different sessions on this machine can differ by a factor of 2 with its load; compare builds only within one session (see `docs/development/state.md`).

## Consumers

- [dhvani](https://github.com/MacCracken/dhvani) — AGNOS audio engine (text-to-speech pipeline)
- [hoosh](https://github.com/MacCracken/hoosh) — LLM inference gateway (its speech route)
- [vansh](https://github.com/MacCracken/vansh) — voice AI shell
- Any AGNOS component needing text-to-speech with svara

## License

GPL-3.0-only

A program built with shabda holds shabdakosh's English word list, which comes from the
[CMU Pronouncing Dictionary](https://github.com/cmusphinx/cmudict), Copyright (C) 1993-2015
Carnegie Mellon University. Its licence asks a program's documentation to carry the notice: it is in
[LICENSE-CMUDICT](LICENSE-CMUDICT), and has to stay with every copy of the program.
