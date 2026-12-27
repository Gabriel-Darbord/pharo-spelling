# Conformance

The library is compared with Hunspell in two ways: with the test files of Hunspell,
and with the answers of its program for six real dictionaries. Both use the commit
[8c69de1](https://github.com/hunspell/hunspell/tree/8c69de14178133c8c6f0b57e28c1f34841337c14),
which comes after release 1.7.6. Where the two differ, the reason is in
[Differences from Hunspell](differences.md).

## The test files

| Files | What they hold | Lines | Differences |
| --- | --- | ---: | ---: |
| `.good`, `.wrong` | right and wrong words | 1,472 | 0 |
| `.sug` | suggestions, in their order | 174 | 4 |
| `.morph` | analyses, stems and forms | 235 | 0 |
| `.root` | stems | 1 | 0 |

The four lines are in `timelimit.sug`, where the program gives up after some time,
and in `utf8_nonbmp.sug`, where the program takes one letter for two. The files that
test the program itself are left out, and [their names](differences.md#not-in-the-library)
are listed.

To repeat it:

```sh
scripts/fetch-hunspell-tests.sh
```

Then load the group `Tests` and run `SpellingHunspellFilesTest`. It looks for the
files in the folder that the environment variable `HUNSPELL_TESTS` names, and
otherwise in `external/hunspell/tests`. CI does this on each version of Pharo.

## Six real dictionaries

For each dictionary, 20,000 words were given to the library and to the program. Half of
them are words of real text, from the texts of
[Universal Dependencies](https://universaldependencies.org) 2.15. The other half are
such words with one or two random mistakes: a letter is missing, added, changed, or
swapped with the next one. The dictionaries are those of LibreOffice, at the commit in
`scripts/fetch-dictionaries.sh`.

**Right or wrong: all answers are the same,** for the 120,000 words.

Real text has few long compound words. So words of the dictionary and of the text were
also joined at random, two or three together and some of them with a hyphen:

| Dictionary | Joined words | Differences |
| --- | ---: | ---: |
| German | 40,000 | 0 |
| Hungarian | 60,000 | 0 |

A sample of 5,984 Dutch words, made like the others, has no difference either.

Forbidden words have rules of their own in compound words. So more words were made from
the dictionaries:

| Words | Dictionaries | Words for each | Differences |
| --- | --- | ---: | ---: |
| Joined at random | Danish, Dutch, German, Hungarian, Swedish | 20,000 | 0 |
| Joined with a forbidden word | Danish, Dutch, German, Hungarian, Swedish | 12,000 | 0 |
| Joined with a form of a forbidden word | German, Hungarian, Swedish | 6,000 | 0 |

**Suggestions,** for the words that both refuse:

| Dictionary | Text | Refused | First the same | First five the same | All the same |
| --- | --- | ---: | ---: | ---: | ---: |
| English | English EWT | 11,399 | 11,271 (98.9 %) | 10,889 (95.5 %) | 10,726 (94.1 %) |
| French | French GSD | 12,472 | 12,032 (96.5 %) | 9,530 (76.4 %) | 9,387 (75.3 %) |
| German | German GSD | 12,364 | 12,113 (98.0 %) | 11,385 (92.1 %) | 11,227 (90.8 %) |
| Hungarian | Hungarian Szeged | 10,136 | 9,967 (98.3 %) | 9,554 (94.3 %) | 9,461 (93.3 %) |
| Italian | Italian ISDT | 11,196 | 10,975 (98.0 %) | 10,166 (90.8 %) | 9,879 (88.2 %) |
| Russian | Russian GSD | 11,695 | 11,491 (98.3 %) | 10,909 (93.3 %) | 10,771 (92.1 %) |

"The same" means the same words in the same order. When there are fewer than five,
all of them must be the same.

### Stems

From each sample 1,000 right words were drawn at random, and their stems were compared:

| Dictionary | The same | Other order | Only the program has more, and these are no words | Other differences |
| --- | ---: | ---: | ---: | ---: |
| English | 974 | 25 | 0 | 1 |
| French | 978 | 18 | 0 | 4 |
| German | 808 | 21 | 106 | 65 |
| Hungarian | 943 | 10 | 0 | 47 |
| Italian | 999 | 1 | 0 | 0 |
| Russian | 998 | 2 | 0 | 0 |

"No words" are stems such as `papier` for the German `Papier`: the dictionary refuses
them when they stand alone. Most of the other German differences are stems that the
program takes from an entry for the inside of compound words. The Hungarian ones are
derived words. [Differences from Hunspell](differences.md#stems-and-forms) explains
both.

### Why suggestions differ

| Dictionary | Other words on both sides | Other order | Only the library has more | Only the program has more |
| --- | ---: | ---: | ---: | ---: |
| English | 353 | 106 | 116 | 98 |
| French | 401 | 74 | 2,540 | 70 |
| German | 638 | 182 | 189 | 128 |
| Hungarian | 339 | 42 | 113 | 181 |
| Italian | 656 | 332 | 166 | 163 |
| Russian | 519 | 181 | 128 | 96 |

1. **Equal scores.** When no typing mistake explains a word, the 100 stems that share the
   most pieces with it are chosen, their forms are measured, and the best four or so are
   suggested. Many words get the same score. The manual does not say which of them stay
   and which come first. The program seems to take them in the order of its own table,
   and the library sorts them by their letters. The differing words were measured again:
   for English all of them, and for the others a sample of 100 to 330. An equal score
   explains 96 % of the differences in English, 96 % in Russian, 98 % in Italian, 93 % in
   German and 72 % in Hungarian. In French it is 96 % of those that the next point
   does not explain.
2. **Time.** The program stops a long search and answers what it has. In French, for 2,508
   of the 3,085 words that differ, its list is the start of the list of the library.
   The French dictionary has 25 `MAP` lines, which ask for many tries. For
   `Hanna-Barbera` the program suggests nothing. When these lines are taken out of the
   dictionary, it suggests ten words. Long Hungarian compound words also need more time
   than the program has. In the Dutch sample the program suggests nothing for 211 of the
   3,938 refused words, most of them long compound words, and the library has suggestions
   for them. The first suggestion is the same for 94.3 % of the Dutch words.
3. **Few other cases:** words with an inner capital, words of two letters with an accent,
   and words that end in two dots. [Differences from Hunspell](differences.md#suggestions)
   describes them. A small rest, about 3 % of the differences and more in
   Hungarian, has no known reason.

### German

The dictionary `de_DE_frami` is written in ISO 8859-1. When the program works with
UTF-8 text, it converts each word to this encoding first, and a letter that the
encoding does not have, as in `Łęg`, gets lost. The program then judges another word.
So a copy of this dictionary in UTF-8 was used for the comparison. With the original
files, 44 of the 20,000 words get another answer, and all of them have such a letter.

### Repeat it

Load the group `Conformance`. Build the program from the commit above, and get the
dictionaries with the script. Then:

```smalltalk
| words answers comparison |
words := (SpellingWordSample seed: 83)
	readTreebank: 'en_ewt-ud-train.conllu';
	readTreebank: 'en_ewt-ud-test.conllu';
	sampleOfSize: 20000.
answers := (SpellingHunspellProgram file: 'hunspell/src/tools/hunspell')
	answersFor: words
	with: 'external/dictionaries/en_US.aff'.
comparison := SpellingComparison with:
	(SpellingDictionary fromFile: 'external/dictionaries/en_US.aff').
comparison compareAll: words with: answers.
comparison report
```

`comparison differences` holds each word with other suggestions, and
`comparison verdicts` each word with another answer. `stemsFor:with:` asks the program
for stems, to compare them with those of `stemsOf:`. The first two steps take seconds.
The suggestions take minutes: about 4 for English, 20 to 30 for Hungarian and German, and 50 for
French.

## Do the checks find a mistake?

A fault was put into each part of the library on purpose, and the tests were run:

| Part | Fault | Tests that fail |
| --- | --- | --- |
| Read a dictionary | only the first of several number flags is read | 2 tests, and `testWords` with the files of Hunspell |
| Check a word | the condition of an affix is always true | 4 tests, and `testWords` and `testSuggestions` with the files of Hunspell |
| Suggest | a missing letter is not tried | 4 tests, and `testSuggestions` with the files of Hunspell |
| Stems and forms | the fields of derivation are left out | `testFormsLike`, and `testAnalyses` with the files of Hunspell |
