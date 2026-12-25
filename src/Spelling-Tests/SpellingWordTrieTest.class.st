"
I test that a compact trie answers the same entries as the table of words that it is made from.
"
Class {
	#name : 'SpellingWordTrieTest',
	#superclass : 'SpellingTestCase',
	#category : 'Spelling-Tests-Core',
	#package : 'Spelling-Tests',
	#tag : 'Core'
}

{ #category : 'tests' }
SpellingWordTrieTest >> testEntries [

	| trie |
	trie := self trieOf: #( 'word' 'wo' 'sword' 'w\u00f6rd' 'wo\u0159d' ).
	self assert: (trie at: 'word') word equals: 'word'.
	self assert: ((trie at: 'word') hasFlag: 1).
	self assert: ((trie at: 'wo') hasFlag: 2).
	self assert: ((trie at: (self text: 'w\u00f6rd')) hasFlag: 4).
	self assert: ((trie at: (self text: 'wo\u0159d')) hasFlag: 5).
	#( 'wor' 'words' '' 'x' ) do: [ :each | self assert: (trie at: each) isNil ].
	self assert: trie size equals: 5
]

{ #category : 'tests' }
SpellingWordTrieTest >> testEnumeration [

	| words |
	words := OrderedCollection new.
	(self trieOf: #( 'b' 'ab' 'a' 'abc' 'a' )) do: [ :each | words add: each word ].
	self assert: words asArray equals: #( 'a' 'a' 'ab' 'abc' 'b' )
]

{ #category : 'tests' }
SpellingWordTrieTest >> testHomonymsKeepTheirOrder [

	| flags |
	flags := OrderedCollection new.
	((self trieOf: #( 'saw' 'see' 'saw' 'saw' )) at: 'saw') homonymsDo: [ :each |
		flags add: (#( 1 2 3 4 ) detect: [ :flag | each hasFlag: flag ]) ].
	self assert: flags asArray equals: #( 1 3 4 )
]

{ #category : 'tests' }
SpellingWordTrieTest >> testNoWords [

	| trie |
	trie := self trieOf: #(  ).
	self assert: (trie at: 'a') isNil.
	self assert: (trie at: '') isNil.
	self assert: (trie startSizeOf: 'a') equals: 0.
	self assert: trie size equals: 0
]

{ #category : 'tests' }
SpellingWordTrieTest >> testStarts [

	| trie |
	trie := self trieOf: #( 'word' 'sword' ).
	self assert: (trie startSizeOf: 'wording') equals: 4.
	self assert: (trie startSizeOf: 'worse') equals: 3.
	self assert: (trie startSizeOf: 'swo') equals: 3.
	self assert: (trie startSizeOf: 'xword') equals: 0
]

{ #category : 'building' }
SpellingWordTrieTest >> trieOf: aCollection [
	"The words are written as for text:. Each one has the number of its place as a flag."

	| table |
	table := SpellingWordTable new.
	aCollection doWithIndex: [ :each :index |
		table add: (SpellingEntry word: (self text: each) flags: (SpellingFlagSet withAll: { index })) ].
	^ SpellingWordTrie on: table
]
