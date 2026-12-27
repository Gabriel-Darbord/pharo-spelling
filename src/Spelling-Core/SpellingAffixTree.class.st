"
I find the affixes a word may have, from the letters at its start or at its end.

I am a node of a tree: a path of characters leads to the affixes with this text. Prefixes are read from the start of the word, suffixes from its end. The shortest affixes come first, and those with the same text come in the reverse order of the file, as in Hunspell.
"
Class {
	#name : 'SpellingAffixTree',
	#superclass : 'Object',
	#instVars : [
		'characters',
		'children',
		'affixes'
	],
	#category : 'Spelling-Core-Model',
	#package : 'Spelling-Core',
	#tag : 'Model'
}

{ #category : 'adding' }
SpellingAffixTree >> addFirst: anAffix [

	affixes := { anAffix } , affixes
]

{ #category : 'adding' }
SpellingAffixTree >> addPrefix: aPrefix [

	| node |
	node := self.
	aPrefix text do: [ :each | node := node childFor: each ].
	node addFirst: aPrefix
]

{ #category : 'adding' }
SpellingAffixTree >> addSuffix: aSuffix [

	| node |
	node := self.
	aSuffix text reverseDo: [ :each | node := node childFor: each ].
	node addFirst: aSuffix
]

{ #category : 'accessing' }
SpellingAffixTree >> affixes [

	^ affixes
]

{ #category : 'private' }
SpellingAffixTree >> childAt: aCharacter [

	| index |
	index := characters indexOf: aCharacter.
	^ index = 0 ifFalse: [ children at: index ]
]

{ #category : 'private' }
SpellingAffixTree >> childFor: aCharacter [
	"Answer the node this character leads to, a new one when there is none."

	^ (self childAt: aCharacter) ifNil: [
			  characters := characters copyWith: aCharacter.
			  children := children copyWith: self class new.
			  children last ]
]

{ #category : 'enumerating' }
SpellingAffixTree >> do: aBlock [
	"Evaluate aBlock with every affix in the tree."

	affixes do: aBlock.
	children do: [ :each | each do: aBlock ]
]

{ #category : 'initialization' }
SpellingAffixTree >> initialize [

	super initialize.
	characters := ''.
	children := #(  ).
	affixes := #(  )
]

{ #category : 'enumerating' }
SpellingAffixTree >> prefixesOf: aWord do: aBlock [
	"Evaluate aBlock with each prefix whose text aWord starts with."

	| node |
	node := self.
	node affixes do: aBlock.
	1 to: aWord size do: [ :index |
			node := (node childAt: (aWord at: index)) ifNil: [ ^ self ].
			node affixes do: aBlock ]
]

{ #category : 'enumerating' }
SpellingAffixTree >> suffixesOf: aWord do: aBlock [
	"Evaluate aBlock with each suffix whose text aWord ends with."

	| node |
	node := self.
	node affixes do: aBlock.
	aWord size to: 1 by: -1 do: [ :index |
			node := (node childAt: (aWord at: index)) ifNil: [ ^ self ].
			node affixes do: aBlock ]
]
