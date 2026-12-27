# Differences from Hunspell

The library is compared with Hunspell at the commit
[8c69de1](https://github.com/hunspell/hunspell/tree/8c69de14178133c8c6f0b57e28c1f34841337c14),
which comes after release 1.7.6. [Conformance](conformance.md) has the results.

The rules come from the manual,
[hunspell(5)](https://github.com/hunspell/hunspell/blob/8c69de14178133c8c6f0b57e28c1f34841337c14/man/hunspell.5).
Where it is silent, they come from questions to the program. Where the program does
something else than the manual says, the library follows the manual. These cases are
below, with the sentence of the manual. Most of them were found with small random
dictionaries. In 120,000 words of real text no answer about right or wrong differed.
In 100,000 Hungarian and German words that were joined at random, none differed either.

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
  program reads some of them in part. An empty group in a `MAP` line, as in `MAP a()`,
  is such a mistake too.
- **The typographic apostrophe `’`.** Some dictionaries have only the simple `'` and no
  `ICONV` line for the other one, such as the Italian one. The program `hunspell` then
  accepts `l’acqua` like `l'acqua`, and the library does the same, also for stems. The
  manual says nothing about it. When both signs are in the dictionary, each word needs
  its own sign. Suggestions are looked for with the sign as it is written. A word that is
  forbidden with `’` is wrong for the library. The program still accepts it when the
  dictionary has the word with `'`.
- **`IGNORE` and capitals.** When an entry has a capital letter and also a character of
  `IGNORE`, the two can disagree about the forms of this entry in capitals. This was seen
  only in random dictionaries, where `IGNORE` has letters such as `aeiou`.
- **Very long words.** The program refuses each word of 300 bytes or more, and with a
  dictionary of one byte for each letter, each word of 100 or more. The library has no
  such limit.

### Rules that are not in the manual

The manual says little about some compound words. For these the library follows the
program. The rules come from experiments, and the samples in
[Conformance](conformance.md#six-real-dictionaries) check them:

- **Compound words of Hungarian.** The manual only names the options that are for
  Hungarian. It does not say how a compound word with a hyphen is cut, nor which first
  parts may stand before the hyphen.
- **Forbidden words in a compound word.** When the last part is a forbidden word, the
  compound word is wrong, even when this part can be cut into smaller words. A forbidden
  word at the start does not have this effect, unless it has an affix. In Hungarian a
  forbidden word can be right before a hyphen, as in `hidegvíz-csap`.

In small random dictionaries for compound words, 20 of about 843,000 words still get
another answer. In these dictionaries an affix has the flag of `COMPOUNDFORBIDFLAG`, or
is there twice.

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
- **Long words.** For a word of more than 100 characters the library suggests nothing,
  because the search would take long. It also ends the search for similar letters
  (`MAP`) after 1,000 tries that were looked up as compound words.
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

## Personal words

- **Signs of the file.** When the program adds a word with a slash, such as `and/or`, to
  the personal file, it writes it as it is. It then reads it as the word `and` with the
  affixes of `or`. The library writes `and\/or`, and reads the same word again. The
  program takes this backslash as a letter. The manual says nothing about it. It is the
  same for a `*` at the start of a word.

## Stems and forms

The stems of real dictionaries differ more often than right and wrong, see
[Conformance](conformance.md#stems). The manual says what the fields of an analysis
mean, but not in which order the analyses come, nor which entries can take part. These
are the reasons for most of the differences:

- **Order.** For a word with a capital the library names the stems of the word as it is
  written first, and then those of the word in small letters. The program does it the
  other way round. For `Dawn` the library answers `Dawn` and `dawn`, the program `dawn`
  and `Dawn`.
- **Entries that cannot make the word right.** The program also names stems that explain
  the word only in another letter case, or only inside a compound word. For the German
  `Papier` it adds `papier`, which is no word. The library names only the entries that
  can make the word right.
- **Derived words of Hungarian.** The program looks for the stem of a derived word among
  the forms that it can make. So it adds other forms of the same word, such as `mehetett`
  for `ment`, and it finds no stem for `szolgáltatási`. The library takes the word with
  its derivational suffix as the stem, so the stem of `szolgáltatási` is
  `szolgáltatási`.
- **Ways to cut a compound word.** The library lists all of them, up to a limit. The
  program leaves some out. For the German `Hybridfahrzeugen` the library also answers
  `Hybridfahr`.
- **`ONLYINCOMPOUND` in the last part.** When the last part of a compound word has an
  affix, and its entry or its prefix has this flag, the program can accept the word and
  still give no analysis. The library gives one.
- **Forms without data.** The program generates no form when the model has no
  morphological field. The library then answers the form with the same affix.
- **Prefixes of the model.** For a model with a described prefix, the library answers
  a form with this prefix. The program leaves the prefix out.
- **Words with two entries.** For `drinkable` like `drinks` the program also answers
  `drinks`, because an entry of a noun has the same stem. The library answers
  `drinkables` only.
- **Flags of affixes without a description.** The program leaves out `fl:` of a prefix
  before two suffixes. The library always writes it.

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
