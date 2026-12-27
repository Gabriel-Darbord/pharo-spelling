Class {
	#name : 'SpellingImageVocabularyTest',
	#superclass : 'TestCase',
	#category : 'Spelling-Pharo-Tests',
	#package : 'Spelling-Pharo-Tests'
}

{ #category : 'tests' }
SpellingImageVocabularyTest >> testWordsOfTheImage [

	| vocabulary |
	vocabulary := SpellingImageVocabulary new.
	self assert: (vocabulary includes: 'OrderedCollection').
	self assert: (vocabulary includes: 'Kernel').
	self assert: (vocabulary includes: 'ast').
	self assert: (vocabulary includesPart: 'Morph').
	self deny: (vocabulary includes: 'colection')
]
