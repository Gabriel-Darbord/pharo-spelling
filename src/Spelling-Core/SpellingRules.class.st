"
I hold what an affix file says: the affixes, the conversions, the break points and the options. SpellingAffixFileReader fills me.

My accessors are named after what an option does. Each says in its comment, or in the reader's table of options, the keyword of the affix file. The flag of an option that is not set is nil.

- compounds: the SpellingCompoundRules;
- suggestions: the SpellingSuggestionRules;
- readsBackwards: COMPLEXPREFIXES. The whole dictionary is then kept in a mirror, words and affixes written backwards and prefixes in the place of suffixes. So the two levels of suffixes become two levels of prefixes.
"
Class {
	#name : 'SpellingRules',
	#superclass : 'Object',
	#instVars : [
		'encodingName',
		'language',
		'casing',
		'ignoredCharacters',
		'wordCharacters',
		'readsBackwards',
		'strippingAll',
		'checksSharpS',
		'refusesWarned',
		'prefixes',
		'suffixes',
		'inputConversions',
		'outputConversions',
		'breakPoints',
		'needAffixFlag',
		'forbiddenFlag',
		'circumfixFlag',
		'keepCaseFlag',
		'noSuggestFlag',
		'substandardFlag',
		'warnFlag',
		'compounds',
		'suggestions'
	],
	#category : 'Spelling-Core-Model',
	#package : 'Spelling-Core',
	#tag : 'Model'
}

{ #category : 'initialization' }
SpellingRules >> addPrefix: aPrefix [

	prefixes addPrefix: aPrefix
]

{ #category : 'initialization' }
SpellingRules >> addSuffix: aSuffix [

	suffixes addSuffix: aSuffix
]

{ #category : 'accessing' }
SpellingRules >> breakPoints [

	^ breakPoints
]

{ #category : 'accessing' }
SpellingRules >> breakPoints: aCollection [

	breakPoints := aCollection
]

{ #category : 'accessing' }
SpellingRules >> casing [

	^ casing
]

{ #category : 'accessing' }
SpellingRules >> casing: aCasing [

	casing := aCasing
]

{ #category : 'testing' }
SpellingRules >> checksSharpS [

	^ checksSharpS
]

{ #category : 'accessing' }
SpellingRules >> checksSharpS: aBoolean [

	checksSharpS := aBoolean
]

{ #category : 'accessing' }
SpellingRules >> circumfixFlag [

	^ circumfixFlag
]

{ #category : 'accessing' }
SpellingRules >> circumfixFlag: anInteger [

	circumfixFlag := anInteger
]

{ #category : 'accessing' }
SpellingRules >> compounds [

	^ compounds
]

{ #category : 'accessing' }
SpellingRules >> encodingName [

	^ encodingName
]

{ #category : 'accessing' }
SpellingRules >> encodingName: aString [

	encodingName := aString
]

{ #category : 'accessing' }
SpellingRules >> forbiddenFlag [

	^ forbiddenFlag
]

{ #category : 'accessing' }
SpellingRules >> forbiddenFlag: anInteger [

	forbiddenFlag := anInteger
]

{ #category : 'accessing' }
SpellingRules >> ignoredCharacters [

	^ ignoredCharacters
]

{ #category : 'accessing' }
SpellingRules >> ignoredCharacters: aString [

	ignoredCharacters := aString
]

{ #category : 'initialization' }
SpellingRules >> initialize [

	super initialize.
	encodingName := 'ISO8859-1'.
	language := ''.
	casing := SpellingCasing new.
	ignoredCharacters := ''.
	wordCharacters := ''.
	readsBackwards := strippingAll := checksSharpS := refusesWarned := false.
	prefixes := SpellingAffixTree new.
	suffixes := SpellingAffixTree new.
	inputConversions := SpellingConversionTable new.
	outputConversions := SpellingConversionTable new.
	breakPoints := #( '-' '^-' '-$' ) collect: [ :each | SpellingBreakPoint from: each ].
	compounds := SpellingCompoundRules new.
	suggestions := SpellingSuggestionRules new
]

{ #category : 'accessing' }
SpellingRules >> inputConversions [

	^ inputConversions
]

{ #category : 'accessing' }
SpellingRules >> inputConversions: aConversionTable [

	inputConversions := aConversionTable
]

{ #category : 'accessing' }
SpellingRules >> keepCaseFlag [

	^ keepCaseFlag
]

{ #category : 'accessing' }
SpellingRules >> keepCaseFlag: anInteger [

	keepCaseFlag := anInteger
]

{ #category : 'accessing' }
SpellingRules >> language [

	^ language
]

{ #category : 'accessing' }
SpellingRules >> language: aString [

	language := aString
]

{ #category : 'accessing' }
SpellingRules >> needAffixFlag [

	^ needAffixFlag
]

{ #category : 'accessing' }
SpellingRules >> needAffixFlag: anInteger [

	needAffixFlag := anInteger
]

{ #category : 'accessing' }
SpellingRules >> noSuggestFlag [

	^ noSuggestFlag
]

{ #category : 'accessing' }
SpellingRules >> noSuggestFlag: anInteger [

	noSuggestFlag := anInteger
]

{ #category : 'accessing' }
SpellingRules >> outputConversions [

	^ outputConversions
]

{ #category : 'accessing' }
SpellingRules >> outputConversions: aConversionTable [

	outputConversions := aConversionTable
]

{ #category : 'accessing' }
SpellingRules >> prefixes [

	^ prefixes
]

{ #category : 'testing' }
SpellingRules >> readsBackwards [

	^ readsBackwards
]

{ #category : 'accessing' }
SpellingRules >> readsBackwards: aBoolean [

	readsBackwards := aBoolean
]

{ #category : 'testing' }
SpellingRules >> refusesWarned [

	^ refusesWarned
]

{ #category : 'accessing' }
SpellingRules >> refusesWarned: aBoolean [

	refusesWarned := aBoolean
]

{ #category : 'testing' }
SpellingRules >> strippingAll [

	^ strippingAll
]

{ #category : 'accessing' }
SpellingRules >> strippingAll: aBoolean [

	strippingAll := aBoolean
]

{ #category : 'accessing' }
SpellingRules >> substandardFlag [

	^ substandardFlag
]

{ #category : 'accessing' }
SpellingRules >> substandardFlag: anInteger [

	substandardFlag := anInteger
]

{ #category : 'accessing' }
SpellingRules >> suffixes [

	^ suffixes
]

{ #category : 'accessing' }
SpellingRules >> suggestions [

	^ suggestions
]

{ #category : 'accessing' }
SpellingRules >> warnFlag [

	^ warnFlag
]

{ #category : 'accessing' }
SpellingRules >> warnFlag: anInteger [

	warnFlag := anInteger
]

{ #category : 'accessing' }
SpellingRules >> wordCharacters [

	^ wordCharacters
]

{ #category : 'accessing' }
SpellingRules >> wordCharacters: aString [

	wordCharacters := aString
]
