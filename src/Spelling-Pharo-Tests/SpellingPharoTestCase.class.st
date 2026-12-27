"
I am the superclass of the tests that check code. I make a class of a package of its own, and remove both after the test.
"
Class {
	#name : 'SpellingPharoTestCase',
	#superclass : 'SpellingTestCase',
	#instVars : [
		'checker',
		'checkedClass'
	],
	#category : 'Spelling-Pharo-Tests',
	#package : 'Spelling-Pharo-Tests'
}

{ #category : 'testing' }
SpellingPharoTestCase class >> isAbstract [

	^ self == SpellingPharoTestCase
]

{ #category : 'asserting' }
SpellingPharoTestCase >> assert: aCollection areFindings: anotherCollection [
	"anotherCollection holds pairs of a word and its kind."

	self
		assert: (aCollection collect: [ :each |
					 {
						 each word.
						 each kind } ] as: Array)
		equals: anotherCollection
]

{ #category : 'building' }
SpellingPharoTestCase >> compile: aString [
	"Answer the new method."

	^ checkedClass >> (checkedClass compile: aString classified: 'testing')
]

{ #category : 'running' }
SpellingPharoTestCase >> setUp [

	super setUp.
	checker := SpellingPharoChecker
		           dictionary: (self
				            dictionaryWithRules: #( 'TRY esr' )
				            words: #( 'the' 'selected' 'text' 'colour' 'message' 'a' 'I' 'receive' 'don''t' 'HTML' 'see' 'London' ))
		           vocabulary: (SpellingVocabularyMock words: #( 'pharo' 'Pharo' 'UUID' )).
	checkedClass := (Object << #SpellingCheckedClass)
		                package: 'Spelling-Temporary';
		                install
]

{ #category : 'running' }
SpellingPharoTestCase >> tearDown [

	checkedClass package removeFromSystem.
	super tearDown
]
