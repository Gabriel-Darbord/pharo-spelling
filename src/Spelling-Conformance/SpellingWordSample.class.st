"
I make a list of words to compare two spelling checkers with. Half of them are words of real text. The other half are the same words with one or two random mistakes: a letter is missing, added, changed, or swapped with the next one.

	(SpellingWordSample seed: 1)
		readTreebank: 'en_ewt-ud-train.conllu';
		sampleOfSize: 20000

The same seed gives the same list. The text comes from files of Universal Dependencies, which have one word a line.
"
Class {
	#name : 'SpellingWordSample',
	#superclass : 'Object',
	#instVars : [
		'random',
		'words',
		'alphabet'
	],
	#category : 'Spelling-Conformance',
	#package : 'Spelling-Conformance'
}

{ #category : 'instance creation' }
SpellingWordSample class >> seed: anInteger [

	^ self new
		  setSeed: anInteger;
		  yourself
]

{ #category : 'sampling' }
SpellingWordSample >> changeOneLetterOf: aString [

	| index kind letter |
	aString ifEmpty: [ ^ aString ].
	index := random nextInteger: aString size.
	kind := random nextInteger: 4.
	letter := (alphabet at: (random nextInteger: alphabet size)) asString.
	kind = 1 ifTrue: [ ^ (aString first: index - 1) , (aString allButFirst: index) ].
	kind = 2 ifTrue: [ ^ (aString first: index - 1) , letter , (aString allButFirst: index - 1) ].
	kind = 3 ifTrue: [ ^ (aString first: index - 1) , letter , (aString allButFirst: index) ].
	index = aString size ifTrue: [ ^ aString ].
	^ (aString first: index - 1) , (aString at: index + 1) asString , (aString at: index) asString , (aString allButFirst: index + 1)
]

{ #category : 'sampling' }
SpellingWordSample >> collectAlphabetOf: aCollection [

	| letters |
	letters := Set new.
	aCollection do: [ :word | word select: [ :each | each isLetter ] thenDo: [ :each | letters add: each asLowercase ] ].
	alphabet := letters asArray sort
]

{ #category : 'sampling' }
SpellingWordSample >> isWord: aString [

	^ (aString includes: Character space) not and: [ aString anySatisfy: [ :each | each isLetter ] ]
]

{ #category : 'sampling' }
SpellingWordSample >> mistakeIn: aString [
	"Answer aString with one mistake, or with two in one word of four."

	| mistake |
	mistake := self changeOneLetterOf: aString.
	^ (random nextInteger: 4) = 1
		  ifTrue: [ self changeOneLetterOf: mistake ]
		  ifFalse: [ mistake ]
]

{ #category : 'sampling' }
SpellingWordSample >> readTreebank: aFileReference [
	"Add the words of a file of Universal Dependencies. The word is the second field of a line. Numbers and marks are left out."

	aFileReference asFileReference readStreamDo: [ :stream |
			[ stream atEnd ] whileFalse: [
					| fields |
					fields := stream nextLine substrings: String tab.
					(fields size > 5 and: [ self isWord: fields second ]) ifTrue: [ words add: fields second ] ] ]
]

{ #category : 'sampling' }
SpellingWordSample >> sampleOfSize: anInteger [
	"Answer as many different words. The first half is from the text, the second half has mistakes."

	| sample seen source |
	sample := self shuffled: words asOrderedCollection removeDuplicates.
	sample size > (anInteger // 2) ifTrue: [ sample := sample first: anInteger // 2 ].
	self collectAlphabetOf: sample.
	source := sample copy.
	seen := sample asSet.
	[ sample size < anInteger ] whileTrue: [
			| mistake |
			mistake := self mistakeIn: (source at: (random nextInteger: source size)).
			(mistake isEmpty or: [ seen includes: mistake ]) ifFalse: [
					seen add: mistake.
					sample add: mistake ] ].
	^ sample asArray
]

{ #category : 'initialization' }
SpellingWordSample >> setSeed: anInteger [

	random := Random seed: anInteger.
	words := OrderedCollection new
]

{ #category : 'sampling' }
SpellingWordSample >> shuffled: aCollection [

	aCollection size to: 2 by: -1 do: [ :index | aCollection swap: index with: (random nextInteger: index) ].
	^ aCollection
]
