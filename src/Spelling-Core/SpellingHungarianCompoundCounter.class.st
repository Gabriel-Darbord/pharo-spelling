"
I count the words and the syllables of a compound word as Hungarian spelling asks for. Its rule says that a compound word of more than two words and more than six syllables takes a hyphen, and that inflections do not count.

The manual of Hunspell says only that these options are for Hungarian. The details here come from experiments with the program: which suffixes count, that the flags `c`, `I` and `J` of the Hungarian dictionary have a meaning of their own, and that a compound word before a hyphen can have five words more when its first word is a movable one, see SpellingMovableCompoundPartFinder.
"
Class {
	#name : 'SpellingHungarianCompoundCounter',
	#superclass : 'SpellingCompoundCounter',
	#category : 'Spelling-Core-Checking',
	#package : 'Spelling-Core',
	#tag : 'Checking'
}

{ #category : 'counting' }
SpellingHungarianCompoundCounter >> correctionFor: aDerivation [
	"Answer what to add to the syllables of the last part. Before a second suffix, the `i` that makes an adjective does not count either."

	| suffix correction |
	suffix := aDerivation lastSuffix.
	suffix ifNil: [ ^ self correctionForEntry: aDerivation entry ].
	correction := (self derivationalSyllablesOf: suffix after: aDerivation entry) - (self inflectionalSyllablesOf: suffix).
	^ aDerivation outerSuffix
		  ifNil: [ correction ]
		  ifNotNil: [ correction - (self syllablesOfAdjectiveSuffix: aDerivation suffix) ]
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

	aSuffix continuations isEmpty ifTrue: [ ^ self syllablesIn: aSuffix text ].
	^ self syllablesOfAdjectiveSuffix: aSuffix
]

{ #category : 'private' }
SpellingHungarianCompoundCounter >> maximumWordsFor: aPart [
	"Before a hyphen, five more words can follow a movable one."

	^ (super maximumWordsFor: aPart) ifNotNil: [ :maximum | aPart isMovable ifTrue: [ maximum + 5 ] ifFalse: [ maximum ] ]
]

{ #category : 'testing' }
SpellingHungarianCompoundCounter >> syllablesInAll: aCollection [

	^ (super syllablesInAll: aCollection) + (self correctionFor: aCollection last derivation)
]

{ #category : 'counting' }
SpellingHungarianCompoundCounter >> syllablesOfAdjectiveSuffix: aSuffix [
	"Answer 1 for the `i` that makes an adjective, as in `városi`, and 0 for another suffix."

	| text |
	text := aSuffix text.
	^ ((text endsWith: 'i') and: [ text size = 1 or: [ ('ty' includes: (text at: text size - 1)) not ] ])
		  ifTrue: [ 1 ]
		  ifFalse: [ 0 ]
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
