# Contributing to shabda

Thank you for your interest in contributing to shabda, the grapheme-to-phoneme engine for AGNOS,
written in [CYRIUS](https://github.com/MacCracken/cyrius).

## Getting Started

1. Fork the repository
2. Clone your fork
3. Create a feature branch: `git checkout -b feature/your-feature`
4. Make your changes following the guidelines below
5. Submit a pull request

## Development Requirements

- The **CYRIUS toolchain** (`cyrius`). The exact version is pinned in [`cyrius.cyml`](cyrius.cyml)
  under `[package].cyrius`; do not hardcode it elsewhere.
- `cyrius deps` to resolve the git+tag dependencies (shabdakosh, svara, varna) into `lib/`.

There is no Rust/cargo toolchain. The Rust original is kept in `rust-old/` as the list of
capabilities; do not modify it.

## Code Quality Requirements

Before submitting a PR, run the project sweep (fmt + lint + docs + tests + bench) and the fuzz
harness:

```sh
cyrius audit
cyrius fuzz
```

Or the individual checks:

```sh
cyrius fmt <file.cyr>          # format in place (--check verifies without writing)
cyrius lint <file.cyr>         # static analysis
cyrius test tests              # run every tests/*.tcyr suite
```

After a change under `src/`, run `cyrius distlib`: consumers use `dist/shabda.cyr`.

## Code Standards

- **Accuracy is the oracle, `rust-old/` the capability list**
  ([ADR-0002](docs/adr/0002-accuracy-over-rust-parity.md)). Every output change that a consumer can
  see goes in the CHANGELOG.
- **Prefix everything** `shabda_` / `SHABDA_` (the distlib links flat).
- **Additive enums**: give every dispatch a default arm.
- **`#must_use`** on pure functions.
- **Zero `unwrap`/`panic`**: errors are **sakshi** packed-i64 codes (`0 == ok`, test with
  `shabda_is_err`), and a fallible function writes its result to an out-param.
- **A conversion allocates only through the Allocator it is given.** `CLAUDE.md` has the rule in full.
- Dictionary-first, rules as fallback; accuracy over speed.
- Phoneme output must be compatible with svara's `PhonemeEvent`.

## Changing the Pronunciation Rules

1. Change the rule in `src/rules.cyr`, or the stress rules in `src/prosody.cyr`.
2. Add a test with the right pronunciation, taken from a dictionary or a grammar, not from the output.
3. Measure it against gold pronunciations, as `docs/development/state.md` (Tests) describes, and give
   the numbers. A rule that makes a gold word worse needs a stated reason.

## Benchmarks

All performance-related changes must include benchmark results. Run:

```sh
cyrius bench tests/shabda.bcyr
# or, to append the results to benches/history.csv
./scripts/bench-history.sh
```

## License

By contributing, you agree that your contributions will be licensed under GPL-3.0-only (version 3 of
the License only).
