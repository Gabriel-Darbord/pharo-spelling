"
I am signalled when a dictionary cannot be read at all, for example when its encoding is not known. My problem names the file and the line.
"
Class {
	#name : 'SpellingFormatError',
	#superclass : 'Error',
	#instVars : [
		'problem'
	],
	#category : 'Spelling-Core-Reading',
	#package : 'Spelling-Core',
	#tag : 'Reading'
}

{ #category : 'accessing' }
SpellingFormatError >> problem [

	^ problem
]

{ #category : 'accessing' }
SpellingFormatError >> problem: aProblem [

	problem := aProblem
]
