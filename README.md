# Spelling

[![Pharo](https://img.shields.io/badge/Pharo-13--15-%23aac9ff.svg)](https://github.com/pharo-project/pharo)
[![CI](https://github.com/Gabriel-Darbord/pharo-spelling/actions/workflows/ci.yml/badge.svg?branch=main&event=push)](https://github.com/Gabriel-Darbord/pharo-spelling/actions/workflows/ci.yml?query=branch%3Amain+event%3Apush)

Spelling checks the words of a text in Pharo. It reads the dictionaries of
[Hunspell](https://hunspell.github.io), which LibreOffice and Firefox use and
which exist for most written languages. It is written in Pharo only and needs no
native library.

It can

- say whether a word is right, with all its affixes and as a compound word;
- suggest right words for a wrong one;
- find the stem of a word, and its other forms;
- find the wrong words of a text, and leave out addresses, code and numbers;
- check Pharo code: comments, strings, and the words inside names.

## Install

```smalltalk
Metacello new
	baseline: 'Spelling';
	repository: 'github://Gabriel-Darbord/pharo-spelling:main/src';
	load
```

This loads the library, the checker for Pharo code and its window. Load the group
`Core` when you need only words and texts: it depends on nothing outside of Pharo.

## Use

No dictionary comes with the library, because each one has its own licence. This
command gets the American English one into `external/dictionaries`:

```sh
scripts/fetch-dictionaries.sh en/en_US
```

[Dictionaries](docs/dictionaries.md) says where to find the others. Then:

```smalltalk
| dictionary |
dictionary := SpellingDictionary fromFile: 'external/dictionaries/en_US.aff'.

dictionary accepts: 'colors'. "true"
dictionary accepts: 'colours'. "false"
dictionary suggestionsFor: 'recieved'. "#('received' 'relieved' 'reprieved' 'retrieved' 'revved')"
dictionary stemsOf: 'walked'. "#('walk')"
dictionary formsOf: 'walk' like: 'talked'. "#('walked')"

(dictionary mistakesIn: 'She recieved two mesages, see https://pharo.org')
	collect: [ :each | each text -> each start ]. "{ 'recieved'->5. 'mesages'->18 }"
```

To check a package of the image, and to see the wrong words in a window:

```smalltalk
| checker |
checker := SpellingPharoChecker dictionary: dictionary.
(SpellingFindingsPresenter
	on: (checker findingsInPackage: 'Kernel' asPackage)
	dictionary: dictionary) open
```

The window changes code only when you click `Replace`.

## What it does not do

- It does not check grammar.
- It does not guess the language of a text. One dictionary reads one language.
- It does not read dictionaries that are compressed with `hzip`, and it reads no
  file formats such as HTML or OpenDocument.
- It answers like Hunspell with few exceptions.
  [Differences from Hunspell](docs/differences.md) names them.

## Documentation

- [Dictionaries](docs/dictionaries.md): where to get one, and its licence.
- [Words](docs/words.md): check, suggest, stems, forms, and a personal word list.
- [Texts and Pharo code](docs/texts.md): what is checked, what is left out, and
  how good the result is.
- [Differences from Hunspell](docs/differences.md)
- [Conformance](docs/conformance.md): how the library is compared with Hunspell,
  and the results.
- [Speed](docs/speed.md): load time, memory and words per second, and the three
  designs that were tried.
- [Changelog](CHANGELOG.md)

## Licence

The library has the [MIT licence](LICENSE). It is written from the manual of
Hunspell, from its test files, and from what the program answers, not from its
source code. The test files and the dictionaries keep their own licences and are
not in this repository.
