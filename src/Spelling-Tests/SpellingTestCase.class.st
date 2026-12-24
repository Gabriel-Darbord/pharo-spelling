"
I am the superclass of the tests of Spelling. The sources of the tests are in ASCII, so I write the other letters as in `stra\u00dfe`.
"
Class {
	#name : 'SpellingTestCase',
	#superclass : 'TestCase',
	#category : 'Spelling-Tests-Core',
	#package : 'Spelling-Tests',
	#tag : 'Core'
}

{ #category : 'testing' }
SpellingTestCase class >> isAbstract [

	^ self == SpellingTestCase
]

{ #category : 'running' }
SpellingTestCase >> text: aString [
	"Answer aString with each `\u` and its four hexadecimal digits replaced by the character of this number."

	| stream |
	stream := aString readStream.
	^ String streamContents: [ :result |
			  [ stream atEnd ] whileFalse: [
					  | character |
					  character := stream next.
					  (character = $\ and: [ stream peekFor: $u ]) ifTrue: [
						  character := Character value: (Integer readFrom: (stream next: 4) base: 16) ].
					  result nextPut: character ] ]
]
