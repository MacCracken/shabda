# shabda — Current State

> Refreshed every release. CLAUDE.md is preferences/process/procedures
> (durable); this file is **state** (volatile).

## Version

**3.6.1** (2026-12-31): `shabda_g2p_new` and `shabda_g2p_dictionary` return 0 whichever memory they are refused; the tables
of the first engine ended the process. Each table is built in one block that is there first (`_shabda_block_new`), varna's
in static storage. No event changes over 137,892 lines. `tests/first_use.tcyr` is new.

**3.6.0** (2026-12-30): an engine loads no dictionary. A conversion decodes the entry of each English word from shabdakosh
3.5.0's packed data into its own Allocator (`_shabda_engine_entry_a`). `shabda_g2p_dictionary` loads it for a program that
asks, and the engine uses it from then on. 20.0 → 5.7 MB in use, 33 → 1 ms to the first conversion, 5 % more
instructions for a conversion. No event changes over 26,108 lines. `tests/dictionary.tcyr` is new.

**3.5.0** (2026-12-30): a conversion whose memory is refused returns `shabda_err_out_of_memory()`; it ended the process
([ADR-0003](../adr/0003-a-refusal-is-noted-not-passed-on.md)). No event changes over 26,040 lines in six languages.
`tests/refused.tcyr` is new. Not covered: `shabda_g2p_new` (shabdakosh's dictionary; 189 of 198 refusals tried there were
a fault) and svara's rendering in `shabda_speak`.

**3.4.0** (2026-12-30): shabdakosh 3.4.0, with 22,985 words (10,617). 1.2 % of running words have a wrong sound, from
7.4 %. No source change in the library beyond the version. `programs/pronounce.cyr` keeps the pronunciation measurement
([docs/pronunciation.md](../pronunciation.md)). `shabda_g2p_new` takes 22 ms (8 ms), a program grows by 0.43 MB.

