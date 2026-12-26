"
I hold the options of an affix file about compound words: how short a part may be, how many parts there may be, which flags allow a word at the start, in the middle or at the end, and what is refused where two parts meet.

- patterns: the SpellingBoundaryPattern of CHECKCOMPOUNDPATTERN;
- sequences: the SpellingCompoundSequence of COMPOUNDRULE;
- maximumSyllables, vowels and syllableFlags: the special rules of Hungarian.
"
Class {
	#name : 'SpellingCompoundRules',
	#superclass : 'Object',
	#instVars : [
		'minimumLength',
		'maximumWords',
		'anywhereFlag',
		'beginFlag',
		'middleFlag',
		'endFlag',
		'onlyInsideFlag',
		'permitFlag',
		'forbidFlag',
		'rootFlag',
		'forceUppercaseFlag',
		'allowsMoreSuffixes',
		'refusesDuplicates',
		'refusesReplacements',
		'refusesUppercase',
		'refusesTriples',
		'simplifiesTriples',
		'patterns',
		'sequences',
		'maximumSyllables',
		'vowels',
		'syllableFlags'
	],
	#category : 'Spelling-Core-Model',
	#package : 'Spelling-Core',
	#tag : 'Model'
}

{ #category : 'testing' }
SpellingCompoundRules >> allowCompounds [
	"Answer whether the dictionary makes compound words at all."

	^ self hasPlaces or: [ sequences isNotEmpty ]
]

{ #category : 'testing' }
SpellingCompoundRules >> allowsMoreSuffixes [

	^ allowsMoreSuffixes
]

{ #category : 'accessing' }
SpellingCompoundRules >> allowsMoreSuffixes: aBoolean [

	allowsMoreSuffixes := aBoolean
]

{ #category : 'accessing' }
SpellingCompoundRules >> anywhereFlag [

	^ anywhereFlag
]

{ #category : 'accessing' }
SpellingCompoundRules >> anywhereFlag: anInteger [

	anywhereFlag := anInteger
]

{ #category : 'accessing' }
SpellingCompoundRules >> beginFlag [

	^ beginFlag
]

{ #category : 'accessing' }
SpellingCompoundRules >> beginFlag: anInteger [

	beginFlag := anInteger
]

{ #category : 'accessing' }
SpellingCompoundRules >> endFlag [

	^ endFlag
]

{ #category : 'accessing' }
SpellingCompoundRules >> endFlag: anInteger [

	endFlag := anInteger
]

{ #category : 'accessing' }
SpellingCompoundRules >> forbidFlag [

	^ forbidFlag
]

{ #category : 'accessing' }
SpellingCompoundRules >> forbidFlag: anInteger [

	forbidFlag := anInteger
]

{ #category : 'accessing' }
SpellingCompoundRules >> forceUppercaseFlag [

	^ forceUppercaseFlag
]

{ #category : 'accessing' }
SpellingCompoundRules >> forceUppercaseFlag: anInteger [

	forceUppercaseFlag := anInteger
]

{ #category : 'testing' }
SpellingCompoundRules >> hasPlaces [
	"Answer whether a flag allows a word at the start of a compound word."

	^ anywhereFlag isNotNil or: [ beginFlag isNotNil ]
]

{ #category : 'initialization' }
SpellingCompoundRules >> initialize [

	super initialize.
	minimumLength := 3.
	allowsMoreSuffixes := refusesDuplicates := refusesReplacements := refusesUppercase := refusesTriples := simplifiesTriples := false.
	patterns := OrderedCollection new.
	sequences := OrderedCollection new.
	maximumSyllables := 0.
	vowels := ''.
	syllableFlags := SpellingFlagSet empty
]

{ #category : 'accessing' }
SpellingCompoundRules >> maximumSyllables [

	^ maximumSyllables
]

{ #category : 'accessing' }
SpellingCompoundRules >> maximumSyllables: anInteger [

	maximumSyllables := anInteger
]

{ #category : 'accessing' }
SpellingCompoundRules >> maximumWords [

	^ maximumWords
]

{ #category : 'accessing' }
SpellingCompoundRules >> maximumWords: anInteger [

	maximumWords := anInteger
]

{ #category : 'accessing' }
SpellingCompoundRules >> middleFlag [

	^ middleFlag
]

{ #category : 'accessing' }
SpellingCompoundRules >> middleFlag: anInteger [

	middleFlag := anInteger
]

{ #category : 'accessing' }
SpellingCompoundRules >> minimumLength [

	^ minimumLength
]

{ #category : 'accessing' }
SpellingCompoundRules >> minimumLength: anInteger [
	"A part has at least one letter, so a smaller number means 1, as in Hunspell."

	minimumLength := anInteger max: 1
]

{ #category : 'accessing' }
SpellingCompoundRules >> onlyInsideFlag [

	^ onlyInsideFlag
]

{ #category : 'accessing' }
SpellingCompoundRules >> onlyInsideFlag: anInteger [

	onlyInsideFlag := anInteger
]

{ #category : 'accessing' }
SpellingCompoundRules >> patterns [

	^ patterns
]

{ #category : 'accessing' }
SpellingCompoundRules >> patterns: aCollection [

	patterns := aCollection
]

{ #category : 'accessing' }
SpellingCompoundRules >> permitFlag [

	^ permitFlag
]

{ #category : 'accessing' }
SpellingCompoundRules >> permitFlag: anInteger [

	permitFlag := anInteger
]

{ #category : 'testing' }
SpellingCompoundRules >> refusesDuplicates [

	^ refusesDuplicates
]

{ #category : 'accessing' }
SpellingCompoundRules >> refusesDuplicates: aBoolean [

	refusesDuplicates := aBoolean
]

{ #category : 'testing' }
SpellingCompoundRules >> refusesReplacements [

	^ refusesReplacements
]

{ #category : 'accessing' }
SpellingCompoundRules >> refusesReplacements: aBoolean [

	refusesReplacements := aBoolean
]

{ #category : 'testing' }
SpellingCompoundRules >> refusesTriples [

	^ refusesTriples
]

{ #category : 'accessing' }
SpellingCompoundRules >> refusesTriples: aBoolean [

	refusesTriples := aBoolean
]

{ #category : 'testing' }
SpellingCompoundRules >> refusesUppercase [

	^ refusesUppercase
]

{ #category : 'accessing' }
SpellingCompoundRules >> refusesUppercase: aBoolean [

	refusesUppercase := aBoolean
]

{ #category : 'accessing' }
SpellingCompoundRules >> rootFlag [

	^ rootFlag
]

{ #category : 'accessing' }
SpellingCompoundRules >> rootFlag: anInteger [

	rootFlag := anInteger
]

{ #category : 'accessing' }
SpellingCompoundRules >> sequences [

	^ sequences
]

{ #category : 'accessing' }
SpellingCompoundRules >> sequences: aCollection [

	sequences := aCollection
]

{ #category : 'testing' }
SpellingCompoundRules >> simplifiesTriples [

	^ simplifiesTriples
]

{ #category : 'accessing' }
SpellingCompoundRules >> simplifiesTriples: aBoolean [

	simplifiesTriples := aBoolean
]

{ #category : 'accessing' }
SpellingCompoundRules >> syllableFlags [

	^ syllableFlags
]

{ #category : 'accessing' }
SpellingCompoundRules >> syllableFlags: aFlagSet [

	syllableFlags := aFlagSet
]

{ #category : 'accessing' }
SpellingCompoundRules >> vowels [

	^ vowels
]

{ #category : 'accessing' }
SpellingCompoundRules >> vowels: aString [

	vowels := aString
]
