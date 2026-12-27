"
I collect suggestions in the order they are found. I hold no text twice, and no more texts than my limit.
"
Class {
	#name : 'SpellingSuggestionList',
	#superclass : 'Object',
	#instVars : [
		'texts',
		'limit',
		'hasGood',
		'hasRelated',
		'hasCompounds'
	],
	#category : 'Spelling-Core-Suggesting',
	#package : 'Spelling-Core',
	#tag : 'Suggesting'
}

{ #category : 'accessing' }
SpellingSuggestionList class >> maximumSize [
	"Answer how many suggestions Hunspell gives at most."

	^ 15
]

{ #category : 'adding' }
SpellingSuggestionList >> add: aString [
	"Add aString at the end, unless I hold it or I am full."

	(self isFull or: [ texts includes: aString ]) ifFalse: [ texts add: aString ].
	^ aString
]

{ #category : 'adding' }
SpellingSuggestionList >> add: aString ifAcceptedBy: aJudge [
	"Add aString when it is a new one that aJudge accepts."

	(self isFull or: [ texts includes: aString ]) ifTrue: [ ^ self ].
	(aJudge accepts: aString) ifTrue: [ texts add: aString ]
]

{ #category : 'adding' }
SpellingSuggestionList >> addFirst: aString [
	"Put aString before the others. The last one leaves when I hold too many."

	texts remove: aString ifAbsent: [ self isFull ifTrue: [ texts removeLast ] ].
	^ texts addFirst: aString
]

{ #category : 'adding' }
SpellingSuggestionList >> beGood [
	"One of my texts explains the mistake so well that no guess is needed."

	hasGood := true
]

{ #category : 'testing' }
SpellingSuggestionList >> hasCompounds [

	^ hasCompounds
]

{ #category : 'adding' }
SpellingSuggestionList >> hasCompounds: aBoolean [
	"Remember whether the last form of the word that was tried gave compound words, or words that compounds are made of."

	hasCompounds := aBoolean
]

{ #category : 'adding' }
SpellingSuggestionList >> hasRelated: aBoolean [
	"Remember whether the last form of the word that was tried has a suggestion made with MAP."

	hasRelated := aBoolean
]

{ #category : 'testing' }
SpellingSuggestionList >> holdsPartOf: aString [
	"Answer whether one of my texts stands somewhere in aString."

	^ texts anySatisfy: [ :each | aString includesSubstring: each ]
]

{ #category : 'initialization' }
SpellingSuggestionList >> initialize [

	super initialize.
	texts := OrderedCollection new.
	limit := self class maximumSize.
	hasGood := hasRelated := hasCompounds := false
]

{ #category : 'testing' }
SpellingSuggestionList >> isFull [

	^ texts size >= limit
]

{ #category : 'testing' }
SpellingSuggestionList >> isGood [

	^ hasGood or: [ hasRelated ]
]

{ #category : 'testing' }
SpellingSuggestionList >> isNotEmpty [

	^ texts isNotEmpty
]

{ #category : 'testing' }
SpellingSuggestionList >> needsSimilarWords [
	"Answer whether my texts explain the mistake so badly that words which only look like the wrong one are worth a search."

	^ (self isGood or: [ hasCompounds ]) not
]

{ #category : 'removing' }
SpellingSuggestionList >> removeAll [

	texts removeAll
]

{ #category : 'adding' }
SpellingSuggestionList >> replaceAll: aBlock with: anotherBlock [
	"Replace each text for which aBlock answers another one, and put the new ones first. When anotherBlock refuses the new one, the text goes away."

	texts copy do: [ :each |
			(aBlock value: each) ifNotNil: [ :text |
					texts remove: each.
					(anotherBlock value: text) ifNotNil: [ :right | texts addFirst: right ] ] ]
]

{ #category : 'accessing' }
SpellingSuggestionList >> size [

	^ texts size
]

{ #category : 'accessing' }
SpellingSuggestionList >> texts [

	^ texts
]

{ #category : 'accessing' }
SpellingSuggestionList >> texts: aCollection [

	texts := aCollection asOrderedCollection
]
