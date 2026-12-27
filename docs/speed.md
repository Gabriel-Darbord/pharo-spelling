# Speed

The numbers are from Pharo 14 on a laptop with an ARM processor, in December 2026.
Each time is the best of three runs. The words are the 20,000 words of each language
that [Conformance](conformance.md) describes: half of them are right, and half have a
random mistake.

## The library today

| Dictionary | Load | Memory | Words per second |
| --- | ---: | ---: | ---: |
| English | 0.24 s | 3.0 MB | 54,000 |
| French | 0.63 s | 7.0 MB | 37,000 |
| German | 3.54 s | 18.8 MB | 5,200 |
| Hungarian | 1.36 s | 16.1 MB | 5,500 |
| Italian | 0.87 s | 7.4 MB | 102,000 |
| Russian | 1.60 s | 9.2 MB | 114,000 |

German and Hungarian are slower because a wrong word is also tried as a compound
word in all possible parts.

All class comments of Pharo 14, about 2.5 million characters in 10,000 comments, are
checked in about three seconds. All code of the image, with its strings and names,
takes about half a minute.

### Suggestions

Suggestions take much longer than a check: some hundredths of a second for a word
in English, and more for a dictionary with many forms. They take longest for long words
where the language has compound words. For this table, right words were joined at random,
cut to a length, and one letter was made wrong. The time is the median of six words:

| Dictionary | 20 letters | 40 letters | 60 letters | 100 letters |
| --- | ---: | ---: | ---: | ---: |
| English | 0.04 s | 0.09 s | 0.15 s | 0.22 s |
| German | 0.16 s | 0.25 s | 0.36 s | 0.55 s |
| Hungarian | 0.52 s | 1.6 s | 2.3 s | 2.6 s |
| Dutch | 0.40 s | 0.83 s | 1.7 s | 3.6 s |

A real word can take longer than these: `Rechtsschutzversicherungsgesellschafften` takes
1.0 s in German. The slowest word of all these took 3.8 s.

A word of more than 100 characters gets no suggestions, because each letter more takes
more time. A check has no such limit: a word of 3,000 letters takes less than 0.03 s.

So a list of mistakes looks for suggestions only when you ask. The window for Pharo code
looks for them in the background, and you can go on while it does.

## Three designs

Three ways to hold the words were built and measured.

| Design | Dictionary | Load | Memory | Words per second |
| --- | --- | ---: | ---: | ---: |
| 1. Table of stems | English | 0.17 s | 5.1 MB | 50,000 |
| | French | 0.43 s | 11.1 MB | 18,000 |
| | Hungarian | 1.18 s | 19.3 MB | 3,300 |
| 2. Compact trie of stems | English | 0.24 s | 3.0 MB | 54,000 |
| | French | 0.63 s | 7.0 MB | 37,000 |
| | Hungarian | 1.36 s | 16.1 MB | 5,500 |
| 3. All forms written out | English | 7.2 s | 13.8 MB | 50,000 |
| | French | 13.9 s | 327.6 MB | 35,000 |
| | Hungarian | not possible | | |

1. **A table of stems.** The affixes are tried when a word is asked. This is simple,
   and it loads fastest.
2. **A compact trie of stems.** Words with the same start share it. The trie is held
   in arrays of numbers, not in an object for each letter. It also tells how much of
   the start of a word is the start of any stem, so most affixes are dropped before a
   stem is looked up.
3. **All forms.** Each word with each of its affixes is written out in advance, and a
   check is one lookup. English has 124,506 forms and French 3,064,069. Hungarian has
   about 300,000,000,000, estimated from a sample of 60 words, so no memory holds
   them. A form also has to keep its stem and flags, for compound words, letter case
   and analyses.

The library has the second design. It needs the least memory and is the fastest one,
and it works for each language. It loads a little slower than the first one.

## Measure again

`scripts/fetch-dictionaries.sh` gets the dictionaries. Load the group `Conformance`,
and give `SpellingBenchmark` a dictionary and a list of words:

```smalltalk
(SpellingBenchmark file: 'external/dictionaries/en_US.aff' words: words) report
```

Before you measure, collect the garbage of the image a few times. After other heavy
work the same check can take ten times longer.
