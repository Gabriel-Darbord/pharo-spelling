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
