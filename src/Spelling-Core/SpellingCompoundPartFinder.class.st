"
I find the derivations of a word that is a part of a compound word. One instance of me looks for the first parts, one for the middle parts and one for the last parts, because the dictionary has a flag for each place.

At the edges of the compound word every affix is allowed: a prefix on the first part, a suffix on the last part. Inside, an affix needs the flag of `COMPOUNDPERMITFLAG`.
"
Class {
	#name : 'SpellingCompoundPartFinder',
	#superclass : 'SpellingDerivationFinder',
	#instVars : [
		'roleFlag',
		'isLast',
		'roleFlags',
		'knownParts'
	],
	#category : 'Spelling-Core-Checking',
	#package : 'Spelling-Core',
	#tag : 'Checking'
}

{ #category : 'private' }
SpellingCompoundPartFinder >> affixedDerivationOf: aString [
	"Answer the first derivation with an affix, or nil. The flag of all places goes before the flag of my place."

	roleFlags ifEmpty: [ ^ nil ].
	isLast ifTrue: [
			roleFlags do: [ :flag | self affixedDerivationsOf: aString do: [ :each | (each hasFlag: flag) ifTrue: [ ^ each ] ] ].
			^ nil ].
	self prefixedDerivationsOf: aString do: [ :each | (each hasFlag: roleFlags first) ifTrue: [ ^ each ] ].
	roleFlags do: [ :flag |
			(self suffixedDerivationOf: aString withFlag: flag) ifNotNil: [ :each |
				(flag ~= roleFlag and: [ self isForTheEnd: each suffix ]) ifFalse: [ ^ each ] ] ].
	self prefixedDerivationsOf: aString do: [ :each | (each hasFlag: roleFlags last) ifTrue: [ ^ each ] ].
	^ nil
]

{ #category : 'finding' }
SpellingCompoundPartFinder >> allPartsOf: aString do: aBlock [
	"Evaluate aBlock with each way that aString can be the last part of a compound word."

	((words at: aString) ifNotNil: [ :first | self entryAsWritten: first ]) ifNotNil: [ :entry |
			self partOf: aString derivation: (SpellingDerivation entry: entry) do: aBlock ].
	self affixedDerivationsOf: aString do: [ :each |
			(roleFlags anySatisfy: [ :flag | each hasFlag: flag ]) ifTrue: [ self partOf: aString derivation: each do: aBlock ] ]
]

{ #category : 'testing' }
SpellingCompoundPartFinder >> allows: anEntry [

	^ true
]

{ #category : 'private' }
SpellingCompoundPartFinder >> allowsInside: anAffix [
	"Answer whether anAffix can stand between two parts."

	^ (anAffix continuations includes: rules compounds permitFlag) and: [ (self forbidsCompounds: anAffix) not ]
]

{ #category : 'private' }
SpellingCompoundPartFinder >> allowsPrefix: aPrefix [

	^ isLast not or: [ self allowsInside: aPrefix ]
]

{ #category : 'private' }
SpellingCompoundPartFinder >> allowsSuffix: aSuffix after: aPrefix before: anOuterSuffix [
	"At the end of the word, a suffix that is only for the inside needs a prefix before the stem, or must add nothing. A suffix that forbids compounds cannot stand there before a second suffix, and such a prefix cannot stand there at all."

	isLast ifFalse: [
			^ (anOuterSuffix isNotNil or: [ self allowsInside: aSuffix ]) and: [
				  super allowsSuffix: aSuffix after: aPrefix before: anOuterSuffix ] ].
	(aPrefix isNotNil and: [ self forbidsCompounds: aPrefix ]) ifTrue: [ ^ false ].
	(anOuterSuffix isNotNil and: [ self forbidsCompounds: aSuffix ]) ifTrue: [ ^ false ].
	^ (aPrefix isNotNil or: [ aSuffix text isEmpty or: [ (self isOnlyInside: aSuffix) not ] ]) and: [
		  super allowsSuffix: aSuffix after: aPrefix before: anOuterSuffix ]
]

{ #category : 'initialization' }
SpellingCompoundPartFinder >> beRemembering [
	"Keep each answer. Only one process may use me from now on."

	knownParts := Dictionary new
]

{ #category : 'private' }
SpellingCompoundPartFinder >> canStandHere: anEntry [
	"Answer whether anEntry has a flag for my place."

	^ roleFlags anySatisfy: [ :flag | anEntry hasFlag: flag ]
]

{ #category : 'private' }
SpellingCompoundPartFinder >> entryAsWritten: anEntry [
	"Among homonyms, the first one with the right role is the part."

	anEntry homonymsDo: [ :each | ((self canStandHere: each) and: [ (each hasFlag: rules needAffixFlag) not ]) ifTrue: [ ^ each ] ].
	^ nil
]

{ #category : 'private' }
SpellingCompoundPartFinder >> forbidsCompoundAtEnd: aDerivation [
	"Answer whether aDerivation has a suffix that forbids compounds. As the single affix, it can still be at the end of a compound word."

	^ aDerivation prefix isNotNil and: [ aDerivation suffix isNotNil and: [ self forbidsCompounds: aDerivation suffix ] ]
]

{ #category : 'private' }
SpellingCompoundPartFinder >> forbidsCompounds: anAffix [

	^ anAffix continuations includes: rules compounds forbidFlag
]

{ #category : 'testing' }
SpellingCompoundPartFinder >> isAllowedHere: anAffix before: anOuterSuffix [
	"An affix that is only for the inside of compound words can stand here, but not before a second suffix."

	^ anOuterSuffix isNil or: [ (self isOnlyInside: anAffix) not ]
]

{ #category : 'private' }
SpellingCompoundPartFinder >> isForTheEnd: aSuffix [
	"A suffix with the flag of the last part does not stand at another place, unless it has the flag of that place too."

	^ (aSuffix continuations includes: rules compounds endFlag) and: [ (aSuffix continuations includes: roleFlag) not ]
]

{ #category : 'private' }
SpellingCompoundPartFinder >> isForbidden: aString [
	"Answer whether aString is a forbidden word at my place, or only for words in capitals. It can also be a forbidden word with an affix."

	| derivation |
	derivation := ((words at: aString) ifNotNil: [ :first | self entryAsWritten: first ])
		              ifNil: [ self affixedDerivationOf: aString ]
		              ifNotNil: [ :entry | SpellingDerivation entry: entry ].
	^ derivation isNotNil and: [ self isUnusable: derivation entry ]
]

{ #category : 'private' }
SpellingCompoundPartFinder >> isForbiddenInside: anEntry [
	"Answer whether anEntry can only be the last part."

	^ anEntry hasFlag: rules compounds forbidFlag
]

{ #category : 'private' }
SpellingCompoundPartFinder >> isUnusable: anEntry [
	"Answer whether anEntry is a forbidden word, or a form that is only for words in capitals."

	^ anEntry isForCapitals or: [ anEntry hasFlag: rules forbiddenFlag ]
]

{ #category : 'finding' }
SpellingCompoundPartFinder >> longestStartOf: aString [
	"Answer a size that no part at the start of aString is longer than, unless it is the last one. The search leaves out longer parts. In a part, all letters before the suffix are the start of a stem, or come from a prefix."

	| size |
	size := words startSizeOf: aString.
	self prefixesOf: aString do: [ :prefix :stem | size := size max: aString size - stem size + (words startSizeOf: stem) ].
	^ size + (rules compounds allowsMoreSuffixes
		   ifTrue: [ 2 * longest ]
		   ifFalse: [ longest ])
]

{ #category : 'finding' }
SpellingCompoundPartFinder >> partOf: aString [
	"Answer the part that aString is at my place of a compound word, or nil."

	^ knownParts
		  ifNil: [ self searchPartOf: aString ]
		  ifNotNil: [ knownParts at: aString ifAbsentPut: [ self searchPartOf: aString ] ]
]

{ #category : 'finding' }
SpellingCompoundPartFinder >> partOf: aString derivation: aDerivation do: aBlock [

	(self refuses: aDerivation) ifFalse: [ aBlock value: (SpellingCompoundPart text: aString derivation: aDerivation) ]
]

{ #category : 'finding' }
SpellingCompoundPartFinder >> partsOf: aString do: aBlock [
	"Evaluate aBlock with the entry that aString is at my place of a compound word, and then with the first way to make it with affixes."

	| entry |
	entry := (words at: aString) ifNotNil: [ :first | self entryAsWritten: first ].
	entry ifNotNil: [ self partOf: aString derivation: (SpellingDerivation entry: entry) do: aBlock ].
	(self affixedDerivationOf: aString) ifNotNil: [ :derivation | self partOf: aString derivation: derivation do: aBlock ]
]

{ #category : 'private' }
SpellingCompoundPartFinder >> refuses: aDerivation [
	"The derivation is found already, so that no other one is tried."

	(self isUnusable: aDerivation entry) ifTrue: [ ^ true ].
	^ isLast
		  ifTrue: [ self forbidsCompoundAtEnd: aDerivation ]
		  ifFalse: [ aDerivation isContinuedBy: rules compounds forbidFlag ]
]

{ #category : 'private' }
SpellingCompoundPartFinder >> searchPartOf: aString [
	"The first explanation decides, as in Hunspell. When it is a forbidden word with an affix, answer a refused part."

	| entry derivation |
	entry := words at: aString.
	entry ifNotNil: [
			(self isForbiddenInside: entry) ifTrue: [ ^ nil ].
			entry := self entryAsWritten: entry ].
	derivation := entry ifNil: [ self affixedDerivationOf: aString ] ifNotNil: [ SpellingDerivation entry: entry ].
	derivation ifNil: [ ^ nil ].
	(self refuses: derivation) ifFalse: [ ^ SpellingCompoundPart text: aString derivation: derivation ].
	^ (derivation isAffixed and: [ self isUnusable: derivation entry ]) ifTrue: [
			  (SpellingCompoundPart text: aString derivation: derivation)
				  beRefused;
				  yourself ]
]

{ #category : 'initialization' }
SpellingCompoundPartFinder >> setRoleFlag: aFlag isLast: aBoolean [

	roleFlag := aFlag.
	roleFlags := {
		             rules compounds anywhereFlag.
		             aFlag } copyWithout: nil.
	isLast := aBoolean
]

{ #category : 'private' }
SpellingCompoundPartFinder >> suffixedDerivationOf: aString withFlag: aFlag [

	self
		derivationsOf: aString
		prefix: nil
		outerSuffix: nil
		do: [ :each | (each hasFlag: aFlag) ifTrue: [ ^ each ] ].
	rules compounds allowsMoreSuffixes ifTrue: [
		self twiceSuffixedDerivationsOf: aString prefix: nil do: [ :each | (each hasFlag: aFlag) ifTrue: [ ^ each ] ] ].
	^ nil
]
