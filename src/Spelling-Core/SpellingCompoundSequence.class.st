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

{ #category : 'accessing' }
SpellingCompoundSequence >> elements [

	^ elements
]

{ #category : 'initialization' }
SpellingCompoundSequence >> setElements: anArray [

	elements := anArray
]
