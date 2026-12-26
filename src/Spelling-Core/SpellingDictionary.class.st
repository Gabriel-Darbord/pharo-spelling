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
		'inflector',
		'personalFile'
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

	^ (self checker rightFormOf: aString) isNotNil
]

{ #category : 'personal words' }
SpellingDictionary >> add: aString [
	"Accept aString from now on, exactly as it is."

	self
		changeWords: [ words add: (self entryTextOf: aString) flags: { SpellingFlagSet empty } ]
		andFile: [ :file | file add: aString ]
]

{ #category : 'personal words' }
SpellingDictionary >> add: aString like: aModel [
	"Accept aString with the same affixes as aModel, a word of the dictionary: `blog` like `dog` also makes `blogs` right."

	| flags |
	flags := OrderedCollection new.
	(words at: (self entryTextOf: aModel)) ifNotNil: [ :first |
		first homonymsDo: [ :each | (each isForCapitals or: [ each hasFlag: rules forbiddenFlag ]) ifFalse: [ flags add: each flags ] ] ].
	flags ifEmpty: [ flags add: SpellingFlagSet empty ].
	self changeWords: [ words add: (self entryTextOf: aString) flags: flags ] andFile: [ :file | file add: aString like: aModel ]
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
SpellingDictionary >> changeWords: aBlock andFile: aFileBlock [
	"The search for similar words has an index of all words, so it starts anew."

	aBlock value.
	suggester := nil.
	personalFile ifNotNil: aFileBlock
]

{ #category : 'private' }
SpellingDictionary >> checker [

	^ checker ifNil: [ checker := SpellingChecker rules: rules words: words ]
]

{ #category : 'private' }
SpellingDictionary >> entryTextOf: aString [
	"Answer aString as the dictionary keeps it."

	^ rules mirrored: (rules withoutIgnoredCharacters: (rules inputConversions convert: aString))
]

{ #category : 'personal words' }
SpellingDictionary >> forbid: aString [
	"Refuse aString from now on, and never suggest it."

	self changeWords: [ words forbid: (self entryTextOf: aString) ] andFile: [ :file | file forbid: aString ]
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

{ #category : 'checking' }
SpellingDictionary >> mistakesIn: aString [
	"Answer the wrong words of a text, as a collection of SpellingMistake. Addresses, code and numbers are left out."

	^ (SpellingTextChecker dictionary: self) mistakesIn: aString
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
	words := SpellingExtendedWords rules: rules words: (SpellingWordTrie on: reader words).
	problems addAll: reader problems
]

{ #category : 'personal words' }
SpellingDictionary >> remove: aString [
	"Forget that aString was added or forbidden. The files of the dictionary decide again."

	self changeWords: [ words remove: (self entryTextOf: aString) ] andFile: [ :file | file remove: aString ]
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

{ #category : 'personal words' }
SpellingDictionary >> usePersonalFile: aFileReference [
	"Take the words of this file, and write each later change to it. The file can be missing."

	personalFile := nil.
	(SpellingPersonalFile on: aFileReference) in: [ :file |
			file addTo: self.
			personalFile := file ]
]

{ #category : 'accessing' }
SpellingDictionary >> words [

	^ words
]
