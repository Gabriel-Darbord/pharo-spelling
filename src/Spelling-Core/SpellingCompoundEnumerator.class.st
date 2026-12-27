"
I find all the ways to make a compound word, where my superclass is content with the first one.

I note each way that the search finds, and let it go on as if this one were wrong. A word of many short parts can have millions of ways, so I stop after a number of steps.

- compounds: the ways found up to now;
- stepsLeft: how many cuts I still try.
"
Class {
	#name : 'SpellingCompoundEnumerator',
	#superclass : 'SpellingCompoundFinder',
	#instVars : [
		'compounds',
		'stepsLeft'
	],
	#category : 'Spelling-Core-Analysing',
	#package : 'Spelling-Core',
	#tag : 'Analysing'
}

{ #category : 'accessing' }
SpellingCompoundEnumerator class >> maximumSteps [
	"Answer how many cuts of a word I try at most."

	^ 10000
]

{ #category : 'instance creation' }
SpellingCompoundEnumerator class >> rules: aRules words: aWordTable [

	^ self rules: aRules words: aWordTable isBeforeHyphen: false
]

{ #category : 'private' }
SpellingCompoundEnumerator >> compoundsOf: aString [
	"Answer the parts of each compound word that aString can be. The ones with the shortest first part come first."

	^ self copy searchCompoundsOf: aString
]

{ #category : 'private' }
SpellingCompoundEnumerator >> cutsOf: aString upTo: aSize do: aBlock [

	stepsLeft = 0 ifTrue: [ ^ self ].
	stepsLeft := stepsLeft - 1.
	super cutsOf: aString upTo: aSize do: aBlock
]

{ #category : 'private' }
SpellingCompoundEnumerator >> is: aCollection before: anotherCollection [
	"Answer whether the first part of another length is shorter in aCollection."

	1 to: (aCollection size min: anotherCollection size) do: [ :index |
			| size otherSize |
			size := (aCollection at: index) text size.
			otherSize := (anotherCollection at: index) text size.
			size = otherSize ifFalse: [ ^ size < otherSize ] ].
	^ true
]

{ #category : 'private' }
SpellingCompoundEnumerator >> isRight: aCollection by: aFinder [
	"Answer whether these parts also fulfil what my superclass checks when it comes back with the whole word."

	| rest |
	rest := aCollection last text.
	aCollection size - 1 to: 1 by: -1 do: [ :index |
			| part isPair |
			part := aCollection at: index.
			isPair := index = (aCollection size - 1).
			(isPair or: [
					 self
						 allows: part
						 in: aCollection
						 at: index
						 startingWith: rest
						 by: aFinder ]) ifFalse: [ ^ false ].
			rest := part text , rest.
			((isPair not or: [ aFinder checksJoints ]) and: [ self isWrittenApart: rest ]) ifTrue: [ ^ false ] ].
	^ true
]

{ #category : 'private' }
SpellingCompoundEnumerator >> partOf: aString before: anotherString after: aCollection by: aFinder [
	"A refused part does not hide the other analyses either."

	^ (super
		   partOf: aString
		   before: anotherString
		   after: aCollection
		   by: aFinder) ifNotNil: [ :part | part isRefused ifFalse: [ part ] ]
]

{ #category : 'private' }
SpellingCompoundEnumerator >> restOf: aString after: aCollection by: aFinder [
	"The ends of the word that lead to nothing are not remembered, because each search seems to lead to nothing."

	^ self
		  chainOf: aString
		  after: aCollection
		  takingPairs: true
		  chains: true
		  by: { aFinder }
]

{ #category : 'private' }
SpellingCompoundEnumerator >> searchCompoundsOf: aString [

	compounds := OrderedCollection new.
	stepsLeft := self class maximumSteps.
	self searchCompoundOf: aString.
	^ compounds sorted: [ :a :b | self is: a before: b ]
]

{ #category : 'private' }
SpellingCompoundEnumerator >> setRules: aRules words: aWordTable isBeforeHyphen: aBoolean [

	super setRules: aRules words: aWordTable isBeforeHyphen: aBoolean.
	partFinders do: [ :each | each beThorough ]
]

{ #category : 'private' }
SpellingCompoundEnumerator >> stopsAt: aString after: anotherString by: aFinder [
	"A forbidden last part is a reason to refuse the word, but not to hide its other analyses."

	^ false
]

{ #category : 'private' }
SpellingCompoundEnumerator >> takes: aCollection by: aFinder [
	"Note these parts, and answer false to let the search go on."

	((super takes: aCollection by: aFinder) and: [ self isRight: aCollection by: aFinder ]) ifTrue: [ compounds add: aCollection ].
	^ false
]
