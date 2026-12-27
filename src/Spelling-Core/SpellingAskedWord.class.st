"
I am a word that somebody asks about. I know the forms under which a dictionary can hold it, because a word at the start of a sentence or in a title is written with capitals that the dictionary does not have.

```smalltalk
(SpellingAskedWord word: 'HOUSE' isDotted: false rules: SpellingRules new) forms
	>>> #('HOUSE' 'House' 'house')
```

`isDotted` says that a dot followed the word. The dictionary can hold an abbreviation with its dot.
"
Class {
	#name : 'SpellingAskedWord',
	#superclass : 'Object',
	#instVars : [
		'word',
		'isDotted',
		'rules',
		'kind'
	],
	#category : 'Spelling-Core-Checking',
	#package : 'Spelling-Core',
	#tag : 'Checking'
}

{ #category : 'instance creation' }
SpellingAskedWord class >> word: aString isDotted: aBoolean rules: aRules [

	^ self new
		  setWord: aString isDotted: aBoolean rules: aRules;
		  yourself
]

{ #category : 'testing' }
SpellingAskedWord >> allows: anEntry as: aForm [
	"Answer whether anEntry allows my letter case, when it was found under this form."

	(self isAsWritten: aForm) ifTrue: [ ^ kind ~= #capitalized or: [ anEntry isForCapitals not ] ].
	(anEntry hasFlag: rules keepCaseFlag) ifFalse: [ ^ true ].
	^ rules checksSharpS and: [ (anEntry word includes: SpellingCasing sharpS) and: [ kind ~= #capitals or: [ self hasSharpS not ] ] ]
]

{ #category : 'accessing' }
SpellingAskedWord >> forms [

	^ Array streamContents: [ :stream | self formsDo: [ :each | stream nextPut: each ] ]
]

{ #category : 'private' }
SpellingAskedWord >> formsAfterApostropheIn: aString do: aBlock [
	"The name after an elision keeps its capital, as in the Italian `dell'Emilia`."

	| index form |
	index := aString indexOf: $'.
	(index = 0 or: [ index = aString size ]) ifTrue: [ ^ self ].
	form := (aString first: index) , (rules casing capitalized: (aString allButFirst: index)).
	aBlock value: form.
	aBlock value: (rules casing capitalized: form)
]

{ #category : 'accessing' }
SpellingAskedWord >> formsDo: aBlock [
	"Evaluate aBlock with the forms that can be in the dictionary, in the order of Hunspell. A letter that is not ignored as a capital can be ignored as a small letter."

	self writtenFormsDo: [ :each |
			aBlock value: (each == word
					 ifTrue: [ each ]
					 ifFalse: [ rules withoutIgnoredCharacters: each ]) ]
]

{ #category : 'private' }
SpellingAskedWord >> formsOfCapitalsDo: aBlock [

	| small capitalized |
	small := rules casing lowercase: word.
	capitalized := rules casing lowercaseAfterFirst: word.
	self formsAfterApostropheIn: small do: aBlock.
	rules checksSharpS ifTrue: [
			self sharpFormsOf: small do: aBlock.
			self sharpFormsOf: capitalized do: aBlock.
			isDotted ifTrue: [
					self sharpFormsOf: small do: [ :each | aBlock value: each , '.' ].
					self sharpFormsOf: capitalized do: [ :each | aBlock value: each , '.' ] ] ].
	aBlock value: capitalized.
	self smallFormsDo: aBlock.
	isDotted ifTrue: [ aBlock value: capitalized , '.' ]
]

{ #category : 'testing' }
SpellingAskedWord >> hasSharpS [

	^ (rules casing lowercase: word) includes: SpellingCasing sharpS
]

{ #category : 'testing' }
SpellingAskedWord >> isAsWritten: aForm [

	^ aForm == word or: [ isDotted and: [ aForm beginsWith: word ] ]
]

{ #category : 'testing' }
SpellingAskedWord >> isInSmallLetters: aForm [

	^ (rules casing lowercase: aForm) = aForm
]

{ #category : 'testing' }
SpellingAskedWord >> isMixed [
	"Answer whether I hold a capital after a small letter, or some capitals and some small letters."

	^ kind = #mixed or: [ kind = #mixedCapitalized ]
]

{ #category : 'testing' }
SpellingAskedWord >> isMixedCapitalized [
	"Answer whether I have capitals inside, and one at the start."

	^ kind = #mixedCapitalized
]

{ #category : 'accessing' }
SpellingAskedWord >> kind [
	"Answer the letter case of my word, as SpellingCasing >> kindOf: names it."

	^ kind
]

{ #category : 'private' }
SpellingAskedWord >> normalized [
	"Answer the form of my word that is cut into parts. Of a word in capitals, only the first letter stays a capital."

	^ kind = #capitals
		  ifTrue: [ rules casing lowercaseAfterFirst: word ]
		  ifFalse: [ word ]
]

{ #category : 'initialization' }
SpellingAskedWord >> setWord: aString isDotted: aBoolean rules: aRules [

	word := aString.
	isDotted := aBoolean.
	rules := aRules.
	kind := rules casing kindOf: aString
]

{ #category : 'private' }
SpellingAskedWord >> sharpFormsOf: aString do: aBlock [
	"In capitals, the German sharp s is written with two letters. Each of the first five pairs can stand for one."

	self
		sharpFormsOf: aString
		from: 1
		left: 5
		do: [ :each | each = aString ifFalse: [ aBlock value: each ] ]
]

{ #category : 'private' }
SpellingAskedWord >> sharpFormsOf: aString from: aStart left: anInteger do: aBlock [

	| index |
	index := anInteger = 0
		         ifTrue: [ 0 ]
		         ifFalse: [ aString findString: 'ss' startingAt: aStart ].
	index = 0 ifTrue: [ ^ aBlock value: aString ].
	self
		sharpFormsOf: (aString first: index - 1) , SpellingCasing sharpS asString , (aString allButFirst: index + 1)
		from: index + 1
		left: anInteger - 1
		do: aBlock.
	self
		sharpFormsOf: aString
		from: index + 2
		left: anInteger - 1
		do: aBlock
]

{ #category : 'private' }
SpellingAskedWord >> smallFormsDo: aBlock [

	| small |
	(rules casing keepsFirstLetterOf: word) ifTrue: [ ^ self ].
	small := rules casing lowercase: word.
	aBlock value: small.
	isDotted ifTrue: [ aBlock value: small , '.' ]
]

{ #category : 'accessing' }
SpellingAskedWord >> word [

	^ word
]

{ #category : 'private' }
SpellingAskedWord >> writtenFormsDo: aBlock [

	aBlock value: word.
	(isDotted and: [ kind ~= #capitalized ]) ifTrue: [ aBlock value: word , '.' ].
	kind = #mixedCapitalized ifTrue: [ aBlock value: (rules casing uncapitalized: word) ].
	kind = #capitals ifTrue: [ self formsOfCapitalsDo: aBlock ].
	kind = #capitalized ifTrue: [
			self smallFormsDo: aBlock.
			isDotted ifTrue: [ aBlock value: word , '.' ] ]
]
