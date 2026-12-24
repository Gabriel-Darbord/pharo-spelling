"
I make the nodes of a SpellingWordTrie from its words in the order of their letters.

All words with the same start make a node. Until its children are made, a node is a range of the words and the size of their common start. The nodes wait in a queue for this, so that the children of a node follow each other.

- words: the sorted words.
- firsts: the number of the first entry of each word.
- letters, children, numbers: the nodes, as in SpellingWordTrie.
- starts, ends, depths: the range of each node, and the size of the common start.
"
Class {
	#name : 'SpellingWordTrieBuilder',
	#superclass : 'Object',
	#instVars : [
		'words',
		'firsts',
		'letters',
		'children',
		'numbers',
		'starts',
		'ends',
		'depths'
	],
	#category : 'Spelling-Core-Model',
	#package : 'Spelling-Core',
	#tag : 'Model'
}

{ #category : 'instance creation' }
SpellingWordTrieBuilder class >> words: sortedStrings numbers: aCollection [

	^ self new
		  setWords: sortedStrings numbers: aCollection;
		  build;
		  yourself
]

{ #category : 'building' }
SpellingWordTrieBuilder >> addChildrenAt: aDepth from: aStart to: anEnd [
	"Add a node for each letter that the words of this range have at aDepth."

	| first letter last |
	first := aStart.
	[ first <= anEnd ] whileTrue: [
			letter := (words at: first) at: aDepth.
			last := first.
			[ last < anEnd and: [ ((words at: last + 1) at: aDepth) = letter ] ] whileTrue: [ last := last + 1 ].
			self
				addNode: (last = anEnd
						 ifTrue: [ letter asInteger bitOr: SpellingWordTrie lastMark ]
						 ifFalse: [ letter asInteger ])
				depth: aDepth
				from: first
				to: last.
			first := last + 1 ]
]

{ #category : 'building' }
SpellingWordTrieBuilder >> addNode: anInteger depth: aDepth from: aStart to: anEnd [

	letters add: anInteger.
	depths add: aDepth.
	starts add: aStart.
	ends add: anEnd
]

{ #category : 'building' }
SpellingWordTrieBuilder >> build [

	| node |
	self
		addNode: 0
		depth: 0
		from: 1
		to: words size.
	node := 0.
	[ node < letters size ] whileTrue: [
			node := node + 1.
			self finishNode: node ]
]

{ #category : 'accessing' }
SpellingWordTrieBuilder >> children [

	^ children as: WordArray
]

{ #category : 'building' }
SpellingWordTrieBuilder >> finishNode: aNode [
	"A word that ends at this node is the first one of its range."

	| start end depth |
	start := starts at: aNode.
	end := ends at: aNode.
	depth := depths at: aNode.
	(start <= end and: [ (words at: start) size = depth ])
		ifTrue: [
				numbers add: (firsts at: start).
				start := start + 1 ]
		ifFalse: [ numbers add: 0 ].
	start > end ifTrue: [ ^ children add: 0 ].
	children add: letters size + 1.
	self addChildrenAt: depth + 1 from: start to: end
]

{ #category : 'initialization' }
SpellingWordTrieBuilder >> initialize [

	super initialize.
	letters := OrderedCollection new.
	children := OrderedCollection new.
	numbers := OrderedCollection new.
	starts := OrderedCollection new.
	ends := OrderedCollection new.
	depths := OrderedCollection new
]

{ #category : 'accessing' }
SpellingWordTrieBuilder >> letters [

	^ letters as: WordArray
]

{ #category : 'accessing' }
SpellingWordTrieBuilder >> numbers [

	^ numbers as: WordArray
]

{ #category : 'initialization' }
SpellingWordTrieBuilder >> setWords: sortedStrings numbers: aCollection [

	words := sortedStrings.
	firsts := aCollection
]
