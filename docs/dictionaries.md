# Dictionaries

A dictionary has two files with the same name. The affix file, such as
`en_US.aff`, holds the rules. The word file, such as `en_US.dic`, holds the words.
Give the name of the first one, and the second one is found beside it:

```smalltalk
dictionary := SpellingDictionary fromFile: 'en_US.aff'
```

When the two files have different names or folders, use
`SpellingDictionary affixFile: ... wordFile: ...`.

## Where to get one

[LibreOffice/dictionaries](https://github.com/LibreOffice/dictionaries) has the
dictionaries of LibreOffice for many languages. The script of this repository gets
them from there, at a fixed commit:

```sh
scripts/fetch-dictionaries.sh en/en_US pl_PL/pl_PL
```

The names are the paths of the files in that repository, without `.aff` and `.dic`.
The script writes into `external/dictionaries`, which Git ignores. You can also
download the two files with a browser.

A dictionary is often on your computer already. Many Linux systems have them in
`/usr/share/hunspell`. LibreOffice has them in its folder of extensions.

## Licences

Each dictionary has the licence that its authors chose. Read the README file that
stands beside it before you give it to other people, for example in a program. To
read a dictionary from a file does not change the licence of your own code.

These are the licences of the six dictionaries that this library is compared with,
as their README files name them:

| Language | File | Licence |
| --- | --- | --- |
| English (United States) | `en/en_US` | free, with the notices of SCOWL and its sources |
| French | `fr_FR/dictionaries/fr` | MPL 2.0 |
| German | `de/de_DE_frami` | GPL 2 or 3 |
| Hungarian | `hu_HU/hu_HU` | MPL 2.0 or LGPL 3 or later |
| Italian | `it_IT/it_IT` | GPL 3 |
| Russian | `ru_RU/ru_RU` | a licence like BSD |

## Mistakes in a dictionary

A dictionary can have a wrong line. The library leaves out this line, reads the
rest, and remembers the problem with its file and line:

```smalltalk
dictionary problems first printString. "my.aff:12: The option FOO is not known."
```

When a file cannot be read at all, for example because its encoding is not known,
the library signals `SpellingFormatError`. Its message names the file and the line
too.

## Encodings

`SET` in the affix file names the encoding, and both files are read with it. The
library knows UTF-8 and the encodings of one byte that Pharo knows, and
`ISCII-DEVANAGARI`. Inside of Pharo all words are ordinary strings, so nothing else
has to know the encoding.
