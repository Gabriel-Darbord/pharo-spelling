"
I am one part of a compound word: the text as it stands in the word, and how the dictionary makes it.

I can also be a refused part: a forbidden word with an affix. As in Hunspell, the search ends when it meets me.
"
Class {
	#name : 'SpellingCompoundPart',
	#superclass : 'Object',
	#instVars : [
		'text',
		'derivation',
		'isMovable',
		'isRefused'
	],
	#category : 'Spelling-Core-Checking',
	#package : 'Spelling-Core',
	#tag : 'Checking'
}

{ #category : 'instance creation' }
SpellingCompoundPart class >> text: aString derivation: aDerivation [

	^ self new
		  setText: aString derivation: aDerivation;
		  yourself
]

{ #category : 'initialization' }
SpellingCompoundPart >> beMovable [
	"Let more parts follow me. See SpellingMovableCompoundPartFinder."

	isMovable := true
]

{ #category : 'initialization' }
SpellingCompoundPart >> beRefused [

	isRefused := true
]

{ #category : 'accessing' }
SpellingCompoundPart >> derivation [

	^ derivation
]

{ #category : 'accessing' }
SpellingCompoundPart >> entry [

	^ derivation entry
]

{ #category : 'initialization' }
SpellingCompoundPart >> initialize [

	super initialize.
	isMovable := false.
	isRefused := false
]

{ #category : 'testing' }
SpellingCompoundPart >> isMovable [

	^ isMovable
]

{ #category : 'testing' }
SpellingCompoundPart >> isRefused [

	^ isRefused
]

{ #category : 'testing' }
SpellingCompoundPart >> isStem [
	"Answer whether my text is the word of my entry. An affix that changes nothing does not count."

	^ text = self entry word
]

{ #category : 'printing' }
SpellingCompoundPart >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: text;
		nextPut: $)
]

{ #category : 'initialization' }
SpellingCompoundPart >> setText: aString derivation: aDerivation [

	text := aString.
	derivation := aDerivation
]

{ #category : 'accessing' }
SpellingCompoundPart >> text [

	^ text
]
