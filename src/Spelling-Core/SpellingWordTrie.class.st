"
I hold the words of a dictionary in a compact trie: a tree of letters, in which words that start alike share their first nodes. I need much less memory than a table of words. I also tell how much of a word is the start of a stem, and this saves most of the search for its affixes.

	(SpellingWordTrie on: aWordTable) at: 'cat'

I make an entry only when somebody asks for it, so two answers for one word are equal, but not the same object. I never change.

A node is a number, and its parts are in arrays of integers. The children of a node follow each other in the order of their letters. The node 1 is the root.

- letters: the letter of each node. The last child of a parent also has the bit of `lastMark`.
- children: the first child of each node, or 0.
- numbers: for each node where a word ends, the number of its first entry. Otherwise 0.
- kindNumbers: for each entry, the number of its kind. When a homonym follows, it also has the bit of `lastMark`.
- kinds: an entry without a word for each different pair of flags and description. Most words share both with many others.
"
Class {
	#name : 'SpellingWordTrie',
	#superclass : 'Object',
	#instVars : [
		'letters',
		'children',
		'numbers',
		'kindNumbers',
		'kinds'
	],
	#category : 'Spelling-Core-Model',
	#package : 'Spelling-Core',
	#tag : 'Model'
}

{ #category : 'accessing' }
SpellingWordTrie class >> lastMark [
	"Answer a bit above those of the greatest character."

	^ 16r1000000
]

{ #category : 'instance creation' }
SpellingWordTrie class >> on: aWordTable [

	^ self new
		  setWords: aWordTable;
		  yourself
]

{ #category : 'accessing' }
SpellingWordTrie >> at: aString [
	"Answer the first entry of this word, or nil when there is none."

	| node number |
	node := 1.
	1 to: aString size do: [ :index | (node := self childOf: node at: (aString at: index) asInteger) = 0 ifTrue: [ ^ nil ] ].
	(number := numbers at: node) = 0 ifTrue: [ ^ nil ].
	^ self entryAt: number for: aString
]

{ #category : 'private' }
SpellingWordTrie >> childOf: aNode at: aCodePoint [
	"Answer the child of aNode for this letter, or 0."

	| child letter |
	(child := children at: aNode) = 0 ifTrue: [ ^ 0 ].
	[
		letter := letters at: child.
		(letter bitAnd: 16rFFFFFF) = aCodePoint ifTrue: [ ^ child ].
		letter > 16rFFFFFF ] whileFalse: [ child := child + 1 ].
	^ 0
]

{ #category : 'enumerating' }
SpellingWordTrie >> do: aBlock [
	"Evaluate aBlock with every entry, in the order of the letters. Homonyms follow each other."

	self from: 1 after: '' do: aBlock
]

{ #category : 'private' }
SpellingWordTrie >> entryAt: aNumber for: aString [
	"Answer the entry with this number. Its homonyms have the next numbers."

	| kind entry |
	kind := kindNumbers at: aNumber.
	entry := (kinds at: (kind bitAnd: 16rFFFFFF)) withWord: aString.
	kind > 16rFFFFFF ifTrue: [ entry next: (self entryAt: aNumber + 1 for: aString) ].
	^ entry
]

{ #category : 'private' }
SpellingWordTrie >> from: aNode after: aString do: aBlock [

	| child letter |
	(numbers at: aNode) = 0 ifFalse: [ (self entryAt: (numbers at: aNode) for: aString) homonymsDo: aBlock ].
	(child := children at: aNode) = 0 ifTrue: [ ^ self ].
	[
		letter := letters at: child.
		self from: child after: (aString copyWith: (Character value: (letter bitAnd: 16rFFFFFF))) do: aBlock.
		letter > 16rFFFFFF ] whileFalse: [ child := child + 1 ]
]

{ #category : 'initialization' }
SpellingWordTrie >> setKindsOf: sorted [
	"Give a number to each entry. Answer the number of the first entry of each word."

	| known firsts entryKinds |
	known := Dictionary new.
	firsts := OrderedCollection new: sorted size.
	entryKinds := OrderedCollection new: sorted size.
	sorted do: [ :first |
			firsts add: entryKinds size + 1.
			first homonymsDo: [ :entry |
					| kind |
					kind := known at: (entry withWord: nil) ifAbsentPut: [ known size + 1 ].
					entryKinds add: (entry next ifNil: [ kind ] ifNotNil: [ kind bitOr: self class lastMark ]) ] ].
	kindNumbers := entryKinds as: WordArray.
	kinds := Array new: known size.
	known keysAndValuesDo: [ :kind :number | kinds at: number put: kind ].
	^ firsts
]

{ #category : 'initialization' }
SpellingWordTrie >> setWords: aWordTable [

	| sorted nodes |
	sorted := aWordTable firstEntries sort: [ :a :b | a word < b word ].
	nodes := SpellingWordTrieBuilder words: (sorted collect: [ :each | each word ]) numbers: (self setKindsOf: sorted).
	letters := nodes letters.
	children := nodes children.
	numbers := nodes numbers
]

{ #category : 'accessing' }
SpellingWordTrie >> size [
	"Answer the count of different words."

	^ numbers count: [ :each | each > 0 ]
]

{ #category : 'accessing' }
SpellingWordTrie >> startSizeOf: aString [
	"Answer how many letters at the start of aString are also the start of a word of mine."

	| node |
	node := 1.
	1 to: aString size do: [ :index | (node := self childOf: node at: (aString at: index) asInteger) = 0 ifTrue: [ ^ index - 1 ] ].
	^ aString size
]
