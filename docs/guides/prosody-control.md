# Prosody Control

shabda provides several ways to control speech prosody (emphasis, rate, timing). The examples share
an engine and a slot for the result, a vec of svara `PhonemeEvent`s:

```cyrius
var g = shabda_g2p_new(SHABDA_LANG_ENGLISH);
var slot = alloc(8);
```

Each call returns `0`, or a packed error to test with `shabda_is_err`.

## Convert options

Options are passed to `shabda_convert_with` for per-call control. Each `with_` function returns a new
set and leaves the one it was given as it was, so one base can serve several:

```cyrius
var base = shabda_convert_options_new();

# Emphasis detection: "IMPORTANT" gets primary stress and 1.3x duration.
var emph = shabda_convert_options_with_emphasis(base, 1);
var err = shabda_convert_with(g, "This is IMPORTANT", emph, slot);

# Slow speech (75 WPM, default is 150).
var slow = shabda_convert_options_with_speaking_rate(base, f64_from(75));
err = shabda_convert_with(g, "slow and clear", slow, slot);
```

## Emphasis markers

When emphasis detection is on, two patterns are read:

- **ALL-CAPS** (3+ letters): `HELLO`
- **asterisks**: `*important*`

Emphasis boosts vowels to Primary stress and scales duration by 1.3x.

## Speaking rate

`shabda_convert_options_with_speaking_rate` takes words per minute as an f64 and scales all phoneme
durations. The rate is clamped to 50-300 WPM. Default is 150 WPM. Durations do not go below 30 ms for
a consonant and 50 ms for a vowel.

## Timing profiles

A timing profile scales vowels, consonants and pauses independently, each by an f64 factor:

```cyrius
var crisp = shabda_timing_new(0.8, 1.0, 0.7);    # shorter vowels and pauses
var drawn = shabda_timing_new(1.3, 1.0, 1.5);    # longer vowels and pauses

err = shabda_convert_with(g, "one, two, three", shabda_convert_options_with_timing(base, crisp), slot);
```

## SSML

For control in the text itself, use `shabda_convert_ssml`:

```cyrius
err = shabda_convert_ssml(g, "<speak>Hello <break time=\"500ms\"/> <emphasis level=\"strong\">world</emphasis> <prosody rate=\"slow\">how are you</prosody></speak>", slot);
```

Supported tags: `<speak>`, `<break>`, `<emphasis>`, `<prosody>`. The text of any other element is
read, and its tags are ignored.
