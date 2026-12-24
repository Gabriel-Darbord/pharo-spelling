"
I count the words and the syllables of a compound word as Hungarian spelling asks for. Its rule says that a compound word of more than two words and more than six syllables takes a hyphen, and that inflections do not count.

The manual of Hunspell says only that these options are for Hungarian. The details here come from experiments with the program: which suffixes count, that the flags `c`, `I` and `J` of the Hungarian dictionary have a meaning of their own, and that a compound word before a hyphen can have five words more.
"
Class {
	#name : 'SpellingHungarianCompoundCounter',
	#superclass : 'SpellingCompoundCounter',
	#instVars : [
		'moreWords'
	],
	#category : 'Spelling-Core-Checking',
	#package : 'Spelling-Core',
	#tag : 'Checking'
}

{ #category : 'initialization' }
SpellingHungarianCompoundCounter >> beBeforeHyphen [

	moreWords := 5
]

{ #category : 'counting' }
SpellingHungarianCompoundCounter >> correctionFor: aDerivation [
	"Answer what to add to the syllables of the last part."

	| suffix |
	suffix := aDerivation lastSuffix.
	^ suffix
		  ifNil: [ self correctionForEntry: aDerivation entry ]
		  ifNotNil: [ (self derivationalSyllablesOf: suffix after: aDerivation entry) - (self inflectionalSyllablesOf: suffix) ]
]

{ #category : 'counting' }
SpellingHungarianCompoundCounter >> correctionForEntry: anEntry [

	^ ((anEntry hasFlag: $I asInteger) and: [ (anEntry hasFlag: $J asInteger) not ])
		  ifTrue: [ -1 ]
		  ifFalse: [ 0 ]
]

{ #category : 'counting' }
SpellingHungarianCompoundCounter >> derivationalSyllablesOf: aSuffix after: anEntry [
	"Answer the syllables that some suffixes count for in addition, when the dictionary has SYLLABLENUM."

	rules compounds syllableFlags isEmpty ifTrue: [ ^ 0 ].
	aSuffix flag = $c asInteger ifTrue: [ ^ 2 ].
	aSuffix flag = $J asInteger ifTrue: [ ^ 1 ].
	^ (aSuffix flag = $I asInteger and: [ anEntry hasFlag: $J asInteger ])
		  ifTrue: [ 1 ]
		  ifFalse: [ 0 ]
]

{ #category : 'counting' }
SpellingHungarianCompoundCounter >> inflectionalSyllablesOf: aSuffix [
	"A suffix that nothing can follow does not count. Of the others, the `i` that makes an adjective does not count."

	| text |
	text := aSuffix text.
	aSuffix continuations isEmpty ifTrue: [ ^ self syllablesIn: text ].
	^ ((text endsWith: 'i') and: [ text size = 1 or: [ ('ty' includes: (text at: text size - 1)) not ] ])
		  ifTrue: [ 1 ]
		  ifFalse: [ 0 ]
]

{ #category : 'initialization' }
SpellingHungarianCompoundCounter >> initialize [

	super initialize.
	moreWords := 0
]

{ #category : 'private' }
SpellingHungarianCompoundCounter >> maximumWords [

	^ super maximumWords ifNotNil: [ :maximum | maximum + moreWords ]
]

{ #category : 'testing' }
SpellingHungarianCompoundCounter >> syllablesInAll: aCollection [

	^ (super syllablesInAll: aCollection) + (self correctionFor: aCollection last derivation)
]

{ #category : 'testing' }
SpellingHungarianCompoundCounter >> wordsIn: aPart [
	"A prefix of two or more syllables counts as a word."

	| prefix words |
	words := super wordsIn: aPart.
	prefix := aPart derivation prefix.
	^ (prefix isNotNil and: [ (self syllablesIn: prefix text) > 1 ])
		  ifTrue: [ words + 1 ]
		  ifFalse: [ words ]
]
