"
I know the words of the image, which no dictionary of a language has: `renraku`, `ast`, `tonel`.

A word is known when it is the whole name of a class or of a package, or when it is a part of the names in enough classes: the name of the class itself, of its variables and of its methods. A mistake is often repeated in one class, but seldom in several.

- names: the names of all classes and packages.
- counts: for each part, in small letters, how many classes have it in their names.
"
Class {
	#name : 'SpellingImageVocabulary',
	#superclass : 'Object',
	#instVars : [
		'names',
		'counts',
		'cutter'
	],
	#category : 'Spelling-Pharo',
	#package : 'Spelling-Pharo'
}

{ #category : 'accessing' }
SpellingImageVocabulary class >> enoughClasses [
	"Answer how many classes must have a part in their names, so that it is known."

	^ 5
]

{ #category : 'initialization' }
SpellingImageVocabulary >> add: aName to: aSet [

	(cutter wordsIn: aName) do: [ :each | aSet add: each text asLowercase ]
]

{ #category : 'initialization' }
SpellingImageVocabulary >> countNamesOf: aClass [
	"Count each part once for this class: a mistake is often repeated in the methods of one class."

	| parts |
	parts := Set new.
	self add: aClass name to: parts.
	aClass slotNames do: [ :each | self add: each to: parts ].
	aClass selectors do: [ :each | self add: each to: parts ].
	aClass class selectors do: [ :each | self add: each to: parts ].
	parts do: [ :each | counts at: each put: (counts at: each ifAbsent: [ 0 ]) + 1 ]
]

{ #category : 'accessing' }
SpellingImageVocabulary >> countOf: aString [
	"Answer how many classes have aString in their names."

	^ counts at: aString asLowercase ifAbsent: [ 0 ]
]

{ #category : 'testing' }
SpellingImageVocabulary >> includes: aString [

	^ (names includes: aString) or: [ self includesPart: aString ]
]

{ #category : 'testing' }
SpellingImageVocabulary >> includesPart: aString [

	^ (self countOf: aString) >= self class enoughClasses
]

{ #category : 'initialization' }
SpellingImageVocabulary >> initialize [

	super initialize.
	cutter := SpellingNameCutter new.
	names := Set new.
	counts := Dictionary new.
	self class environment allClassesAndTraitsDo: [ :each |
			names add: each name asString.
			self countNamesOf: each ].
	self packageOrganizer packages do: [ :each | names add: each name asString ]
]
