# A refused allocation ends the program, also in `shabda_convert_a`

**Status:** open.
**Placement:** unpinned.
**Discovered:** 2026-12-30, letting figures speak in kiran (phase 7.3).
**Severity:** Low: it takes a machine without memory. But then a line of dialogue ends the whole game.
**Affects:** shabda 3.3.0 (tag `3.3.0`, also `main`).
**Needed by:** kiran 2.0.0, whose code has no path that ends the program. It has a stand-in (`src/speech.cyr`, `_kiran_speech_begin`).

## Summary

`shabda_convert_a` documents it: "A conversion has no error for a refused allocation: whichever one is refused, the process ends with status 1". That is so with an Allocator of the caller's as well, which may be one that is meant to refuse.

## What kiran does

It opens an arena with 64 KB and 3.3 KB for each byte of the text before it calls, by the README's figure of 3.2 KB a byte at most, and doesn't speak when it gets none. For a sentence of 90 bytes that reserves 360 KB of which 17 KB are used, and texts are held to 4,096 bytes.

## What would do

An error, `shabda_err_...`, from `shabda_convert_a` and `shabda_convert_with_a` when their Allocator refuses. The default heap may keep ending the program, if that is wanted. `shabda_g2p_new` as well, which builds 7 MB of tables.
