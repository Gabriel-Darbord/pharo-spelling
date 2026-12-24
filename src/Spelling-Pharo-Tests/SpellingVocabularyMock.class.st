"
I stand for a SpellingImageVocabulary, and I know only the words that a test gives me.
"
Class {
	#name : 'SpellingVocabularyMock',
	#superclass : 'Object',
	#instVars : [
		'words'
	],
	#category : 'Spelling-Pharo-Tests',
	#package : 'Spelling-Pharo-Tests'
}

{ #category : 'instance creation' }
SpellingVocabularyMock class >> words: aCollection [

	^ self new
		  setWords: aCollection;
		  yourself
]

{ #category : 'testing' }
SpellingVocabularyMock >> includes: aString [

	^ words includes: aString
]

{ #category : 'testing' }
SpellingVocabularyMock >> includesPart: aString [

	^ words includes: aString asLowercase
]

{ #category : 'initialization' }
SpellingVocabularyMock >> setWords: aCollection [

	words := aCollection
]