**3.3.0** (2026-12-26): toolchain and dependency release, with a security audit. cyrius 6.7.24,
shabdakosh 3.3.0, svara 3.15.0, varna 2.7.0, with hisab 3.6.0 / naad 2.3.6 / goonj 2.4.0 coming in
transitively. A minor because
consumers now need cyrius 6.7.23 or later (hisab's floor) and because answers change: the English IPA
of PRICE, MOUTH, CHOICE and NURSE and the inventory that now holds them, an empty
`shabda_varna_inventory_gaps`, fewer phonotactic reports, `shabda_detect_language` counting only letters
that are Latin alone, and `shabda_normalize` keeping the letters and marks that Unicode 18.0.0 added. No
conversion's events changed over 126,000 lines in each language. The kept tables survive a caller's
allocation scope and `alloc_reset`. shabdakosh is no longer `optional`. The
[audit](../audit/2026-12-25-audit.md) found 19 faults, all in 3.2.0 too and all repaired: the worst let
4,096 letters of one kind take a second, and longer words minutes. Its repairs move the output of
text that is not UTF-8, of nested strong emphasis and of breaks of no length, and of nothing else in
the comparison.

**3.2.0** (2026-11-17): dictionary stress. shabdakosh 3.2.0 keeps CMUdict's stress digits, and a
dictionary word takes them (1 Primary, 2 Secondary, 0 Unstressed; function words stay unstressed).
Polysyllabic content words with the right primary stress go from 87.8% to 100%, and with the whole
pattern from 62.9% to 100%. Only stress changes, and only in English. One function added
(`shabda_assign_stress_dictionary`). Conversions are 4–11% faster, and `shabda_g2p_new` about 2 ms
slower (shabdakosh's map build).

**3.1.3** (2026-11-17): the accuracy sweep, over every module, with accuracy as the oracle
([ADR-0002](../adr/0002-accuracy-over-rust-parity.md)). No dependency change. A new English
letter-to-sound engine (NRL rules, tuned on CMUdict: 13.7% → 46.4% of held-out words exact), English
stress rules (70.9% → 87.9% of polysyllables), accurate Spanish, German, Hindi, Sanskrit and Arabic rules
(Swadesh exact words: es 16 → 72%, de 28 → 80%, hi 40 → 88%, ar 0 → 28%), per-language onsets, English
number and abbreviation reading, seven heteronym rules fixed, SSML 1.1 / XML handling. Four functions
added, none removed. Output changes in every language; conversions 8–14% slower.

**3.1.2** (2026-11-17): dependency release plus the allocator-taking conversion. shabdakosh 3.1.4,
svara 3.14.0, varna 2.6.0, with hisab 3.5.0 / naad 2.3.5 / goonj 2.3.2 coming in transitively and
sakshi 2.5.10 as the stdlib leaf, each its dep's newest tag; cyrius stays 6.7.18. Adds
`shabda_convert_a` / `shabda_convert_with_a` (hoosh's issue, now archived): every allocation from the
caller's Allocator, 0 bytes on the default heap. No function removed, no signature changed. Output
changes for ARPABET `IY`, now /iː/ (shabdakosh 3.1.3), and the rules and IPA tables drop the Rust's
`VOWEL_E` stand-ins and give Spanish its trill, under the new bar: accuracy is the oracle and
`rust-old/` the capability list ([ADR-0002](../adr/0002-accuracy-over-rust-parity.md)). Fixes a
builder overflow on a refused grow.

**3.1.1** (2026-11-07): toolchain and dependency release plus an audit cleanup. cyrius 6.7.18,
shabdakosh 3.1.1, svara 3.6.3, varna 2.5.2, with hisab 3.4.1 / naad 2.3.3 / goonj 2.3.1 /
sakshi 2.5.10 coming in transitively, each its dep's newest tag. No behavior, API or output
change. `cyrius audit` exits 0 again: fmt, lint (14 warnings in `tests/`) and docs (40 public fns
given doc comments) are clean. `dist/shabda.deps` is gone, because no stdlib leaf is left to name.

**3.1.0** (2026-11-07): toolchain and dependency release onto the cyrius 6.7 language minor.
cyrius 6.7.9, shabdakosh 3.1.0, svara 3.6.0, varna 2.5.0, with hisab 3.4.0 / naad 2.3.0 /
goonj 2.1.0 / sakshi 2.5.8 coming in transitively. No source or API change. A minor because
consumers now need cyrius 6.7.2 or later (svara 3.6.0's floor). One output change, inherited from
shabdakosh 3.1.0: `portuguese` now comes from the dictionary instead of the rules, as in
`rust-old/`.

**3.0.6** (2026-11-07): toolchain and dependency refresh. cyrius 6.6.20, shabdakosh 3.0.8,
svara 3.5.6, varna 2.4.3, with hisab 3.3.7 / naad 2.2.5 / goonj 2.0.6 / sakshi 2.5.7 coming in
transitively. No source or API change. Dropped the `path` overrides that had made the svara and
varna tags inert. 3.0.4 and 3.0.5 were toolchain pins (6.5.37, 6.6.3).

**3.0.3** (2026-09-01) — priority-1 audit sweep. 13 confirmed defects fixed
(quadratic syllable allocation, the SSML nesting SIGSEGV, five ASCII-for-Unicode
predicates, the `<break>` u32 domain, a UTF-8 over-read, `ConvertOptions` aliasing,
five allocate-instead-of-mutate loops, 8 unguarded allocations, a host-process kill on
an empty pronunciation vec), the test entry files' discarded exit status, and a fuzz
driver that was two literals. 727 assertions (was 653); `cyrius audit` exits 0.

**3.0.2** (2026-09-01) — dependency + toolchain pin refresh over 3.0.1 (svara 3.5.4,
shabdakosh 3.0.5, varna 2.4.1, cyrius 6.5.36), plus [ADR-0001](../adr/0001-shabdakosh-declared-optional.md):
shabdakosh is declared `optional` to work around the dep-sidecar resolver.
**3.0.1** (2026-07-06) was a dependency + toolchain pin refresh over the 3.0.0 port
(svara 3.1.0, shabdakosh 3.0.2, cyrius 6.4.12). **3.0.0** (RELEASED 2026-07-06) was
the Rust→Cyrius port: full behavioral parity with the Rust 2.0.0 surface, ~5,000
lines of Rust preserved at `rust-old/`, then the parity oracle. Since 3.1.2 it is the capability
reference and accuracy is the oracle ([ADR-0002](../adr/0002-accuracy-over-rust-parity.md)).

## Toolchain

- **Cyrius pin**: `6.7.24` (in `cyrius.cyml [package].cyrius`). At 3.3.0, as at every bump since 3.1.0,
  `lib/` and `cyrius.lock` were regenerated from scratch, with `cyrius deps` run into an empty `lib/`
  and no lock: a resolve into the old ones leaves files behind that no leaf asks for any more.
- **6.7.24 pin set** (3.6.0): shabdakosh 3.5.0, svara 3.15.0, varna 2.7.0, hisab 3.6.0, naad 2.3.6 and
  goonj 2.4.0 all pin exactly 6.7.24. svara's manifest supplies the hisab, naad and goonj versions.
  sakshi has no commit pin: it is the stdlib leaf.
- **`cyrius tests` is gone** (removed in 6.7.12). Run every suite with `cyrius test tests`, or
  with the bare `cyrius test`, which CI runs.
- **6.7.x meaning changes**: `src/`, `tests/` and `fuzz/` hold none of the constructs whose meaning
  6.7.0–6.7.24 changed: lone `!`, unary `-` / `~`, `for` steps, `*T` derefs, slices, the newly
  reserved words, `struct` / `Str` / multi-value returns, `**T`, closures, `impl`, narrow integer
  annotations, duplicate globals or fns. See the 3.1.0 and 3.1.1 CHANGELOG entries. The one
  natively typed spot is the `f32` multiply in `src/ssml.cyr` (`<break time="Xs">`), checked
  bit-exact across 6.7.9 and 6.7.18 over 404,075 inputs, and across 6.7.18 and 6.7.24 over 20,000.
  New code should avoid these constructs or be checked against the rules.
- **No `path =` beside `git`/`tag` in `[deps.*]`.** Since cyrius 6.7.6 a build takes the tag all the
  same, and `CYRIUS_LOCAL=1` switches to the path. Through 6.7.5 a path made the tag inert.
- **`cyrius audit` exits 0** since 3.1.1, with fmt, lint, docs, tests and bench all clean. It had
  failed from 3.0.5 through 3.1.0. CI runs `cyrius fuzz` since 3.3.0 but not the audit command, so run
  that before a release.

## Allocators

- **`shabda_convert_a` / `shabda_convert_with_a`** take an Allocator first and draw every allocation
  from it, the events included. `shabda_convert` / `shabda_convert_with` are wrappers over
  `default_alloc()`. CLAUDE.md states the rule new code on the convert path must keep.
- **No public `_a` form yet** for `shabda_convert_ssml`, `shabda_convert_streaming`, `shabda_speak` or
  `shabda_speak_with`. They allocate on the default heap. The first two have one inside
  (`_shabda_convert_ssml_a`, `_shabda_convert_streaming_a`, 3.5.0), which the tests use.
- **Every allocation goes through the helpers in `src/error.cyr`** (3.3.0): `_shabda_alloc_a`,
  `_shabda_vec_new_a`, `_shabda_vec_cap_a`, `_shabda_vec_push_a`, `_shabda_str_builder_a`,
  `_shabda_str_cstr_a` and the rest. New code uses them, not `alloc_via` or `vec_new_a`: the stdlib's
  own `_a` forms give 0 or -1 when the Allocator refuses, and `str_cstr` and `str_lower_cstr` have none.
  The stand-ins for the dependencies are gone since 3.3.0: svara has `svara_phoneme_event_new_a`, and a
  shabdakosh lookup of a lowercase word, which is all a conversion asks for, allocates nothing.
- **Shared tables are built in `shabda_g2p_new`**: the heteronym rules, the English letter-to-sound
  rule table with its stress lists, and varna's inventory, phonotactics and scripts. A conversion reads
  the engine and the first two, and writes only its Allocator and the event vec, so
  threads can share one engine, each with its own arena (`tests/allocator.tcyr`, four threads). The
  validators and `shabda_detect_language` read varna's.
- **The kept tables have blocks of their own** (3.3.0), so a first use inside a caller's allocation
  scope does not lose them with the scope, nor `alloc_reset` (`tests/scope.tcyr`). A block is there before its table is
  built (3.6.1), so a refusal leaves none half built (`tests/first_use.tcyr`). shabda's own two and a loaded dictionary
  have theirs from the freelist heap, and are 0 when it is refused. varna's are kept by varna, on the heap in force when
  they are built, and varna writes to what it gets without a look. So every call that can build one goes through
  `_shabda_kept0` / `_shabda_kept1` in `src/error.cyr`, which open a scope over 48 KB of static storage. When a suite says
  that a table has outgrown its block, after a new varna or shabdakosh or more rules, raise its size. Once a thread has started no scope can be opened: a program that
  then calls `alloc_reset` must have made its engines before the thread. An engine is not a kept
  table: one made inside a scope goes with it.
- **A refused allocation is an error of the conversion** (3.5.0, ADR-0003), and ends the process with status 1 in the
  functions that have no error to return. svara's in `shabda_speak` give an error code or a fault. The README's *Text from outside* says what a text costs.

## Port decisions (Rust → Cyrius)

- **Errors**: **sakshi** packed-i64 codes (`[ctx][category][code]`, `0 == ok`), not
  `thiserror`. The Rust `ShabdaError` variants → `SHABDA_ERR_*` codes + `shabda_err_name()`;
  the `From<ShabdakoshError>` impl → a `SHBDK_ERR_*` → `SHABDA_ERR_*` code translation.
- **Returns**: `Option<T>` → sentinels; `Result<T>` → pointer-or-0 / out-param. Fallible
  `convert*` / `speak*` return a packed error (`0 == ok`, test with `shabda_is_err`) and write
  their result vec (events / samples) to an out-param slot; `convert_streaming` has no result
  vec, so it returns the packed error directly and drives its work through an `fnptr` callback.
- **Traits**: → function-pointer / enum-tag dispatch. No serde derive — serialization is
  hand-written where needed.
- **Numerics**: `f32` prosody/rate scalars widened to `f64`. ⚠ **This was never a
  decision** — Cyrius had no scalar f32 when the port was written. It does now
  (`f32_from` / `f32_to` plus native `addss`/`mulss` on `f32`-typed params). 3.0.3
  restored native f32 where shabda owns the whole computation — the
  `<break time="Xs">` multiply. The rest is **svara's to undo, not shabda's**:
  `SvPhonemeEvent.duration` is `f64` and svara's base durations are f64 constants
  (0.08 / 0.12 / 0.18) where the Rust svara used f32 throughout, so shabda rounding its
  own prosody arithmetic to f32 would match neither the oracle nor the current stack.
  Restoring f32 end to end is a svara-first change, and breaking for
  `shabda_convert_options_with_speaking_rate` / `shabda_timing_new`, which take f64 bit
  patterns.
- **Where the port is accurate and `rust-old/` is not** ([ADR-0002](../adr/0002-accuracy-over-rust-parity.md)
  is the standing reason; each release's CHANGELOG lists the output it changes):
  - 3.0.3, toward the zero-panic contract, where the Rust crashes: the SSML parser caps
    element nesting at `SHABDA_SSML_MAX_DEPTH = 256` instead of recursing until the stack
    is gone, and `shabda_select_phonemes` returns an empty vec on an empty pronunciation vec
    instead of reaching `_vec_die()`, which kills the host process rather than panicking.
  - 3.1.2, the rules and IPA tables: /iː/ is `SVARA_PH_VOWEL_LONG_I` (the Rust used
    `VOWEL_E`, svara's /e/), German ü / y are `SVARA_PH_VOWEL_Y`, and Spanish trills rr, a
    word-initial r and an r after n / l / s with `SVARA_PH_TRILL_ALVEOLAR` (the Rust gave rr
    the English /ɹ/ and every r the tap). `VOWEL_E` is /e/ in every IPA table, and the
    Spanish tap and trill are spelled `ɾ` and `r`.
  - 3.1.3, the accuracy sweep over every module: the English rules are NRL's, tuned on CMUdict;
    English stress follows English's rules; every language's rules use the phonemes its phonology has;
    the text, heteronym and SSML fixes. The 3.1.3 CHANGELOG entry lists every output change and how it
    was measured.
  - 3.2.0, dictionary stress: a dictionary word's stress is CMUdict's (shabdakosh 3.2.0).
  - 3.3.0: the English IPA table names aɪ aʊ ɔɪ ɝ, a vowel or silence always ends a consonant run in
    the phonotactics, and language detection counts letters that are Latin alone. Letters and marks are
    those of Unicode 18.0.0.
- **Still inaccurate** (the roadmap's *Accuracy sweep* item, which 3.1.3 left open): varna's
  Hindi, Sanskrit and German inventory gaps, Spanish and German stress, non-English number reading,
  unvocalized Arabic, German lexical exceptions, and the rest listed there.
- **Feature flags COLLAPSE**: CYRIUS has no feature flags, so the Rust `std` / `varna` / `json` /
  `logging` / `full` gates are gone — varna phoneme-inventory validation, language detection, and
  every other capability are always compiled into the one bundle.
- **Naming**: every symbol prefixed `shabda_` / `SHABDA_` / `Shabda` (flat link namespace;
  coexists with shabdakosh's `shbdk_`, svara's `SVARA_PH_*`, and varna's bare symbols).

## Modules (9 of 9 ported + green)

Leaf-first order (`src/main.cyr` / `[lib].modules`):

| Rust module | Cyrius | Status |
|-------------|--------|--------|
| error.rs | src/error.cyr | ✅ ported |
| normalize.rs | src/normalize.cyr | ✅ ported |
| syllable.rs | src/syllable.cyr | ✅ ported |
| heteronym.rs | src/heteronym.cyr | ✅ ported |
| ssml.rs | src/ssml.cyr | ✅ ported |
| rules.rs | src/rules.cyr | ✅ ported |
| prosody.rs | src/prosody.cyr | ✅ ported |
| validate.rs | src/validate.cyr | ✅ ported |
| engine.rs | src/engine.cyr | ✅ ported |

- **error.cyr** — `ShabdaError` → sakshi packed codes + `shabda_err_name`; `From<ShabdakoshError>` map;
  the UTF-8 decoder, white space, and the allocation helpers.
- **normalize.cyr** — abbreviation/acronym/number expansion, foreign-word diacritic detection, emphasis markers.
- **syllable.cyr** — syllabify via Maximal Onset Principle with sonority constraints.
- **heteronym.cyr** — context-trigger heteronym disambiguation over shabdakosh `Pronunciation`s.
- **ssml.cyr** — SSML subset parser (`<break>` / `<emphasis>` / `<prosody>`).
- **rules.cyr** — letter-to-sound rules: English + Spanish / German / Hindi / Arabic / Sanskrit (native scripts + romanized fallback).
- **prosody.cyr** — stress, emphasis, speaking-rate clamp (50–300 WPM), timing profiles, intonation mapping.
- **validate.cyr** — phoneme→IPA (per-language), varna inventory + phonotactics validation (always compiled).
- **engine.cyr** — G2PEngine / Language / ConvertOptions / TimingProfile; `convert` / `convert_with` / `convert_ssml` / `convert_streaming` / `speak` / `speak_with`; `detect_language`, `phoneme_inventory`.

## Tests

**1,704 assertions** across 13 `.tcyr` suites + the fuzz harness — all green (3.2.0's suites held
1,393; the 1,404 recorded for it also counted their 11 summary lines):

| Suite | Assertions |
|-------|-----------|
| error | 25 |
| normalize | 122 |
| syllable | 96 |
| heteronym | 58 |
| ssml | 97 |
| rules | 293 |
| prosody | 91 |
| validate | 251 |
| engine | 394 |
| shabda (crate-level) | 37 |
| allocator | 9 |
| scope | 18 |
| hostile | 213 |
| fuzz (`shabda.fcyr`) | corpus + some 9,000 generated cases |

`hostile.tcyr` (3.3.0) holds the audit's findings: words of 64 KB made of one unit, timed against a plain
one; bytes that are not UTF-8; deep SSML; speech of hours; arguments of 0; and every allocation refused in
turn, in forked children. The numbers in its group names are the report's.

`allocator.tcyr` is its own process because its first group must run before any
conversion. It converts from four threads at once; `thread` is declared in `cyrius.cyml` for it,
`scope.tcyr` and `hostile.tcyr`. `scope.tcyr` is apart for the same reason: its first two groups must make the
process's first use of the kept tables. Since 3.1.2 every fuzz case also converts through
`shabda_convert_a` on a dirtied arena and must match `shabda_convert` and keep nothing
on the default heap; since 3.1.3 it does so on all six engines and feeds the raw bytes to all six rule
sets. `cyrius fuzz`, `--poison` and `--bounds` all pass, each in about a minute. The harness
keeps one engine per language (3.3.0) and also holds the audit's limits on events and memory, not on time,
which `hostile.tcyr` holds; its header lists what it checks.
It takes about 1 GB, and 4.3 GB under `--poison`, which reuses no memory: there it runs fewer cases.

**Accuracy measurement** is not in the suites. `programs/pronounce.cyr` does it for English since 3.4.0
([docs/pronunciation.md](../pronunciation.md)). The gold sets of 3.1.3, and of 3.2.0's stress, are the CMUdict words of
shabdakosh's `data/cmudict-5k.txt` (English rules and stress, tuned on the even half and measured on the
odd one) and varna's Swadesh lists (25 words per language, the independent check elsewhere). The 3.1.3
CHANGELOG entry gives the method and the figures; rerun them before claiming an accuracy change.

Run one suite with `cyrius test tests/<mod>.tcyr`, all with `cyrius test tests`, the
fuzz corpus with `cyrius fuzz`. Every entry file exits through the target-resolved
`SYS_EXIT`; before 3.0.3 they used a raw `syscall(60, rc)`, which is `exit` only on
x86-64 Linux/macOS — on AGNOS the pass/fail result was discarded and a failing suite
read as green.

## Benchmarks

`tests/shabda.bcyr` (x86_64), run with `cyrius bench tests/shabda.bcyr`.

**3.3.0**, fastest of 24 alternated runs of 3.2.0 on cyrius 6.7.18 and 3.3.0 on 6.7.24 in one session, on a
busy machine, and beside each the change in instructions run in user mode (`perf_event_open`):
g2p_hello_world 22.83 → 10.03 µs (-60%), g2p_sentence 101.09 → 48.62 µs (-51%), g2p_sentence_arena
93.09 → 44.70 µs (-51%), speak_hello 4.05 → 3.41 ms (-9%), speak_sentence 12.22 → 10.74 ms (-8%),
dict_english_construction 16.85 → 14.57 ms (-26%), dict_lookup_hit 196 → 148 ns (-15%), dict_lookup_miss
222 → 158 ns (-18%). The audit's repairs take 31 to 44% of a conversion's instructions; the compiler's
share of the rest and the dependencies' were not separated. Count instructions when the machine is busy:
6 alternated runs before these gave the speak rows 51 to 55% less time, which the counts do not bear out.

**3.2.0**, medians of 12 alternated runs of 3.1.3 and 3.2.0 in one session: g2p_hello_world 16.95 →
15.15 µs (-10.6%), g2p_sentence 70.72 → 66.70 µs (-5.7%), g2p_sentence_arena 67.42 → 64.51 µs
(-4.3%): a dictionary word skips syllabification and the stress rules. dict_english_construction
7.88 → 9.86 ms (+25.2%), shabdakosh decoding the stress of 10,640 pronunciations; `shabda_g2p_new`
pays it once. speak_* and lookups within noise.

**3.1.3**, medians of 8 alternated runs of 3.1.2 and 3.1.3 in one session: g2p_hello_world 15.75 →
17.05 µs (+8.3%), g2p_sentence 62.88 → 71.50 µs (+13.7%), g2p_sentence_arena 59.56 → 67.90 µs (+14.0%),
speak_hello 3.56 → 3.74 ms (+4.9%); speak_sentence, construction and lookups within noise. The cost is
the new stress, syllable and normalization passes (not profiled further). A word through the English
rules costs 17–22 µs, from 3.6–4.9 µs; no bench row covers the rules.

**3.1.2**, medians of **8** runs of three builds alternated in one session: 3.1.1, the 3.1.2 deps with
3.1.1's source, and 3.1.2.
That session ran slow: 3.1.1's own rows read about 19% above the figures recorded at 3.1.1, so compare
within a table, never across sessions. The lookup rows are sub-µs, and the stdlib hashmap seeds itself
per process, so they move from run to run: use at least 5 alternated rounds before calling a lookup
row changed.

| Benchmark | 3.1.1 | 3.1.2 deps, 3.1.1 source | 3.1.2 |
|-----------|-------|--------------------------|-------|
| g2p_hello_world | 18.22 µs | 18.45 µs | 18.95 µs |
| g2p_sentence | 72.77 µs | 73.18 µs | 75.27 µs |
| g2p_sentence_arena | — | — | 69.69 µs |
| speak_hello | 6.32 ms | 4.21 ms | 4.18 ms |
| speak_sentence | 20.71 ms | 12.89 ms | 12.94 ms |
| dict_english_construction | 9.40 ms | 9.34 ms | 9.56 ms |
| dict_lookup_hit | 164 ns | 172 ns | 167 ns |
| dict_lookup_miss | 193 ns | 192 ns | 190 ns |

svara 3.8.x makes both speak rows 33–38% faster. Twelve more alternated runs of the last two builds
put the `_a` refactor at +0.5% (`g2p_hello_world`) and +2.9% (`g2p_sentence`), with overlapping
interquartile ranges, while `dict_lookup_hit`, the same code in both, moved +2.2%. `g2p_sentence_arena`
(`shabda_convert_a` into an arena reset per conversion) read 64.47 µs there, 3–6% under either
default-heap form.

## Distlib bundle

`cyrius distlib` → `dist/shabda.cyr` (v3.6.1). There is no `dist/shabda.deps` sidecar since
3.1.1. Module order is the `[lib].modules` list in `cyrius.cyml`. Consumers pull the bundle
rather than rebuilding from `src/`.

Since cyrius 6.6.18 the sidecar lists only what the compile-verify proves the bundle needs beyond its
named deps, and that is nothing: `unicode` comes with shabdakosh's sidecar, `freelist` and `bayan` with
svara's, `result` and `hashmap` with varna's.

Since 3.3.0 shabdakosh resolves through shabda's own manifest, so a consumer that names only
`[deps.shabda]` gets the whole chain (checked with such a program), and `cyrius distlib` no longer lists
`shbdk_*` names for the consumer to supply.

The check refuses an undefined *variable*, though it passes an undefined function. That is why
shabda names CMUdict's stress digits itself (`SHABDA_DICT_STRESS_PRIMARY` / `_SECONDARY`, checked
against shabdakosh's in `tests/prosody.tcyr`) instead of reading `SHBDK_STRESS_*`.

## Dependencies

Direct, declared git+tag only in `cyrius.cyml` (no `path`; see Toolchain):

- **shabdakosh** 3.5.0 (`dist/shabdakosh.cyr`) — pronunciation dictionary (`shbdk_*`). Its bundle needs svara and varna in scope; its sidecar lists `unicode`. It was declared `optional` and copied by hand from 3.0.2 through 3.2.0 ([ADR-0001](../adr/0001-shabdakosh-declared-optional.md)).
- **svara** 3.15.0 (`dist/svara.cyr`) — `SVARA_PH_*` phonemes, `PhonemeEvent`, sequence/voice/render for `speak()`. Its sidecar lists `freelist` and `bayan`. Its manifest carries the hisab 3.6.0 / naad 2.3.6 / goonj 2.4.0 git pins the whole chain folds; hisab sets the consumer floor at cyrius 6.7.23.
- **varna** 2.7.0 (`dist/varna.cyr`) — phoneme inventories, phonotactics, script detection. Its sidecar lists `result` and `hashmap`. Its English inventory has all of shabda's English phonemes since 2.7.0, and its script ranges come from Unicode's Script_Extensions, which is why `shabda_detect_language` also asks for a letter that no other script holds.
- **Lock**: 6 commit pins (shabdakosh, svara, varna, hisab, naad, goonj) plus a `cyrius 6.7.24` toolchain row; 68 hashed files.
- **stdlib**: syscalls, string, alloc, str, fmt, vec, io, args, assert, fnptr, atomic, sakshi, math, ganita, tagged, hashmap, bayan, mmap, bench, slice, result, callback, **unicode**, **freelist**, **thread**.
  `thread` is new at 3.1.2, for the tests alone; nothing in `src/` creates a thread.
  `unicode` is new at 3.0.3 — `unicode_category` (GeneralCategory) and `unicode_to_lower`
  (casefold) back `_shabda_is_alpha` / `_shabda_is_upper` / `_shabda_to_lower_cp`, and since 3.3.0
  `unicode_is_alphabetic` backs `shabda_detect_language`. Its tables are Unicode 18.0.0 since cyrius
  6.7.23, and were 17.0.0 at 3.2.0.
  `freelist` is new at 3.3.0, the heap of the kept tables.
- `lib/sakshi.cyr` is **2.7.1**, the 6.7.24 snapshot's copy. No dep in the chain commit-pins sakshi.

## Consumers

dhvani (audio engine), hoosh (LLM gateway) and vansh (voice AI shell) pull `dist/shabda.cyr`. All three
pinned 3.2.0 when 3.3.0 was made.
