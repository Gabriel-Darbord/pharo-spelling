"
I follow one table of an affix file while it is read: how many of its lines are still to come, and the line it started on. For a class of affixes, I also know whether it goes together with affixes of the other side.
"
Class {
	#name : 'SpellingTable',
	#superclass : 'Object',
	#instVars : [
		'name',
		'lineNumber',
		'remaining',
		'crossesOver'
	],
	#category : 'Spelling-Core-Reading',
	#package : 'Spelling-Core',
	#tag : 'Reading'
}

{ #category : 'accessing' }
SpellingTable >> crossesOver [

	^ crossesOver
]

{ #category : 'accessing' }
SpellingTable >> crossesOver: anObject [

	crossesOver := anObject
]

{ #category : 'accessing' }
SpellingTable >> lineNumber [

	^ lineNumber
]

{ #category : 'accessing' }
SpellingTable >> lineNumber: anObject [

	lineNumber := anObject
]

{ #category : 'accessing' }
SpellingTable >> name [

	^ name
]

{ #category : 'accessing' }
SpellingTable >> name: anObject [

	name := anObject
]

{ #category : 'accessing' }
SpellingTable >> remaining [

	^ remaining
]

{ #category : 'accessing' }
SpellingTable >> remaining: anObject [

	remaining := anObject
]
