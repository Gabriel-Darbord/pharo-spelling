"
I find the parts of a compound word by the sequences of flags in COMPOUNDRULE. In the English dictionary, `#*0{` and similar sequences describe `10th` and `122nd`.

Only the last part can have affixes.
"
Class {
	#name : 'SpellingCompoundSequences',
	#superclass : 'SpellingDerivationFinder',
	#instVars : [
		'flags'
	],
	#category : 'Spelling-Core-Checking',
	#package : 'Spelling-Core',
	#tag : 'Checking'
}

{ #category : 'testing' }
SpellingCompoundSequences >> allows: anEntry [

	^ true
]

{ #category : 'testing' }
SpellingCompoundSequences >> allowsAll: aCollection [
	"The limits on the number of words are not for these compound words."

	^ true
]

{ #category : 'private' }
SpellingCompoundSequences >> allowsPrefix: aPrefix [

	^ (aPrefix continuations includes: rules compounds permitFlag) and: [
		  (aPrefix continuations includes: rules compounds forbidFlag) not ]
]

{ #category : 'initialization' }
SpellingCompoundSequences >> beRemembering [
	"My answers depend on the parts before, so they are not worth to be kept."

	
]

{ #category : 'initialization' }
SpellingCompoundSequences >> beThorough [
	"My last part has only one explanation."
]

{ #category : 'testing' }
SpellingCompoundSequences >> checksJoints [
	"Answer whether the rules for two neighbours, such as CHECKCOMPOUNDDUP, are for my compound words too."

	^ false
]

{ #category : 'finding' }
SpellingCompoundSequences >> entriesOf: aCollection with: anEntry [

	^ (aCollection collect: [ :each | each entry ]) copyWith: anEntry
]

{ #category : 'finding' }
SpellingCompoundSequences >> homonymOf: anEntry with: aBlock [
	"Most words have no flag of a sequence, and they are left out at once."

	anEntry homonymsDo: [ :each |
			((each flags flags anySatisfy: [ :flag | flags includes: flag ]) and: [
				 (each hasFlag: rules needAffixFlag) not and: [ aBlock value: each ] ]) ifTrue: [ ^ each ] ].
	^ nil
]

{ #category : 'finding' }
SpellingCompoundSequences >> isEnd: anEntry after: aCollection [

	| entries |
	entries := self entriesOf: aCollection with: anEntry.
	^ rules compounds sequences anySatisfy: [ :each | each describes: entries ]
]

{ #category : 'finding' }
SpellingCompoundSequences >> isForbiddenAtEnd: aString [

	^ false
]

{ #category : 'accessing' }
SpellingCompoundSequences >> keyFor: aString after: aCollection [
	"Answer an object for all what decides whether aString can follow the parts of aCollection."

	| entries |
	entries := aCollection collect: [ :each | each entry ].
	^ (rules compounds sequences collect: [ :each | each positionsAfter: entries ] as: Array) copyWith: aString
]

{ #category : 'finding' }
SpellingCompoundSequences >> lastPartsOf: aString after: aCollection do: aBlock [
	"Evaluate aBlock with each part that aString can be after the parts of aCollection, at the end of the word."

	(words at: aString) ifNotNil: [ :first |
			(self homonymOf: first with: [ :each | self isEnd: each after: aCollection ]) ifNotNil: [ :entry |
				aBlock value: (SpellingCompoundPart text: aString derivation: (SpellingDerivation entry: entry)) ] ].
	self affixedDerivationsOf: aString do: [ :each |
		(self isEnd: each entry after: aCollection) ifTrue: [ ^ aBlock value: (SpellingCompoundPart text: aString derivation: each) ] ]
]

{ #category : 'finding' }
SpellingCompoundSequences >> longestStartOf: aString [
	"Before the last part, only words without affixes can stand."

	^ words startSizeOf: aString
]

{ #category : 'finding' }
SpellingCompoundSequences >> partOf: aString after: aCollection [
	"Answer the part that aString is after the parts of aCollection, before other ones, or nil."

	| entry |
	entry := words at: aString.
	(entry isNil or: [ entry hasFlag: rules compounds forbidFlag ]) ifTrue: [ ^ nil ].
	entry := self homonymOf: entry with: [ :each |
			         | entries |
			         entries := self entriesOf: aCollection with: each.
			         rules compounds sequences anySatisfy: [ :sequence | sequence canStartWith: entries ] ].
	^ (entry isNil or: [ entry isForCapitals or: [ entry hasFlag: rules forbiddenFlag ] ]) ifFalse: [
		  SpellingCompoundPart text: aString derivation: (SpellingDerivation entry: entry) ]
]

{ #category : 'initialization' }
SpellingCompoundSequences >> setRules: aRules words: aWordTable [

	super setRules: aRules words: aWordTable.
	flags := IdentitySet new.
	aRules compounds sequences do: [ :sequence | sequence elements do: [ :each | flags add: each key ] ]
]
