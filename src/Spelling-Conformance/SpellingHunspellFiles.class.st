"
I check the library with the files in the folder `tests` of Hunspell. Each dictionary there has a file for each thing it tests:

- `.good` and `.wrong` hold right and wrong words;
- `.sug` holds the suggestions for the wrong words;
- `.morph` holds the analyses, the stems and the forms of the right words;
- `.root` holds the stems of the right words that have an affix.

```smalltalk
| files |
files := SpellingHunspellFiles in: 'hunspell/tests'.
files wordDifferences.
files suggestionDifferences.
files analysisDifferences.
files rootDifferences
```

Each of these messages answers a line of text for each difference, and `lineCount` then says how many lines were compared. The script `scripts/fetch-hunspell-tests.sh` gets the folder.
"
Class {
	#name : 'SpellingHunspellFiles',
	#superclass : 'Object',
	#instVars : [
		'folder',
		'lineCount'
	],
	#category : 'Spelling-Conformance',
	#package : 'Spelling-Conformance'
}

{ #category : 'instance creation' }
SpellingHunspellFiles class >> in: aFileReference [

	^ self new
		  setFolder: aFileReference asFileReference;
		  yourself
]

{ #category : 'comparing' }
SpellingHunspellFiles >> analysisDifferences [
	"The spaces between the fields are not compared: Hunspell writes one or two of them."

	lineCount := 0.
	^ self differencesIn: 'morph' from: 'good' with: [ :dictionary :line | self analysisOf: line substrings by: dictionary ]
]

{ #category : 'private' }
SpellingHunspellFiles >> analysisOf: words by: aDictionary [
	"Answer the lines of the program `analyze` for one word, or for a word and a model of its form."

	| word |
	word := words first.
	words size > 1 ifTrue: [
			^ (aDictionary formsOf: word like: words second) collect: [ :form |
					  'generate({1}, {2}) = {3}' format: {
							  word.
							  words second.
							  form } ] ].
	^ { ('> ' , word) } , ((aDictionary analysesOf: word) collect: [ :each |
			   'analyze({1}) = {2}' format: {
					   word.
					   each description } ]) , ((aDictionary stemsOf: word) collect: [ :each |
			   'stem({1}) = {2}' format: {
					   word.
					   each } ])
]

{ #category : 'accessing' }
SpellingHunspellFiles >> dictionaryOf: aFileReference [

	^ SpellingDictionary fromFile: aFileReference withoutExtension , 'aff'
]

{ #category : 'private' }
SpellingHunspellFiles >> differencesIn: anExtension from: anotherExtension with: aBlock [
	"Evaluate aBlock with a dictionary and each line of its file of the second kind. Compare the lines it answers with those of the file of the first kind."

	| differences |
	differences := OrderedCollection new.
	(self filesOf: anExtension) do: [ :file |
			| dictionary expected answered |
			dictionary := self dictionaryOf: file.
			expected := self linesOf: file.
			answered := (self linesOf: file withoutExtension , anotherExtension) flatCollect: [ :line |
				            aBlock value: dictionary value: line ].
			lineCount := lineCount + expected size.
			1 to: (expected size max: answered size) do: [ :index |
					| theirs ours |
					theirs := expected at: index ifAbsent: [ 'nothing' ].
					ours := answered at: index ifAbsent: [ 'nothing' ].
					theirs = ours ifFalse: [
							differences add: ('{1}: {2} instead of {3}' format: {
										 file basename.
										 ours.
										 theirs }) ] ] ].
	^ differences
]

{ #category : 'accessing' }
SpellingHunspellFiles >> filesOf: anExtension [

	^ (folder files select: [ :each | each extension = anExtension ]) sorted: [ :a :b | a basename < b basename ]
]

{ #category : 'accessing' }
SpellingHunspellFiles >> lineCount [
	"Answer how many lines the last comparison looked at."

	^ lineCount
]

{ #category : 'private' }
SpellingHunspellFiles >> linesOf: aFileReference [
	"Answer the lines that are not empty, with single spaces in them. Most files are in UTF-8, the others in ISO 8859-1."

	| bytes text |
	bytes := aFileReference binaryReadStreamDo: [ :stream | stream upToEnd ].
	text := [ bytes utf8Decoded ]
		        on: ZnCharacterEncodingError
		        do: [ bytes asString ].
	^ (text lines collect: [ :each | String space join: each substrings ]) reject: [ :each | each isEmpty ]
]

{ #category : 'comparing' }
SpellingHunspellFiles >> rootDifferences [
	"The files `.root` have no line for a word without an affix."

	lineCount := 0.
	^ self differencesIn: 'root' from: 'good' with: [ :dictionary :word |
			  | analysis |
			  analysis := (dictionary analysesOf: word) first.
			  analysis derivation isAffixed
				  ifTrue: [ { analysis stem } ]
				  ifFalse: [ #(  ) ] ]
]

{ #category : 'initialization' }
SpellingHunspellFiles >> setFolder: aFileReference [

	folder := aFileReference.
	lineCount := 0
]

{ #category : 'comparing' }
SpellingHunspellFiles >> suggestionDifferences [
	"The files `.sug` have no line for a word without suggestions."

	lineCount := 0.
	^ self differencesIn: 'sug' from: 'wrong' with: [ :dictionary :word |
		  (dictionary suggestionsFor: word) ifEmpty: [ #(  ) ] ifNotEmpty: [ :suggestions | { (', ' join: suggestions) } ] ]
]

{ #category : 'comparing' }
SpellingHunspellFiles >> wordDifferences [
	"Answer the lines of `.good` that the library refuses, and those of `.wrong` that it accepts. A line of two words is right when both are."

	lineCount := 0.
	^ (self wordsOf: 'good' thatAre: false) , (self wordsOf: 'wrong' thatAre: true)
]

{ #category : 'private' }
SpellingHunspellFiles >> wordsOf: anExtension thatAre: aBoolean [

	| words |
	words := OrderedCollection new.
	(self filesOf: anExtension) do: [ :file |
			| dictionary |
			dictionary := self dictionaryOf: file.
			(self linesOf: file) do: [ :line |
					lineCount := lineCount + 1.
					((dictionary accepts: line) or: [ line substrings allSatisfy: [ :word | dictionary accepts: word ] ]) = aBoolean ifTrue: [
							words add: ('{1}: {2}' format: {
										 file basename.
										 line }) ] ] ].
	^ words
]
