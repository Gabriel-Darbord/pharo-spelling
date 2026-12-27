"
I find the ways to cut a word into the parts of a compound word, by the rules of a dictionary. The German `Haustürschlüssel` is `Haus`, `tür` and `schlüssel`.

The first two parts are tried alone before longer chains of parts, as Hunspell does. Only for a Hungarian word before a hyphen, each cut is tried in both ways before the next cut. A long word can be cut in very many ways, so I remember the ends of the word that no chain explains.
"
Class {
	#name : 'SpellingCompoundFinder',
	#superclass : 'Object',
	#instVars : [
		'rules',
		'words',
		'wordFinder',
		'partFinders',
		'deadEnds',
		'replacingPatterns',
		'isBeforeHyphen'
	],
	#category : 'Spelling-Core-Checking',
	#package : 'Spelling-Core',
	#tag : 'Checking'
}

{ #category : 'instance creation' }
SpellingCompoundFinder class >> rules: aRules words: aWordTable isBeforeHyphen: aBoolean [
	"A hyphen after the word makes a difference only in Hungarian."

	^ self new
		  setRules: aRules words: aWordTable isBeforeHyphen: aBoolean;
		  yourself
]

{ #category : 'private' }
SpellingCompoundFinder >> allows: aPart before: anotherPart startingWith: aString by: aFinder [
	"Answer whether two parts can stand side by side. aString is all what follows the first one."

	(self hasRefusedCapital: aPart text before: aString by: aFinder) ifTrue: [ ^ false ].
	^ rules compounds patterns noneSatisfy: [ :each | each refuses: aPart before: anotherPart startingWith: aString ]
]

{ #category : 'private' }
SpellingCompoundFinder >> allows: aPart beforeLast: anotherPart after: aPattern by: aFinder [

	aFinder checksJoints ifFalse: [ ^ true ].
	(rules compounds refusesDuplicates and: [ aPart entry = anotherPart entry ]) ifTrue: [ ^ false ].
	^ aPattern
		  ifNil: [
				  self
					  allows: aPart
					  before: anotherPart
					  startingWith: anotherPart text
					  by: aFinder ]
		  ifNotNil: [ aPattern concerns: aPart before: anotherPart ]
]

{ #category : 'private' }
SpellingCompoundFinder >> allows: aPart in: aCollection at: anInteger startingWith: aString by: aFinder [

	| next |
	next := aCollection at: anInteger + 1.
	^ (self
		   allows: aPart
		   before: next
		   startingWith: aString
		   by: aFinder) and: [ (self isWrittenApart: aPart text , next entry word) not ]
]

{ #category : 'initialization' }
SpellingCompoundFinder >> beRemembering [
	"Keep what I find out about the pieces of a word for the next one. This makes a search in many words that are almost the same much faster. Only one process may use me from now on, and the words of the dictionary must not change."

	self forgetDeadEnds.
	partFinders do: [ :each | each beRemembering ]
]

{ #category : 'private' }
SpellingCompoundFinder >> chainOf: aString after: aCollection by: aFinder [
	"Answer the parts of aCollection and two or more parts of aString, or nil. The first of the new parts must fit to the last one of aCollection."

	| left isAllowed |
	left := aCollection last.
	isAllowed := [ :chain |
		             self
			             allows: left
			             in: chain
			             at: aCollection size
			             startingWith: aString
			             by: aFinder ].
	(self restOf: aString after: aCollection by: aFinder) ifNotNil: [ :chain | (isAllowed value: chain) ifTrue: [ ^ chain ] ].
	(self isSimplifiedAfter: left text) ifFalse: [ ^ nil ].
	^ (self restOf: left text last asString , aString after: aCollection by: aFinder) ifNotNil: [ :chain |
		  (isAllowed value: chain) ifTrue: [ chain ] ]
]

{ #category : 'private' }
SpellingCompoundFinder >> chainOf: aString after: aCollection takingPairs: takesPairs chains: takesChains by: finders [
	"Answer the parts of aCollection and those of aString, or nil. A pair is only two parts, a chain is more. A refused part stops the search for another cut, and so does a forbidden word at the end."

	| longest |
	longest := finders inject: 0 into: [ :size :each | size max: (each longestStartOf: aString) ].
	self cutsOf: aString upTo: longest do: [ :left :right :pattern |
			finders do: [ :finder |
					(self
						 partOf: left
						 before: right
						 after: aCollection
						 by: finder) ifNotNil: [ :part |
							| parts |
							(part isRefused or: [ self stopsAt: right after: left by: finder ]) ifTrue: [ ^ nil ].
							parts := aCollection copyWith: part.
							takesPairs ifTrue: [
									(self
										 pairOf: parts
										 and: right
										 after: pattern
										 by: finder) ifNotNil: [ :chain | (finder checksJoints and: [ self isWrittenApart: aString ]) ifFalse: [ ^ chain ] ] ].
							(takesChains and: [ pattern isNil ]) ifTrue: [
								(self chainOf: right after: parts by: finder) ifNotNil: [ :chain | ^ (self refusesChainOf: aString) ifFalse: [ chain ] ] ] ] ] ].
	^ nil
]

{ #category : 'private' }
SpellingCompoundFinder >> compoundOf: aString [
	"Answer the parts that aString is made of, or nil when it is no compound word. A copy of me does the work, so that several processes can ask at the same time, unless I keep what I find."

	^ deadEnds
		  ifNil: [
				  self copy
					  forgetDeadEnds;
					  searchCompoundOf: aString ]
		  ifNotNil: [ self searchCompoundOf: aString ]
]

{ #category : 'private' }
SpellingCompoundFinder >> cutsOf: aString upTo: aSize do: aBlock [
	"Evaluate aBlock with each way to cut aString in two, and the pattern that changed the letters at the joint, if there is one. A simplified triple can leave one letter less for the second part. No first part is longer than aSize, unless a pattern changed it."

	| minimum lastCut patterns |
	minimum := rules compounds minimumLength.
	lastCut := aString size - minimum.
	rules compounds simplifiesTriples ifTrue: [ lastCut := lastCut + 1 min: aString size - 1 ].
	patterns := replacingPatterns select: [ :each | aString includesSubstring: each replacement ].
	patterns ifEmpty: [ lastCut := lastCut min: aSize ].
	minimum to: lastCut do: [ :index |
			index > aSize ifFalse: [ aBlock value: (aString first: index) value: (aString allButFirst: index) value: nil ].
			patterns do: [ :each |
					(each isReplacedIn: aString after: index) ifTrue: [
							aBlock
								value: (aString first: index) , each leftText
								value: each rightText , (aString allButFirst: index + each replacement size)
								value: each ] ] ]
]

{ #category : 'initialization' }
SpellingCompoundFinder >> forgetDeadEnds [

	deadEnds := Set new
]

{ #category : 'private' }
SpellingCompoundFinder >> hasRefusedCapital: aString before: anotherString by: aFinder [

	^ aFinder checksJoints and: [ rules compounds refusesUppercase and: [ self hasUppercase: aString before: anotherString ] ]
]

{ #category : 'private' }
SpellingCompoundFinder >> hasReplacement: aString [
	"Answer whether aString is one of the usual mistakes for a word of the dictionary. As in Hunspell, the lines of REP with `^` or `$` do not count."

	rules suggestions replacements do: [ :each |
			each isAnchored ifFalse: [ each alternativesFor: aString do: [ :other | wordFinder derivationsOf: other do: [ :derivation | ^ true ] ] ] ].
	^ false
]

{ #category : 'private' }
SpellingCompoundFinder >> hasTriple: aString before: anotherString [
	"A pattern of CHECKCOMPOUNDPATTERN can leave a side empty."

	| left right |
	(aString isEmpty or: [ anotherString isEmpty ]) ifTrue: [ ^ false ].
	left := aString last.
	right := anotherString first.
	left = right ifFalse: [ ^ false ].
	^ (aString size > 1 and: [ (aString at: aString size - 1) = left ]) or: [
		  anotherString size > 1 and: [ anotherString second = right ] ]
]

{ #category : 'private' }
SpellingCompoundFinder >> hasUppercase: aString before: anotherString [
	"A pattern of CHECKCOMPOUNDPATTERN can leave a side empty."

	| left right |
	(aString isEmpty or: [ anotherString isEmpty ]) ifTrue: [ ^ false ].
	left := aString last.
	right := anotherString first.
	(left = $- or: [ right = $- ]) ifTrue: [ ^ false ].
	^ left isUppercase or: [ right isUppercase ]
]

{ #category : 'private' }
SpellingCompoundFinder >> isForbidden: aString [
	"Answer whether the dictionary forbids aString, or the word that it comes from. Only the first explanation counts."

	(words at: aString) ifNotNil: [ :entry | ^ entry hasFlag: rules forbiddenFlag ].
	wordFinder affixedDerivationsOf: aString do: [ :derivation | ^ derivation entry hasFlag: rules forbiddenFlag ].
	^ false
]

{ #category : 'private' }
SpellingCompoundFinder >> isPairOfWords: aString [
	"Answer whether the dictionary has aString with a space in it, also as the stem of a longer word."

	2 to: aString size do: [ :index |
			| pair |
			pair := String streamContents: [ :stream |
					        stream
						        next: index - 1 putAll: aString startingAt: 1;
						        space;
						        next: aString size - index + 1 putAll: aString startingAt: index ].
			(words at: pair) ifNotNil: [ ^ true ].
			wordFinder affixedDerivationsOf: pair do: [ :derivation | ^ true ] ].
	^ false
]

{ #category : 'private' }
SpellingCompoundFinder >> isSimplifiedAfter: aString [
	"Answer whether a third letter can be missing after aString, as in the Norwegian `tillate`, which is made of `till` and `late`."

	^ rules compounds simplifiesTriples and: [ aString size > 2 and: [ aString last = (aString at: aString size - 1) ] ]
]

{ #category : 'private' }
SpellingCompoundFinder >> isWrittenApart: aString [
	"Answer whether the dictionary has aString in another form that hides this compound: as two words, or with one of the usual mistakes put right."

	(aString size > 2 and: [ self isPairOfWords: aString ]) ifTrue: [ ^ true ].
	^ rules compounds refusesReplacements and: [ self hasReplacement: aString ]
]

{ #category : 'private' }
SpellingCompoundFinder >> pairOf: aCollection and: aString after: aPattern by: aFinder [
	"Answer the parts of aCollection with aString as the last one, or nil. aPattern is the one that changed the letters at the joint, if there is one."

	| left |
	left := aCollection last.
	aString size < rules compounds minimumLength ifFalse: [
			aFinder lastPartsOf: aString after: aCollection do: [ :part |
					(self
						 allows: left
						 beforeLast: part
						 after: aPattern
						 by: aFinder) ifTrue: [
							| parts |
							parts := aCollection copyWith: part.
							(self takes: parts by: aFinder) ifTrue: [ ^ parts ] ] ] ].
	(self isSimplifiedAfter: left text) ifFalse: [ ^ nil ].
	aFinder lastPartsOf: left text last asString , aString after: aCollection do: [ :part |
			| parts |
			parts := aCollection copyWith: part.
			(self takes: parts by: aFinder) ifTrue: [ ^ parts ] ].
	^ nil
]

{ #category : 'private' }
SpellingCompoundFinder >> partOf: aString before: anotherString after: aCollection by: aFinder [

	^ (aFinder checksJoints and: [ rules compounds refusesTriples and: [ self hasTriple: aString before: anotherString ] ]) ifFalse: [
		  aFinder partOf: aString after: aCollection ]
]

{ #category : 'private' }
SpellingCompoundFinder >> refusesChainOf: aString [
	"Answer whether aString cannot be three parts or more. As in Hunspell, a forbidden word can still be two parts, also as the end of a longer word."

	^ (self isWrittenApart: aString) or: [ self isForbidden: aString ]
]

{ #category : 'private' }
SpellingCompoundFinder >> restOf: aString after: aCollection by: aFinder [
	"Answer the parts of aCollection and two or more parts of aString, or nil."

	| key |
	key := aFinder keyFor: aString after: aCollection.
	(deadEnds includes: key) ifTrue: [ ^ nil ].
	^ (self
		   chainOf: aString
		   after: aCollection
		   takingPairs: true
		   chains: true
		   by: { aFinder }) ifNil: [
			  deadEnds add: key.
			  nil ]
]

{ #category : 'private' }
SpellingCompoundFinder >> searchCompoundOf: aString [
	"The first cut that works decides."

	isBeforeHyphen ifTrue: [ ^ self searchCompoundOf: aString takingPairs: true chains: true ].
	^ (self searchCompoundOf: aString takingPairs: true chains: false) ifNil: [
		  self searchCompoundOf: aString takingPairs: false chains: true ]
]

{ #category : 'private' }
SpellingCompoundFinder >> searchCompoundOf: aString takingPairs: takesPairs chains: takesChains [

	^ self
		  chainOf: aString
		  after: #(  )
		  takingPairs: takesPairs
		  chains: takesChains
		  by: partFinders
]

{ #category : 'private' }
SpellingCompoundFinder >> setRules: aRules words: aWordTable isBeforeHyphen: aBoolean [
	"Without a flag for the first part, only the sequences of COMPOUNDRULE make compound words."

	rules := aRules.
	words := aWordTable.
	isBeforeHyphen := aBoolean.
	wordFinder := SpellingDerivationFinder rules: rules words: words.
	replacingPatterns := rules compounds patterns select: [ :each | each hasReplacement ].
	partFinders := OrderedCollection new.
	rules compounds hasPlaces ifTrue: [ partFinders add: (SpellingCompoundPlaces rules: rules words: words isBeforeHyphen: aBoolean) ].
	rules compounds sequences ifNotEmpty: [ partFinders add: (SpellingCompoundSequences rules: rules words: words) ]
]

{ #category : 'private' }
SpellingCompoundFinder >> stopsAt: aString after: anotherString by: aFinder [
	"Answer whether aString is a forbidden last part, so that no other cut is worth a try. A capital that cannot stand at the joint is seen before."

	^ (self hasRefusedCapital: anotherString before: aString by: aFinder) not and: [ aFinder isForbiddenAtEnd: aString ]
]

{ #category : 'private' }
SpellingCompoundFinder >> takes: aCollection by: aFinder [
	"Answer whether the search ends with these parts."

	^ aFinder allowsAll: aCollection
]
