# Words

The examples use the American English dictionary of
[Dictionaries](dictionaries.md).

```smalltalk
dictionary := SpellingDictionary fromFile: 'external/dictionaries/en_US.aff'
```

## Check

`accepts:` answers whether a word is right.

```smalltalk
dictionary accepts: 'unhappier'. "true"
dictionary accepts: 'LONDON'. "true"
dictionary accepts: 'london'. "false"
```

The dictionary decides about affixes, letter case, compound words, break points such
as the hyphen, and characters that it converts or ignores. A word can have all of
them at the same time.

`accepts:` takes one word. For a text use `mistakesIn:`, see
[Texts and Pharo code](texts.md).

## Suggest

`suggestionsFor:` answers right words for a wrong one, the best one first, and
nothing for a right word.

```smalltalk
dictionary suggestionsFor: 'recieved'.
	"#('received' 'relieved' 'reprieved' 'retrieved' 'revved')"
```

The suggestions come in this order:

1. The word in other letter case, and the replacements that the dictionary lists
   (`REP`) or gives for one word (`ph:`).
2. Letters that the dictionary calls similar (`MAP`).
3. Typing mistakes: letters that changed places, a key beside the right one, one
   letter too many, too few or wrong.
4. The word as two words.
5. Only when these find nothing good: words that share many short pieces with the
   wrong word (n-grams), and words that sound like it, when the dictionary has
   `PHONE` rules.

The first question for suggestions of the last kind takes longer, because the
library builds an index of the words then.

A word of more than 100 characters gets no suggestions. [Speed](speed.md#suggestions)
says how long they take.

## Stems and forms

`stemsOf:` answers the stems of a word. `analysesOf:` says how the dictionary
explains the word: a word can have several analyses, and a dictionary with
morphological data says more than one without.

```smalltalk
dictionary stemsOf: 'walked'. "#('walk')"
(dictionary analysesOf: 'walked') first description. "'st:walk fl:D'"
```

`fl:D` says that the affix has the flag `D` and no description. The class comment
of `SpellingAnalysis` explains the fields.

The stems of the word as it is written come first, and then those of the word in
small letters. A compound word can have several stems, one for each way to cut it.

`formsOf:like:` answers the forms of a word that are built as a model.
`formsOf:` answers all forms.

```smalltalk
dictionary formsOf: 'walk' like: 'talked'. "#('walked')"
dictionary formsOf: 'walk'.
	"#('walk' 'walked' 'walking' 'walk''s' 'walker' 'walks' 'walkers')"
```

In a language such as Hungarian one word can have millions of forms. Take them one
after another with `formsOf:do:`, and leave the block when you have enough.

## Personal words

You can add words to a dictionary, or forbid some.

```smalltalk
dictionary add: 'Pharo'.
dictionary add: 'blog' like: 'dog'. "blogs is right too"
dictionary forbid: 'wether'.
dictionary remove: 'Pharo'
```

These words are in the image only. To keep them in a file, name it:

```smalltalk
dictionary usePersonalFile: 'my-words.txt'
```

The words of the file are taken, and each later change is written to it. The file
has the format of the personal dictionary of the program `hunspell`, so both can
use the same file. Only words with a `/`, or with a `*` at their start, are
different: the library writes a `\` before these signs, and the program does not know it.
The class comment of `SpellingPersonalFile` describes the format.
