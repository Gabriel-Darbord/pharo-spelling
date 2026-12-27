# Texts and Pharo code

## Check a text

```smalltalk
(dictionary mistakesIn: 'She recieved two mesages, see https://pharo.org') first
```

Each `SpellingMistake` has the word (`text`), its first and last place in the text
(`start`, `stop`), and `suggestions`, which are looked for only when you ask.

A word is a run of letters, digits, and the characters that the dictionary calls
word characters (`WORDCHARS`). An apostrophe belongs to a word only between two
letters. The typographic apostrophe `’` is taken like the simple one when the dictionary
has only the simple one.

These things are left out, because they are no language:

- code between backquotes, and blocks of code of Markdown;
- a piece with a sign that sentences do not have, such as `max_size`, `a->b` or
  `open()`;
- addresses of pages and persons, paths and names of files;
- numbers, and words with a digit;
- a word with a capital after a small letter, such as `fileName`;
- one letter again and again, such as `xxxx`.

An abbreviation is right with its dot when the dictionary has it so, such as `etc.`.

## Check Pharo code

```smalltalk
| checker |
checker := SpellingPharoChecker dictionary: dictionary.
checker findingsInCommentOf: OrderedCollection.
checker findingsInMethod: OrderedCollection >> #do:.
checker findingsInClass: OrderedCollection.
checker findingsInPackage: 'Kernel' asPackage
```

The checker reads

- the comments of classes and methods;
- the strings in methods. A string of one word that starts with a small letter is
  left out, because it is a key or other data most of the time;
- the names of classes, variables, arguments and methods. A name is cut into words:
  `selectedTextColour` is `selected`, `Text` and `Colour`. Parts of one or two
  letters and parts in capitals are left out. The name of a method is checked only
  in the class that has it first.

In comments the blocks of Microdown are left out, and so are lines that are
indented and have a sign of code.

### The words of the image

Pharo has words that are in no dictionary, such as `ast` or `tonel`. The checker
takes a word for right when it is the name of a class or a package, or when it is a
part of the names in at least five classes. So a mistake that five classes repeat is
taken for right too. `SpellingImageVocabulary` does this, and you can give the
checker another object with the same two messages, `includes:` and `includesPart:`.

### The window

```smalltalk
(SpellingFindingsPresenter on: (checker findingsInClass: MyClass) dictionary: dictionary) open
```

It shows the list. For a selected word it shows the line, and then the suggestions. For a
long word they can come some seconds later, and you can go on in the meantime.
`Replace` changes the comment or the method in the image, `Add word` tells the
dictionary that the word is right, and `Browse` opens the class or the method.

Nothing changes without a click on `Replace`. When somebody changed the code after
the check, nothing is replaced, and a message says so. A word inside a name is not
replaced: rename it with a refactoring of Pharo, which also changes its senders.

## How good it is

This is a check of all class comments of Pharo 14 with the American English
dictionary, made on 24 December 2026. It takes about three seconds, see
[Speed](speed.md). The checker reported 3,064 words, 1,703 of them different.
Fifty of the different words were drawn at random and sorted by hand.

**29 real mistakes:** `existiong`, `programatical`, `collapsion`, `qs` (as),
`Currenlty`, `ctheir`, `fusioned`, `renderization`, `unclasifies`,
`globalvariable`, `strngly`, `ths`, `readed`, `edito`, `convertation`, `userful`,
`ballon`, `Gilab`, `mechanizm`, `bluring`, `defintion`, `temporarirly`, `orerride`,
`explanaition`, `occured`, `choosed`, `intentended`, `subclases`, `hortizonal`.

**21 wrong alarms:**

- words of programmers that the dictionary does not have: `runnable`, `profilers`,
  `formatters`, `namespaces`, `prettyprinter`, `coords`, `unnarrowing`;
- abbreviations and names: `UCS`, `PDA`, `JS`, `UFFI`, `uffi`, `nb`;
- pieces of code and formulas that nothing marks as code: `Tp`, `cosd`, `yyyymmdd`,
  `ENOTFOUND`, `eeiiikkk`, `xlabel`, `listitem`;
- another spelling of a right word: `dependant`.

The words of programmers are the ones to put into a personal word list. British
spellings such as `colour` are reported with the American dictionary. Take `en_GB`
for a project that uses them.
