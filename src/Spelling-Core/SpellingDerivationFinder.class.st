"
I find the derivations of a word: all the ways to take a prefix and up to two suffixes off, so that an entry of the dictionary is left that takes these affixes.

I answer them in the order in which Hunspell does. The order counts, because the first derivation decides whether a word is forbidden, and its stem comes first.
"
Class {
	#name : 'SpellingDerivationFinder',
	#superclass : 'Object',
	#instVars : [
		'rules',
		'words',
		'longest'
	],
	#category : 'Spelling-Core-Checking',
	#package : 'Spelling-Core',
	#tag : 'Checking'
}

{ #category : 'instance creation' }
SpellingDerivationFinder class >> rules: aRules words: aWordTable [

	^ self new
		  setRules: aRules words: aWordTable;
		  yourself
]

{ #category : 'finding' }
SpellingDerivationFinder >> affixedDerivationsOf: aWord do: aBlock [

	self prefixedDerivationsOf: aWord do: aBlock.
	self
		derivationsOf: aWord
		prefix: nil
		outerSuffix: nil
		do: aBlock.
	self twiceSuffixedDerivationsOf: aWord prefix: nil do: aBlock.
	self
		prefixesOf: aWord
		do: [ :prefix :stem | prefix crossesOver ifTrue: [ self twiceSuffixedDerivationsOf: stem prefix: prefix do: aBlock ] ]
]

{ #category : 'testing' }
SpellingDerivationFinder >> allows: anEntry [

	^ (anEntry hasFlag: rules compounds onlyInsideFlag) not
]

{ #category : 'testing' }
SpellingDerivationFinder >> allowsAlone: anEntry [
	"Answer whether anEntry can be a word without any affix."

	^ (self allows: anEntry) and: [ (anEntry hasFlag: rules needAffixFlag) not ]
]

{ #category : 'testing' }
SpellingDerivationFinder >> allowsDerivation: aDerivation [
	"Answer whether I would find aDerivation in the word that it makes. The affixes are known to fit to the letters."

	| prefix |
	prefix := aDerivation prefix.
	aDerivation isAffixed ifFalse: [ ^ self allowsAlone: aDerivation entry ].
	aDerivation suffix ifNil: [ ^ (self allowsPrefix: prefix) and: [ self allowsLonePrefix: prefix of: aDerivation entry ] ].
	(prefix isNil or: [ prefix crossesOver ]) ifFalse: [ ^ false ].
	(aDerivation outerSuffix
		 ifNil: [ prefix isNil or: [ self allowsPrefix: prefix ] ]
		 ifNotNil: [ :outer | self allowsOuterSuffix: outer after: prefix ]) ifFalse: [ ^ false ].
	^ self allowsSuffixesOf: aDerivation
]

{ #category : 'testing' }
SpellingDerivationFinder >> allowsLonePrefix: aPrefix of: anEntry [

	^ (anEntry hasFlag: aPrefix flag) and: [ (self needsSuffix: aPrefix) not ]
]

{ #category : 'private' }
SpellingDerivationFinder >> allowsOuterSuffix: aSuffix after: aPrefix [

	^ (rules areContinued: aSuffix flag) and: [ aPrefix isNil or: [ aSuffix crossesOver ] ]
]

{ #category : 'private' }
SpellingDerivationFinder >> allowsPrefix: aPrefix [

	^ self isAllowedHere: aPrefix before: nil
]

{ #category : 'private' }
SpellingDerivationFinder >> allowsSuffix: aSuffix after: aPrefix before: anOuterSuffix [

	| continuations |
	(self isAllowedHere: aSuffix before: anOuterSuffix) ifFalse: [ ^ false ].
	(self isCircumfix: aSuffix) = (self isCircumfix: aPrefix) ifFalse: [ ^ false ].
	(aPrefix isNil or: [ aSuffix crossesOver ]) ifFalse: [ ^ false ].
	continuations := aSuffix continuations.
	anOuterSuffix ifNotNil: [ ^ continuations includes: anOuterSuffix flag ].
	^ ((continuations includes: rules needAffixFlag) and: [
		   aPrefix isNil or: [ aPrefix continuations includes: rules needAffixFlag ] ]) not
]

{ #category : 'testing' }
SpellingDerivationFinder >> allowsSuffixesOf: aDerivation [

	| entry partner |
	entry := aDerivation entry.
	partner := self partnerOf: aDerivation prefix before: aDerivation outerSuffix.
	^ (self allowsSuffix: aDerivation suffix after: partner before: aDerivation outerSuffix) and: [
		  (self allows: entry) and: [ self does: entry take: aDerivation suffix after: partner ] ]
]

{ #category : 'finding' }
SpellingDerivationFinder >> derivationsOf: aWord do: aBlock [
	"Evaluate aBlock with each derivation of aWord, in the order of Hunspell."

	self entriesOf: aWord do: [ :entry | (self allowsAlone: entry) ifTrue: [ aBlock value: (SpellingDerivation entry: entry) ] ].
	self affixedDerivationsOf: aWord do: aBlock
]

{ #category : 'testing' }
SpellingDerivationFinder >> derivationsOf: aStem prefix: aPrefix do: aBlock [
	"Evaluate aBlock with the derivations of a word that has only a prefix."

	(self needsSuffix: aPrefix) ifTrue: [ ^ self ].
	self entriesOf: aStem do: [ :entry |
			(entry hasFlag: aPrefix flag) ifTrue: [
					aBlock value: (SpellingDerivation
							 entry: entry
							 prefix: aPrefix
							 suffix: nil
							 outerSuffix: nil) ] ]
]

{ #category : 'testing' }
SpellingDerivationFinder >> derivationsOf: aWord prefix: aPrefix outerSuffix: anOuterSuffix do: aBlock [
	"Evaluate aBlock with the derivations of a word from which a prefix and a last suffix are already taken off, and that has one more suffix. Both can be nil. A suffix is of no use when the letters before it are not the start of a stem."

	| partner shortest |
	shortest := aWord size - (words startSizeOf: aWord).
	shortest > longest ifTrue: [ ^ self ].
	partner := self partnerOf: aPrefix before: anOuterSuffix.
	rules suffixes suffixesOf: aWord do: [ :suffix |
			(suffix text size >= shortest and: [ self allowsSuffix: suffix after: partner before: anOuterSuffix ]) ifTrue: [
					(suffix stemOf: aWord) ifNotNil: [ :stem |
							self entriesOf: stem do: [ :entry |
									((self allows: entry) and: [ self does: entry take: suffix after: partner ]) ifTrue: [
											aBlock value: (SpellingDerivation
													 entry: entry
													 prefix: aPrefix
													 suffix: suffix
													 outerSuffix: anOuterSuffix) ] ] ] ] ]
]

{ #category : 'private' }
SpellingDerivationFinder >> does: anEntry take: aSuffix after: aPrefix [
	"Answer whether the flags of anEntry ask for these affixes. An affix can also ask for the one of the other side."

	((anEntry hasFlag: aSuffix flag) or: [ aPrefix isNotNil and: [ aPrefix continuations includes: aSuffix flag ] ]) ifFalse: [
		^ false ].
	^ aPrefix isNil or: [ (anEntry hasFlag: aPrefix flag) or: [ aSuffix continuations includes: aPrefix flag ] ]
]

{ #category : 'private' }
SpellingDerivationFinder >> entriesOf: aWord do: aBlock [

	(words at: aWord) ifNotNil: [ :entry | entry homonymsDo: aBlock ]
]

{ #category : 'testing' }
SpellingDerivationFinder >> isAllowedHere: anAffix before: anOuterSuffix [
	"Answer whether anAffix can stand in this kind of word."

	^ (self isOnlyInside: anAffix) not
]

{ #category : 'private' }
SpellingDerivationFinder >> isCircumfix: anAffix [

	^ anAffix isNotNil and: [ anAffix continuations includes: rules circumfixFlag ]
]

{ #category : 'testing' }
SpellingDerivationFinder >> isOnlyInside: anAffix [
	"Answer whether anAffix is only for the inside of compound words."

	^ anAffix continuations includes: rules compounds onlyInsideFlag
]

{ #category : 'testing' }
SpellingDerivationFinder >> needsSuffix: aPrefix [

	^ (aPrefix continuations includes: rules needAffixFlag) or: [ self isCircumfix: aPrefix ]
]

{ #category : 'testing' }
SpellingDerivationFinder >> partnerOf: aPrefix before: anOuterSuffix [
	"Answer the prefix that the first suffix has to do with, or nil. When the last suffix asks for the prefix, the first one has nothing to do with it."

	^ (anOuterSuffix isNotNil and: [ aPrefix isNotNil and: [ anOuterSuffix continuations includes: aPrefix flag ] ]) ifFalse: [
		  aPrefix ]
]

{ #category : 'finding' }
SpellingDerivationFinder >> prefixedDerivationsOf: aWord do: aBlock [
	"Evaluate aBlock with the derivations of aWord that have a prefix and at most one suffix."

	self prefixesOf: aWord do: [ :prefix :stem |
			(self allowsPrefix: prefix) ifTrue: [
					self derivationsOf: stem prefix: prefix do: aBlock.
					prefix crossesOver ifTrue: [
							self
								derivationsOf: stem
								prefix: prefix
								outerSuffix: nil
								do: aBlock ] ] ]
]

{ #category : 'private' }
SpellingDerivationFinder >> prefixesOf: aWord do: aBlock [
	"Evaluate aBlock with each prefix that aWord can have, and with what is left without it."

	rules prefixes prefixesOf: aWord do: [ :prefix | (prefix stemOf: aWord) ifNotNil: [ :stem | aBlock value: prefix value: stem ] ]
]

{ #category : 'initialization' }
SpellingDerivationFinder >> setRules: aRules words: aWordTable [

	rules := aRules.
	words := aWordTable.
	longest := 0.
	rules suffixes do: [ :each | longest := longest max: each text size ]
]

{ #category : 'private' }
SpellingDerivationFinder >> twiceSuffixedDerivationsOf: aWord prefix: aPrefix do: aBlock [

	| shortest |
	shortest := aWord size - (words startSizeOf: aWord) - longest.
	shortest > longest ifTrue: [ ^ self ].
	rules suffixes suffixesOf: aWord do: [ :outer |
			(outer text size >= shortest and: [ self allowsOuterSuffix: outer after: aPrefix ]) ifTrue: [
					(outer stemOf: aWord) ifNotNil: [ :stem |
							self
								derivationsOf: stem
								prefix: aPrefix
								outerSuffix: outer
								do: aBlock ] ] ]
]
