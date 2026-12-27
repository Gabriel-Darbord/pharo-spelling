"
I am a text of the image that can be changed: the comment of a class, or the source of a method.

A replaced word can be longer or shorter than before. I remember each change, so the places that were found before it stay right. When somebody else changed the text in the meantime, I signal SpellingOutdatedCode and change nothing.

- behavior: the class or trait of the text.
- shifts: associations from a place to the count of characters that were added after it.
"
Class {
	#name : 'SpellingCodeSource',
	#superclass : 'Object',
	#instVars : [
		'shifts',
		'behavior'
	],
	#category : 'Spelling-Pharo',
	#package : 'Spelling-Pharo'
}

{ #category : 'accessing' }
SpellingCodeSource >> behavior [

	^ behavior
]

{ #category : 'browsing' }
SpellingCodeSource >> browse [

	^ self subclassResponsibility
]

{ #category : 'accessing' }
SpellingCodeSource >> contents [

	^ self subclassResponsibility
]

{ #category : 'initialization' }
SpellingCodeSource >> initialize [

	super initialize.
	shifts := OrderedCollection new
]

{ #category : 'testing' }
SpellingCodeSource >> isLineEnd: aCharacter [

	^ aCharacter = Character cr or: [ aCharacter = Character lf ]
]

{ #category : 'accessing' }
SpellingCodeSource >> lineOf: anInteger [
	"Answer the line as it is now around the character that was at anInteger."

	| contents first last |
	contents := self contents.
	last := first := self placeNowOf: anInteger.
	first > contents size ifTrue: [ ^ '' ].
	[ first > 1 and: [ (self isLineEnd: (contents at: first - 1)) not ] ] whileTrue: [ first := first - 1 ].
	[ last < contents size and: [ (self isLineEnd: (contents at: last + 1)) not ] ] whileTrue: [ last := last + 1 ].
	^ (contents copyFrom: first to: last) trimBoth
]

{ #category : 'accessing' }
SpellingCodeSource >> location [
	"Answer the name of what I belong to."

	^ self subclassResponsibility
]

{ #category : 'replacing' }
SpellingCodeSource >> placeNowOf: anInteger [
	"Answer where the character is now that was at anInteger when the code was checked."

	^ shifts inject: anInteger into: [ :place :shift |
			  place > shift key
				  ifTrue: [ place + shift value ]
				  ifFalse: [ place ] ]
]

{ #category : 'replacing' }
SpellingCodeSource >> replace: oldString at: anInteger with: newString [

	| start stop contents |
	start := self placeNowOf: anInteger.
	stop := start + oldString size - 1.
	contents := self contents.
	(stop <= contents size and: [ (contents copyFrom: start to: stop) = oldString ]) ifFalse: [
		^ SpellingOutdatedCode signal: oldString , ' is not at its place in ' , self location , ' any more.' ].
	self write: (contents copyReplaceFrom: start to: stop with: newString).
	shifts add: start -> (newString size - oldString size)
]

{ #category : 'initialization' }
SpellingCodeSource >> setBehavior: aClass [

	behavior := aClass
]

{ #category : 'replacing' }
SpellingCodeSource >> write: aString [
	"Put aString in the image as my new contents."

	^ self subclassResponsibility
]
