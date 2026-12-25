# Differences from Hunspell

The library is compared with Hunspell at the commit
[8c69de1](https://github.com/hunspell/hunspell/tree/8c69de14178133c8c6f0b57e28c1f34841337c14),
which comes after release 1.7.6. [Conformance](conformance.md) has the results.

The rules come from the manual,
[hunspell(5)](https://github.com/hunspell/hunspell/blob/8c69de14178133c8c6f0b57e28c1f34841337c14/man/hunspell.5).
Where it is silent, they come from questions to the program. Where the program does
something else than the manual says, the library follows the manual. These cases are
below, with the sentence of the manual. They are rare: they were found with small
random dictionaries, and in 120,000 words of real dictionaries no answer about right or
wrong differed.

## Which words are right

- **Letter case after an apostrophe.** With `dell'Emilia` and the flag `KEEPCASE`, the
  program accepts `DELL'EMILIA`. The library refuses it. Manual: "Forbid uppercased
  and capitalized forms of words flagged with KEEPCASE."
- **Optional parts of `COMPOUNDRULE`.** When a word is twice in the dictionary with
  different flags, the program sometimes misses a way through a rule that has an
  optional part. The library tries all ways. Manual: "A flag followed by `?' matches
  0 or 1 words flagged with this compound flag."
- **Syllables.** The program counts syllables in full only for Hungarian. The library
  counts them for each language with `COMPOUNDSYLLABLE`. Manual: "The first parameter
  is the maximum syllable count permitted in a compound when the number of words in
  the compound exceeds COMPOUNDWORDMAX."
- **Conditions of prefixes** that are longer than the word and end with a class such
  as `[^a]`: the program can accept such a word. For the library each part of the
  condition needs a letter.
- **A dot in the text of an affix** stands for any character in the program in some
  places. For the library it is a dot.
- **`ICONV` with the pattern `_` alone** has no meaning in the manual, and the library
  ignores it.
- **`CHECKCOMPOUNDPATTERN` with a replacement** that looks like the characters around
  it: the two do not always find the same parts of the compound.
- **A wrong line** of an affix file is left out and remembered in `problems`. The
  program reads some of them in part.

## Suggestions

- **Words that must not be suggested.** The program can suggest a word with the flag
  `SUBSTANDARD`, or a forbidden one, when it is the first that it finds. The library
  never does. Manual: "The SUBSTANDARD flag marks affix rules and dictionary words
  (allomorphs) that are not used in morphological generation, and root words to be
  removed from suggestions."
- **Time.** The program stops a search that takes long, and then it suggests less or
  nothing. The manual has no such limit. The library has none that depends on the
  clock, so the same question always has the same answer. This is the most frequent
  difference in French, whose dictionary has many `MAP` lines. It is also the reason
  for `timelimit.sug` in the test files.
- **Order of equal words.** When two similar words have the same score, the manual
  does not say which one comes first, nor which one is left out when there are too
  many. The library sorts them by their letters.
- **Letters outside of the Basic Multilingual Plane,** such as an emoji or a Gothic
  letter, count as two letters for the program and as one for the library. This is
  the reason for `utf8_nonbmp.sug`. Manual, on `TRY`: "replacing each letter in turn
  with each character listed in TRY".
- **The last dot.** The program `hunspell` writes the dot after a word to the end of
  each suggestion. The library does this only when the dictionary asks for it.
  Manual, on `SUGSWITHDOTS`: "Add dot(s) to suggestions, if input word terminates in
  dot(s)."
- **`PHONE` and `ph:`** agree in the test files. In random dictionaries some words
  still differ when several rules match at the same place.
- **Words of two letters.** The library does not cut a word of two letters into two words,
  and neither does the program for `ya`. For `yó` it suggests `y ó`, because it counts
  the two bytes of `ó` in UTF-8. The manual has no such rule.
- **Words with an inner capital.** For words such as `aNt` the program can stop at 14
  suggestions, where the library gives 15.
- **Compound words.** When `MAXCPDSUGS` ends the search, the two can have kept other
  words. Manual: "The number of suggested compound words from the same
  1-character-distance type may exceed this."

## Stems and forms

- **Forms without data.** The program generates no form when the model has no
  morphological field. The library then answers the form with the same affix.
- **Prefixes of the model.** For a model with a described prefix, the library answers
  a form with this prefix. The program leaves the prefix out.
- **Words with two entries.** For `drinkable` like `drinks` the program also answers
  `drinks`, because an entry of a noun has the same stem. The library answers
  `drinkables` only.
- **Flags of affixes without a description.** The program leaves out `fl:` of a prefix
  before two suffixes. The library always writes it.
- **Compound words.** For the last part with affixes the library lists the first
  explanation, and the program sometimes several.

## Not in the library

The library is no program for the command line. These files in the folder `tests` of
Hunspell test the program or its other tools, and they are not part of the
comparison:

- the scripts `*.test`, which call `hunspell`, `analyze`, `hzip` and `hunzip` with
  options, wrong files, or documents: `compound_wnum_overflow`, `first-field`,
  `gh-hunzip-overflow`, `gh100`, `gh1018`, `gh1032`, `gh1044`, `gh1055`, `gh1058`,
  `gh1086`, `gh1095`, `gh1116`, `gh1155`, `gh1174`, `gh211`, `gh220`, `gh303`, `gh489`,
  `gh616`, `gh646`, `gh686`, `gh688`, `gh910`, `hzip-boundary`, `hzip-empty-key`,
  `hzip-short`, `iconvdash`, `latexparser`, `ofz51432`, `ofz5627151457255424`,
  `privdic-home`, `u3stdin`, `url-markup`;
- the files `*.trace`, which hold the output of the option `--trace`;
- the folder `suggestiontest`, which measures the suggestions with a list of
  Wikipedia and has no expected answers.

`oconv2.test` and `utf8_nonbmp.test` only choose options for the program. Their words
are part of the comparison.
