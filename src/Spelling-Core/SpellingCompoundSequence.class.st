"
I am a line of `COMPOUNDRULE`: a pattern of flags, such as `A*B?C`. The parts of a compound word fit me when their flags follow the pattern.
"
Class {
	#name : 'SpellingCompoundSequence',
	#superclass : 'Object',
	#instVars : [
		'elements'
	],
	#category : 'Spelling-Core-Model',
	#package : 'Spelling-Core',
	#tag : 'Model'
}

{ #category : 'instance creation' }
SpellingCompoundSequence class >> from: aString in: aNotation [
	"Answer the sequence written as in COMPOUNDRULE. A flag longer than one character stands between parentheses. Each element is a flag, and the mark after it or nil."

	| stream |
	stream := aString readStream.
	^ self new
		  setElements: (Array streamContents: [ :elements |
						   [ stream atEnd ] whileFalse: [
									   | flags |
									   flags := (stream peekFor: $()
										            ifTrue: [ aNotation flagsIn: (stream upTo: $)) ]
										            ifFalse: [ aNotation flagsFrom: stream ].
									   flags doWithIndex: [ :flag :index |
											   elements nextPut: flag -> ((index = flags size and: [ '*?' includes: stream peek ]) ifTrue: [ stream next ]) ] ] ]);
		  yourself
]

{ #category : 'testing' }
SpellingCompoundSequence >> canStartWith: aCollection [
	"Answer whether the entries of aCollection can be the first ones of a compound word that I describe."

	^ (self positionsAfter: aCollection) isNotEmpty
]

{ #category : 'testing' }
SpellingCompoundSequence >> describes: aCollection [
	"Answer whether the entries of aCollection, side by side, are a compound word that I describe."

	^ (self positionsAfter: aCollection) anySatisfy: [ :position |
		  (elements allButFirst: position - 1) allSatisfy: [ :each | each value isNotNil ] ]
]

{ #category : 'accessing' }
SpellingCompoundSequence >> elements [

	^ elements
]

{ #category : 'testing' }
SpellingCompoundSequence >> elementsFrom: aPosition do: aBlock [
	"Evaluate aBlock with the element at aPosition, and with the next ones as long as those before can be missing."

	aPosition to: elements size do: [ :index |
			| element |
			element := elements at: index.
			aBlock value: index value: element.
			element value ifNil: [ ^ self ] ]
]

{ #category : 'testing' }
SpellingCompoundSequence >> positionsAfter: aCollection [
	"Answer the places in my elements where the next entry can stand after those of aCollection. There are none when the entries do not fit."

	| positions |
	positions := #( 1 ).
	aCollection do: [ :each | positions := self positionsAfter: each from: positions ].
	^ positions
]

{ #category : 'testing' }
SpellingCompoundSequence >> positionsAfter: anEntry from: positions [

	| next |
	next := Set new.
	positions do: [ :position |
			self elementsFrom: position do: [ :index :element |
					(anEntry hasFlag: element key) ifTrue: [
							next add: (element value = $*
									 ifTrue: [ index ]
									 ifFalse: [ index + 1 ]) ] ] ].
	^ next asArray sort
]

{ #category : 'initialization' }
SpellingCompoundSequence >> setElements: anArray [

	elements := anArray
]
