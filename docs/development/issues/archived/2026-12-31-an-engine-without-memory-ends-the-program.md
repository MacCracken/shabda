# `shabda_g2p_new` ends the program when its tables get no memory

**Status:** resolved in shabda 3.6.1 (2026-12-31).
**Placement:** `shabda_g2p_new`, and what it builds once for the process (`_shabda_het_rules`, `shabda_inventory_for`, `_shabda_en_rules_table`).
**Discovered:** 2026-12-31, in the audit of kiran before 2.0.0.
**Severity:** Low: it takes a machine without memory, at the moment when a game begins to speak.
**Affects:** shabda 3.6.0.
**Needed by:** kiran, whose own code has no path that ends the program. `kiran_voices_start` promises an `Err` without memory.

## Summary

The first line is right: without memory for the engine itself it returns 0. The tables behind that are built with calls that end the process, "vec: alloc failed" or "shabda: alloc failed", exit 1. With `fl_fail_after(37)` and more, set before kiran's voices start, the program ends there.

## What kiran does

It checks the answer for 0, and its comment says that the program can end there.

## What would do

0 in place of the end, with whatever tables were finished kept for the next try. The conversions do so since 3.5.0 (ADR-0003), and the archived issue `a-refused-allocation-ends-the-game` asked for it here as well.

## What was done (3.6.1)

`shabda_g2p_new` returns 0 whichever memory it is refused. Each table is built in one block, which is asked for before the first
entry is written. What was finished is kept, and a try in vain takes nothing else. `shabda_g2p_dictionary`, which
loaded the dictionary in the same way, returns 0 too.

varna's builders write to what `alloc()` gives them without a look, so the inventories, the phonotactics and the scripts are built
in static storage and cannot be refused.

**For kiran:** the check for 0 is enough, as long as the engines are made before the program starts its first thread. After one the
stdlib opens no allocation scope, and varna's tables lie on the default heap as before. With `fl_fail_after(n)` a first engine
is 0 for n = 0 and 1, and whole from 2 on: two blocks, where it asked for 2,067.
