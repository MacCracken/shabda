# Errors

A function that can fail returns a packed error, an i64: 0 is ok. It writes its result to an out-parameter, and only when
it returns 0.

```cyrius
var slot[8];
var err = shabda_convert(engine, "Hello world.", &slot);
if (shabda_is_err(err) == 1) {
    println(shabda_err_name(err));
    return 1;
}
var events = load64(&slot);
```

| Error | Text | When |
|---|---|---|
| `shabda_err_invalid_input()` | invalid input | an argument is 0, the text is empty or only spaces, or an SSML document cannot be read |
| `shabda_err_rule_error()` | rule error | `shabda_speak` cannot render the events: svara refuses them, every one has no length, or they are more samples than one vec holds |
| `shabda_err_out_of_memory()` | out of memory | a conversion was refused an allocation (3.5.0) |
| `shabda_err_dict_parse()` | dictionary parse error | what `shabda_from_shabdakosh_err` makes of an error of shabdakosh |
| `shabda_err_unknown_word()`, `shabda_err_unsupported_language()` | unknown word, unsupported language | never by shabda itself. They are for a program that is stricter |

Compare with `==`: each is one fixed number.

A word that no dictionary and no rule knows is no error. It has no events, and the conversion goes on. So a text without any
letters gives 0 and an empty vec.

## When the memory runs out

`shabda_convert_a` and `shabda_convert_with_a` take their memory from the Allocator they are given. When it refuses, they
return `shabda_err_out_of_memory()`:

```cyrius
var al = arena_allocator(65536);                    # as large as this, and no larger
...
reset_via(al);
var err = shabda_convert_a(al, engine, line, &slot);
if (err == shabda_err_out_of_memory()) { return say_nothing(line); }
```

- `slot` is as it was, and the engine is unharmed. The next conversion can go ahead.
- What the conversion had taken stays taken until the arena is reset.
- It asks for nothing more after the first refusal, and is soon done.

`shabda_convert`, `shabda_convert_with`, `shabda_convert_ssml`, `shabda_convert_streaming` and the conversion in
`shabda_speak` do the same with the default heap. `shabda_convert_streaming` has then called back for the words before it,
each of them whole.

`shabda_g2p_new` returns 0, whichever memory it is refused (3.6.1), and `shabda_g2p_dictionary` too. Ask again when there is
memory: what was finished is kept, and a try in vain takes nothing else. Every conversion takes an engine of 0 for an
invalid argument.

**Three places are different:**

- A function that has no error to return ends the process, with a line on stderr and status 1: `shabda_normalize`,
  `shabda_syllabify`, `shabda_ssml_parse`, the letter rules, the validators, and the constructors and builders.
- After a thread has started, the first engine of a language has varna build tables on the default heap, and
  `shabda_g2p_dictionary` has shabdakosh load there. Neither can pass a refusal on: the first crashes, the second ends the
  process. Make the engines before the threads.
- `shabda_speak` can crash as well, in svara, which renders the sound. A program that must not end converts with
  `shabda_convert_a` and renders by itself.
