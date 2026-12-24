"
I hold the entries of a dictionary by their word. Homonyms, which are several entries of one word, follow each other in the order of the file.
"
Class {
	#name : 'SpellingWordTable',
	#superclass : 'Object',
	#instVars : [
		'entries'
	],
	#category : 'Spelling-Core-Model',
	#package : 'Spelling-Core',
	#tag : 'Model'
}

{ #category : 'adding' }
SpellingWordTable >> add: anEntry [
	"Add an entry after its homonyms. An entry that stands only for words in capitals has no homonym: it goes away for any other one, and does not come when there is one."

	| last |
	last := entries at: anEntry word ifAbsent: [ ^ entries at: anEntry word put: anEntry ].
	anEntry isForCapitals ifTrue: [ ^ last ].
	last isForCapitals ifTrue: [ ^ entries at: anEntry word put: anEntry ].
	[ last next isNil ] whileFalse: [ last := last next ].
	^ last next: anEntry
]

{ #category : 'accessing' }
SpellingWordTable >> at: aString [
	"Answer the first entry of this word, or nil when there is none."

	^ entries at: aString ifAbsent: [ nil ]
]

{ #category : 'enumerating' }
SpellingWordTable >> do: aBlock [
	"Evaluate aBlock with every entry. Homonyms follow each other."

	entries valuesDo: [ :each | each homonymsDo: aBlock ]
]

{ #category : 'accessing' }
SpellingWordTable >> firstEntries [
	"Answer an array with the first entry of each word."

	^ entries values
]

{ #category : 'initialization' }
SpellingWordTable >> initialize [

	super initialize.
	entries := Dictionary new
]

{ #category : 'accessing' }
SpellingWordTable >> size [

	^ entries size
]
