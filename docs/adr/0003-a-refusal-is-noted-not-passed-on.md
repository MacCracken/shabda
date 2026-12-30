# 0003 — A refused allocation is noted in a guard, not passed on

**Status**: Accepted
**Date**: 2026-12-30 (shabda 3.5.0)

## Context

Through 3.4.0 an Allocator that refused an allocation ended the process, whatever the program had meant by giving one that
can. kiran lets figures speak in a game, and there a line of dialogue would end the game. It asked for an error
([the issue](../development/issues/archived/2026-12-30-a-refused-allocation-ends-the-game.md)).

The source has some 330 calls to the allocation helpers below a conversion. Most of the functions they stand in return a vec, a text or a number, and have no error to return.

## Decision

A conversion gives the functions below it a **guard** in place of the caller's Allocator. It is a copy of that Allocator on
the conversion's own stack, with a note behind it and one empty object of each kind. On the first refusal the helper writes
the note, makes the guard refuse everything from then on, and hands out the empty objects. The functions run to their end
with less or nothing in hand, and the conversion reads the note and returns `shabda_err_out_of_memory()`.

An Allocator that is no guard ends the process as before. So the functions with no error to return keep their contract.

## Consequences

- **15 places changed, not 330.** They are the ones that read an element without having found it by the length of the same
  vec, or that use a raw block. `src/error.cyr` has the rule that new code must keep.
- **A conversion with all its memory is what it was**: the same events and the same allocations over 26,040 lines in six languages
  (32 bytes fewer for `shabda_convert_a`), and 0.4 % more instructions, for making the guard and reading the note.
- **Threads share nothing.** The guard is on the stack of the conversion.
- **The rule is not checked by the compiler.** `tests/refused.tcyr` refuses every allocation of 25 texts in turn, and `cyrius
  fuzz` one at random for 30,000. Of 27 faults planted in the places above, the suite catches 25. The other two are two checks in the
  SSML parser that stand in for each other, and it catches them together.

## Alternatives considered

- **Return the refusal through every function.** It is what the stdlib does. It changes the signature or the meaning of the
  result of some 100 functions, and one forgotten check is a fault that no test may reach.
- **Jump out of the conversion.** Cyrius has no such jump, and one in assembly would be needed for each target.
- **Ask for the most a text can need before starting.** That is what kiran's stand-in does: 360 KB for a sentence that takes 17.
