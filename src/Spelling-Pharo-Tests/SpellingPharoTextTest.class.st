Class {
	#name : 'SpellingPharoTextTest',
	#superclass : 'SpellingPharoTestCase',
	#category : 'Spelling-Pharo-Tests',
	#package : 'Spelling-Pharo-Tests'
}

{ #category : 'asserting' }
SpellingPharoTextTest >> assertComment: aString hasMistakes: aCollection [

	checkedClass comment: aString.
	self assert: ((checker findingsInCommentOf: checkedClass) collect: [ :each | each word ] as: Array) equals: aCollection
]

{ #category : 'tests' }
SpellingPharoTextTest >> testCodeLines [
	"An indented line is code when it has a sign of code. A comment can also have an indented sentence."

	self
		assertComment: (String cr join: #( 'see the text' '  txet := Pharo new' '  the txt' '[[[' 'xtet' ']]]' 'mesage' ))
		hasMistakes: #( 'txt' 'mesage' )
]

{ #category : 'tests' }
SpellingPharoTextTest >> testNamesWithPrefix [

	self assertComment: 'see RBSequence THe' hasMistakes: #( 'THe' )
]

{ #category : 'tests' }
SpellingPharoTextTest >> testNoComment [

	self assertEmpty: (checker findingsInCommentOf: checkedClass)
]

{ #category : 'tests' }
SpellingPharoTextTest >> testWordsOfTheImage [

	self assertComment: 'I receive Pharo''s UUIDs and the UUID' hasMistakes: #( 'and' )
]
