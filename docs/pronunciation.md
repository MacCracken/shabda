# How often shabda says an English word right

`programs/pronounce.cyr` says every word of a list and compares it with the list. Run it before and after a change to
the English rules, the stress rules or the dictionary, and keep a change only when these numbers get better.

```sh
cyrius build programs/pronounce.cyr build/pronounce
./build/pronounce --rules --odd ../shabdakosh/data/cmudict-5k.txt        # the rules alone
./build/pronounce build/both.dict build/counts.txt                       # what a listener hears
```

## The scoring

A word can have several pronunciations in the list. The nearest one counts.

| Number | What it counts |
|---|---|
| exactly right | each phoneme is the one of the list, a schwa for `AH0` included |
| right without stress | the same, with `AH0` and `AH1` taken as one |
| phoneme error rate | insertions, deletions and substitutions, over the phonemes of the list ([the usual definition](https://arxiv.org/abs/2004.06338)) |
| words with a wrong sound | any difference but `AH0` for `IH0` or the reverse, which the CMU dictionary itself writes both ways |
| the same, by use | with a file of word counts: the share of running words, which is what a listener hears |

It compares sounds, not stress and not length.

**The held-out half.** The rules were tuned on the words at even positions of shabdakosh's list (the first word is at 0).
`--odd` takes the others. 3.4.0 of shabdakosh added its words at the end of the list and left the first 10,617 where they were.

## The results, 2026-12-30

**The rules alone** (`--rules`: the dictionary is empty):

| List | exactly right | without stress | phoneme error rate |
|---|---:|---:|---:|
| shabdakosh 3.3.0's, the held-out half (5,308 words) | 46.46 % | 47.04 % | 13.88 % |
| shabdakosh 3.4.0's, the held-out half (11,492 words) | 48.40 % | 49.06 % | 13.63 % |
| the CMU dictionary (126,052 words, many of them rare names) | 34.68 % | 35.24 % | 19.58 % |

The first row is the measurement that 3.1.3's CHANGELOG gives as 46.4 % and 13.9 %.

**With the dictionary**, by how often the words are used:

| | shabdakosh 3.3.0 | shabdakosh 3.4.0 |
|---|---:|---:|
| running words with a wrong sound | 7.36 % | **1.21 %** |
| the same, for words the dictionary lacks | 36.2 % | 39.6 % |

The words that are left are harder: they are mostly names ("Calhoun", "Dorian").

## The files

Neither is in the repository.

- **`both.dict`** is [the CMU dictionary](https://raw.githubusercontent.com/cmusphinx/cmudict/master/cmudict.dict)
  followed by shabdakosh's `data/cmudict-5k.txt`. Both are needed, because shabdakosh corrects some of the CMU
  dictionary's words. Against the CMU dictionary alone the last row but one reads 8.00 % and 1.91 %.
- **`counts.txt`** has a line `word count` for each word of 31 public-domain texts, 1.37 million running words. They are the
  ones that shabdakosh's [guide](https://github.com/MacCracken/shabdakosh/blob/main/docs/guides/growing-the-word-list.md)
  lists under *Only for measuring*, and had no part in choosing its words:

```sh
sed "s/[’‘]/'/g" texts/*.txt | tr 'A-Z' 'a-z' | grep -oE "[a-z]+('[a-z]+)*" \
    | sort | uniq -c | awk '{print $2, $1}' > build/counts.txt
```

Cut Project Gutenberg's header and licence off first. 1.7 % of the running words are in neither list and are not scored.
