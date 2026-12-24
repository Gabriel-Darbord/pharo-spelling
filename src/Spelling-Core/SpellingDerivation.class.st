"
I say how a word comes from an entry of the dictionary: with a prefix, with a suffix, and with a second suffix after the first one. Each of the three can be missing, which is nil.

For `unhappiness` my entry is `happy`, my prefix `un` and my suffix `ness`.
"
Class {
	#name : 'SpellingDerivation',
	#superclass : 'Object',
	#instVars : [
		'entry',
		'prefix',
		'suffix',
		'outerSuffix'
	],
	#category : 'Spelling-Core-Checking',
	#package : 'Spelling-Core',
	#tag : 'Checking'
}

{ #category : 'instance creation' }
SpellingDerivation class >> entry: anEntry [

	^ self
		  entry: anEntry
		  prefix: nil
		  suffix: nil
		  outerSuffix: nil
]

{ #category : 'instance creation' }
SpellingDerivation class >> entry: anEntry prefix: aPrefix suffix: aSuffix outerSuffix: anotherSuffix [

	^ self new
		  setEntry: anEntry
		  prefix: aPrefix
		  suffix: aSuffix
		  outerSuffix: anotherSuffix;
		  yourself
]

{ #category : 'accessing' }
SpellingDerivation >> entry [

	^ entry
]

{ #category : 'testing' }
SpellingDerivation >> hasFlag: aFlag [
	"Answer whether my entry gives aFlag to the word, or else the affix next to it. With two affixes, that is the suffix."

	| affix |
	(entry hasFlag: aFlag) ifTrue: [ ^ true ].
	affix := suffix ifNil: [ prefix ].
	^ affix isNotNil and: [ affix continuations includes: aFlag ]
]

{ #category : 'testing' }
SpellingDerivation >> isAffixed [

	^ prefix isNotNil or: [ suffix isNotNil ]
]

{ #category : 'testing' }
SpellingDerivation >> isContinuedBy: aFlag [
	"Answer whether an affix next to my stem has aFlag."

	^ {
		  prefix.
		  suffix } anySatisfy: [ :each | each isNotNil and: [ each continuations includes: aFlag ] ]
]

{ #category : 'accessing' }
SpellingDerivation >> lastSuffix [
	"Answer the suffix at the end of the word, or nil."

	^ outerSuffix ifNil: [ suffix ]
]

{ #category : 'accessing' }
SpellingDerivation >> outerSuffix [

	^ outerSuffix
]

{ #category : 'accessing' }
SpellingDerivation >> prefix [

	^ prefix
]

{ #category : 'printing' }
SpellingDerivation >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: { prefix. entry. suffix. outerSuffix };
		nextPut: $)
]

{ #category : 'initialization' }
SpellingDerivation >> setEntry: anEntry prefix: aPrefix suffix: aSuffix outerSuffix: anotherSuffix [

	entry := anEntry.
	prefix := aPrefix.
	suffix := aSuffix.
	outerSuffix := anotherSuffix
]

{ #category : 'accessing' }
SpellingDerivation >> suffix [

	^ suffix
]

{ #category : 'accessing' }
SpellingDerivation >> suffixes [
	"Answer my suffixes, the one next to the stem first."

	^ {
		  suffix.
		  outerSuffix } copyWithout: nil
]
