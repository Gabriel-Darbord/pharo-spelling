"
I am the dictionary of a language, read from the two files of a Hunspell dictionary: the affix file (`.aff`) and the word file (`.dic`).

```smalltalk
| dictionary |
dictionary := SpellingDictionary
	affixText: 'SFX S Y 1
SFX S 0 s .'
	wordText: '2
cat/S
dog'.
dictionary accepts: 'cats'. ""true""
dictionary accepts: 'dogs'. ""false""
```

`SpellingDictionary class >> #fromFile:` reads the files from a disk. `problems` answers what was wrong in them.
"
Class {
	#name : 'SpellingDictionary',
	#superclass : 'Object',
	#instVars : [
		'rules',
		'words',
		'format',
		'problems',
		'checker',
		'suggester',
		'analyzer',
		'inflector'
	],
	#category : 'Spelling-Core-Model',
	#package : 'Spelling-Core',
	#tag : 'Model'
}

{ #category : 'instance creation' }
SpellingDictionary class >> affixFile: aFileReference wordFile: anotherFileReference [

	^ self new
		  readAffixes: (aFileReference binaryReadStreamDo: [ :stream | stream upToEnd ]) named: aFileReference basename;
		  readWords: (anotherFileReference binaryReadStreamDo: [ :stream | stream upToEnd ]) named: anotherFileReference basename;
		  yourself
]

{ #category : 'instance creation' }
SpellingDictionary class >> affixText: aString wordText: anotherString [
	"Answer the dictionary written in two texts. They need no `SET`."

	^ self new
		  readAffixes: aString utf8Encoded named: 'affixes';
		  readWords: anotherString utf8Encoded named: 'words';
		  yourself
]

{ #category : 'instance creation' }
SpellingDictionary class >> fromFile: aFileReference [
	"Answer the dictionary of an affix file, such as `en_US.aff`. The word file stands next to it, with the extension `dic`."

	| file |
	file := aFileReference asFileReference.
	^ self affixFile: file wordFile: file withoutExtension , 'dic'
]

{ #category : 'checking' }
SpellingDictionary >> accepts: aString [
	"Answer whether aString is a right word."

	^ self checker accepts: aString
]

{ #category : 'analysing' }
SpellingDictionary >> analysesOf: aString [
	"Answer how the dictionary explains aString, as a collection of SpellingAnalysis. A wrong word has none."

	^ self analyzer analysesOf: aString
]

{ #category : 'private' }
SpellingDictionary >> analyzer [

	^ analyzer ifNil: [
			  analyzer := SpellingAnalyzer
				              rules: rules
				              words: words
				              checker: self checker
				              notation: format notation ]
]

{ #category : 'private' }
SpellingDictionary >> checker [

	^ checker ifNil: [ checker := SpellingChecker rules: rules words: words ]
]

{ #category : 'analysing' }
SpellingDictionary >> formsOf: aString [
	"Answer all words that the dictionary makes of the stems of aString. In some languages these are millions: then use #formsOf:do: or #formsOf:like:."

	^ self inflector formsOf: aString
]

{ #category : 'analysing' }
SpellingDictionary >> formsOf: aString do: aBlock [
	"Evaluate aBlock with each word that the dictionary makes of the stems of aString. The same word can come more than once."

	self inflector formsOf: aString do: aBlock
]

{ #category : 'analysing' }
SpellingDictionary >> formsOf: aString like: anotherString [
	"Answer the forms of aString that are made as anotherString is made of its stem: of `drink` like `eaten`, that is `drunk`."

	^ self inflector formsOf: aString like: anotherString
]

{ #category : 'private' }
SpellingDictionary >> inflector [

	^ inflector ifNil: [
			  inflector := SpellingInflector
				               rules: rules
				               words: words
				               analyzer: self analyzer
				               checker: self checker ]
]

{ #category : 'initialization' }
SpellingDictionary >> initialize [

	super initialize.
	problems := OrderedCollection new
]

{ #category : 'accessing' }
SpellingDictionary >> problems [
	"Answer what was wrong in the files, as a collection of SpellingProblem. Everything else in them counts."

	^ problems
]

{ #category : 'reading' }
SpellingDictionary >> readAffixes: aByteArray named: aString [

	| reader |
	reader := SpellingAffixFileReader new.
	reader read: aByteArray named: aString.
	rules := reader rules.
	format := reader format.
	problems addAll: reader problems
]

{ #category : 'reading' }
SpellingDictionary >> readWords: aByteArray named: aString [

	| reader |
	reader := SpellingWordFileReader new
		          format: format;
		          rules: rules;
		          yourself.
	reader read: aByteArray named: aString.
	words := SpellingWordTrie on: reader words.
	problems addAll: reader problems
]

{ #category : 'accessing' }
SpellingDictionary >> rules [

	^ rules
]

{ #category : 'analysing' }
SpellingDictionary >> stemsOf: aString [
	"Answer the stems of aString. A word with several meanings can have several: `saw` is the stem of a tool and a form of `see`."

	^ ((self analysesOf: aString) collect: [ :each | each stem ] as: OrderedCollection) removeDuplicates asArray
]

{ #category : 'private' }
SpellingDictionary >> suggester [

	^ suggester ifNil: [ suggester := SpellingSuggester rules: rules words: words checker: self checker ]
]

{ #category : 'suggesting' }
SpellingDictionary >> suggestionsFor: aString [
	"Answer right words that aString can stand for, the best first. Answer nothing when aString is right."

	^ (self accepts: aString)
		  ifTrue: [ #(  ) ]
		  ifFalse: [ self suggester suggestionsFor: aString ]
]

{ #category : 'accessing' }
SpellingDictionary >> words [

	^ words
]
