"
I am the source of a method.
"
Class {
	#name : 'SpellingMethodSource',
	#superclass : 'SpellingCodeSource',
	#instVars : [
		'selector'
	],
	#category : 'Spelling-Pharo',
	#package : 'Spelling-Pharo'
}

{ #category : 'instance creation' }
SpellingMethodSource class >> on: aMethod [

	^ self new
		  setBehavior: aMethod methodClass;
		  setSelector: aMethod selector;
		  yourself
]

{ #category : 'browsing' }
SpellingMethodSource >> browse [

	(behavior >> selector) browse
]

{ #category : 'accessing' }
SpellingMethodSource >> contents [

	^ behavior sourceCodeAt: selector ifAbsent: [ '' ]
]

{ #category : 'accessing' }
SpellingMethodSource >> location [

	^ behavior name , '>>#' , selector
]

{ #category : 'accessing' }
SpellingMethodSource >> selector [

	^ selector
]

{ #category : 'initialization' }
SpellingMethodSource >> setSelector: aSymbol [

	selector := aSymbol
]

{ #category : 'replacing' }
SpellingMethodSource >> write: aString [
	"The method stays in its protocol."

	behavior compile: aString
]
