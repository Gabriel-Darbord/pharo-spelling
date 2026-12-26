"
I find the parts of a compound word by the flags for their place: COMPOUNDFLAG for all places, and COMPOUNDBEGIN, COMPOUNDMIDDLE and COMPOUNDEND for one of them.
"
Class {
	#name : 'SpellingCompoundPlaces',
	#superclass : 'Object',
	#instVars : [
		'firstFinder',
		'middleFinder',
		'lastFinder',
		'counter',
		'isThorough'
	],
	#category : 'Spelling-Core-Checking',
	#package : 'Spelling-Core',
	#tag : 'Checking'
}

{ #category : 'instance creation' }
SpellingCompoundPlaces class >> rules: aRules words: aWordTable isBeforeHyphen: aBoolean [

	^ self new
		  setRules: aRules words: aWordTable isBeforeHyphen: aBoolean;
		  yourself
]

{ #category : 'testing' }
SpellingCompoundPlaces >> allowsAll: aCollection [
	"Answer whether the parts in aCollection are not too many."

	^ counter allows: aCollection
]

{ #category : 'initialization' }
SpellingCompoundPlaces >> beRemembering [

	firstFinder beRemembering.
	middleFinder beRemembering
]

{ #category : 'initialization' }
SpellingCompoundPlaces >> beThorough [
	"Find each way to explain the last part, and not only the first ones."

	isThorough := true
]

{ #category : 'testing' }
SpellingCompoundPlaces >> checksJoints [
	"Answer whether the rules for two neighbours, such as CHECKCOMPOUNDDUP, are for my compound words too."

	^ true
]

{ #category : 'initialization' }
SpellingCompoundPlaces >> initialize [

	super initialize.
	isThorough := false
]

{ #category : 'finding' }
SpellingCompoundPlaces >> isForbiddenAtEnd: aString [
	"Answer whether the last part cannot be aString, and no other cut is worth a try."

	^ lastFinder isForbidden: aString
]

{ #category : 'accessing' }
SpellingCompoundPlaces >> keyFor: aString after: aCollection [
	"Answer an object for all what decides whether aString can follow the parts of aCollection."

	^ (counter countOf: aCollection) ifNil: [ aString ] ifNotNil: [ :count | count copyWith: aString ]
]

{ #category : 'finding' }
SpellingCompoundPlaces >> lastPartsOf: aString after: aCollection do: aBlock [
	"Evaluate aBlock with each part that aString can be after the parts of aCollection, at the end of the word."

	isThorough
		ifTrue: [ lastFinder allPartsOf: aString do: aBlock ]
		ifFalse: [ lastFinder partsOf: aString do: aBlock ]
]

{ #category : 'finding' }
SpellingCompoundPlaces >> longestStartOf: aString [

	^ firstFinder longestStartOf: aString
]

{ #category : 'finding' }
SpellingCompoundPlaces >> partOf: aString after: aCollection [
	"Answer the part that aString is after the parts of aCollection, before other ones, or nil."

	^ (aCollection isEmpty
		   ifTrue: [ firstFinder ]
		   ifFalse: [ middleFinder ]) partOf: aString
]

{ #category : 'initialization' }
SpellingCompoundPlaces >> setRules: aRules words: aWordTable isBeforeHyphen: aBoolean [

	| finder |
	finder := [ :finderClass :flag :isLast |
		          (finderClass rules: aRules words: aWordTable)
			          setRoleFlag: flag isLast: isLast;
			          yourself ].
	firstFinder := finder
		               value: (aBoolean
				                ifTrue: [ SpellingMovableCompoundPartFinder ]
				                ifFalse: [ SpellingCompoundPartFinder ])
		               value: aRules compounds beginFlag
		               value: false.
	middleFinder := finder value: SpellingCompoundPartFinder value: aRules compounds middleFlag value: false.
	lastFinder := finder value: SpellingCompoundPartFinder value: aRules compounds endFlag value: true.
	counter := SpellingCompoundCounter for: aRules
]
