"
I am a line of `CHECKCOMPOUNDPATTERN`: two parts of a compound word cannot meet where the left one ends with my left text and the right one starts with my right text. Each side can ask for a flag too.

With a replacement, the compound is written with that text in place of the two.
"
Class {
	#name : 'SpellingBoundaryPattern',
	#superclass : 'Object',
	#instVars : [
		'leftText',
		'leftFlag',
		'rightText',
		'rightFlag',
		'replacement',
		'onlyStems'
	],
	#category : 'Spelling-Core-Model',
	#package : 'Spelling-Core',
	#tag : 'Model'
}

{ #category : 'testing' }
SpellingBoundaryPattern >> concerns: aPart before: anotherPart [
	"Answer whether the two parts have the flags that I ask for."

	^ (leftFlag isNil or: [ aPart derivation hasFlag: leftFlag ]) and: [ rightFlag isNil or: [ anotherPart derivation hasFlag: rightFlag ] ]
]

{ #category : 'testing' }
SpellingBoundaryPattern >> hasReplacement [
	"Answer whether a compound can be written with another text in place of my two."

	^ onlyStems not and: [ replacement isEmptyOrNil not ]
]

{ #category : 'testing' }
SpellingBoundaryPattern >> isReplacedIn: aString after: anInteger [
	"Answer whether my replacement can stand for my two texts, at the joint after this index of aString."

	^ self hasReplacement and: [ aString includesSubstring: replacement at: anInteger + 1 ]
]

{ #category : 'accessing' }
SpellingBoundaryPattern >> leftFlag [

	^ leftFlag
]

{ #category : 'accessing' }
SpellingBoundaryPattern >> leftFlag: anObject [

	leftFlag := anObject
]

{ #category : 'accessing' }
SpellingBoundaryPattern >> leftText [

	^ leftText
]

{ #category : 'accessing' }
SpellingBoundaryPattern >> leftText: anObject [

	leftText := anObject
]

{ #category : 'accessing' }
SpellingBoundaryPattern >> onlyStems [

	^ onlyStems
]

{ #category : 'accessing' }
SpellingBoundaryPattern >> onlyStems: anObject [

	onlyStems := anObject
]

{ #category : 'testing' }
SpellingBoundaryPattern >> refuses: aPart before: anotherPart startingWith: aString [
	"Answer whether I forbid these two parts side by side. aString is all what follows the first one."

	(onlyStems or: [ aPart text endsWith: leftText ]) ifFalse: [ ^ false ].
	(aString beginsWith: rightText) ifFalse: [ ^ false ].
	(self concerns: aPart before: anotherPart) ifFalse: [ ^ false ].
	^ onlyStems not or: [ aPart isStem ]
]

{ #category : 'accessing' }
SpellingBoundaryPattern >> replacement [

	^ replacement
]

{ #category : 'accessing' }
SpellingBoundaryPattern >> replacement: anObject [

	replacement := anObject
]

{ #category : 'accessing' }
SpellingBoundaryPattern >> rightFlag [

	^ rightFlag
]

{ #category : 'accessing' }
SpellingBoundaryPattern >> rightFlag: anObject [

	rightFlag := anObject
]

{ #category : 'accessing' }
SpellingBoundaryPattern >> rightText [

	^ rightText
]

{ #category : 'accessing' }
SpellingBoundaryPattern >> rightText: anObject [

	rightText := anObject
]
