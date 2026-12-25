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

{ #category : 'asserting' }
SpellingTestCase >> assert: aDictionary accepts: aCollection refuses: anotherCollection [
	"The words are written as for text:."

	aCollection do: [ :each | self assert: (aDictionary accepts: (self text: each)) description: [ each , ' is refused' ] ].
	anotherCollection do: [ :each | self deny: (aDictionary accepts: (self text: each)) description: [ each , ' is accepted' ] ]
]

{ #category : 'asserting' }
SpellingTestCase >> assert: aDictionary for: aString suggests: aCollection [
	"The words are written as for text:."

	self
		assert: (aDictionary suggestionsFor: (self text: aString)) asArray
		equals: (aCollection collect: [ :each | self text: each ])
]

{ #category : 'building' }
SpellingTestCase >> dictionaryWithRules: aCollection words: anotherCollection [
	"Answer a dictionary in UTF-8 from the lines of its two files. The count of the words is added."

	^ SpellingDictionary
		  affixText: (self linesOf: aCollection after: 'SET UTF-8')
		  wordText: (self linesOf: anotherCollection after: anotherCollection size asString)
]

{ #category : 'building' }
SpellingTestCase >> linesOf: aCollection after: aString [

	^ self text: (String streamContents: [ :stream |
				   stream nextPutAll: aString.
				   aCollection do: [ :each |
						   stream
							   lf;
							   nextPutAll: each ] ])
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
