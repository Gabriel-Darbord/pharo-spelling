"
I am the condition of an affix rule: what the word must look like, at its start for a prefix and at its end for a suffix.

A dot stands for any character, brackets for one of the characters in them, or, after a circumflex, for any other character. A dash has no special meaning.

	(SpellingCondition from: '[^aeiou]y') matchesEndOf: 'try' ""true""

I hold one element for each character of the word: nil for any character, a character, or a SpellingCharacterChoice.
"
Class {
	#name : 'SpellingCondition',
	#superclass : 'Object',
	#instVars : [
		'elements'
	],
	#category : 'Spelling-Core-Model',
	#package : 'Spelling-Core',
	#tag : 'Model'
}

{ #category : 'instance creation' }
SpellingCondition class >> elementFrom: aStream [

	| character |
	character := aStream next.
	character = $. ifTrue: [ ^ nil ].
	^ character = $[
		  ifTrue: [ SpellingCharacterChoice from: (aStream upTo: $]) ]
		  ifFalse: [ SpellingCharacterChoice only: character ]
]

{ #category : 'instance creation' }
SpellingCondition class >> from: aString [
	"Answer the condition written as in an affix rule. A single dot asks for nothing, not even for a character. Brackets that are not closed go on to the end."

	| stream |
	aString = '.' ifTrue: [ ^ self withElements: #(  ) ].
	stream := aString readStream.
	^ self withElements:
		  (Array streamContents: [ :elements | [ stream atEnd ] whileFalse: [ elements nextPut: (self elementFrom: stream) ] ])
]

{ #category : 'instance creation' }
SpellingCondition class >> withElements: anArray [

	^ self new
		  setElements: anArray;
		  yourself
]

{ #category : 'private' }
SpellingCondition >> matches: aString after: anInteger [
	"Answer whether the characters of aString after this place are what I ask for."

	(anInteger < 0 or: [ anInteger + elements size > aString size ]) ifTrue: [ ^ false ].
	1 to: elements size do: [ :index |
	(elements at: index) ifNotNil: [ :element | (element accepts: (aString at: anInteger + index)) ifFalse: [ ^ false ] ] ].
	^ true
]

{ #category : 'testing' }
SpellingCondition >> matchesEndOf: aString [

	^ self matches: aString after: aString size - elements size
]

{ #category : 'testing' }
SpellingCondition >> matchesStartOf: aString [

	^ self matches: aString after: 0
]

{ #category : 'converting' }
SpellingCondition >> reversed [

	^ self class withElements: elements reversed
]

{ #category : 'initialization' }
SpellingCondition >> setElements: anArray [

	elements := anArray
]

{ #category : 'accessing' }
SpellingCondition >> size [
	"Answer how many characters I look at."

	^ elements size
]
