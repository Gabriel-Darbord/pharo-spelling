"
I hold the options of an affix file about suggestions.

- keyboard: KEY, the neighbours on the keyboard;
- triedCharacters: TRY, the letters of the language, the most frequent first;
- replacements: the SpellingReplacement of REP, and those of the `ph:` fields of the words;
- relatedTexts: MAP, collections of texts that are easily confused;
- phonetics: PHONE, a SpellingPhonetics, or nil.
"
Class {
	#name : 'SpellingSuggestionRules',
	#superclass : 'Object',
	#instVars : [
		'keyboard',
		'triedCharacters',
		'maximumCompounds',
		'maximumSimilarWords',
		'maximumDifference',
		'onlyMaximumDifference',
		'splitsWords',
		'keepsDots',
		'replacements',
		'relatedTexts',
		'phonetics'
	],
	#category : 'Spelling-Core-Model',
	#package : 'Spelling-Core',
	#tag : 'Model'
}

{ #category : 'initialization' }
SpellingSuggestionRules >> initialize [

	super initialize.
	keyboard := 'qwertyuiop|asdfghjkl|zxcvbnm'.
	triedCharacters := ''.
	splitsWords := true.
	maximumCompounds := 3.
	maximumSimilarWords := 4.
	maximumDifference := 5.
	keepsDots := onlyMaximumDifference := false.
	replacements := OrderedCollection new.
	phonetics := OrderedCollection new.
	relatedTexts := OrderedCollection new
]

{ #category : 'testing' }
SpellingSuggestionRules >> keepsDots [

	^ keepsDots
]

{ #category : 'accessing' }
SpellingSuggestionRules >> keepsDots: aBoolean [

	keepsDots := aBoolean
]

{ #category : 'accessing' }
SpellingSuggestionRules >> keyboard [

	^ keyboard
]

{ #category : 'accessing' }
SpellingSuggestionRules >> keyboard: aString [

	keyboard := aString
]

{ #category : 'accessing' }
SpellingSuggestionRules >> maximumCompounds [

	^ maximumCompounds
]

{ #category : 'accessing' }
SpellingSuggestionRules >> maximumCompounds: anInteger [

	maximumCompounds := anInteger
]

{ #category : 'accessing' }
SpellingSuggestionRules >> maximumDifference [

	^ maximumDifference
]

{ #category : 'accessing' }
SpellingSuggestionRules >> maximumDifference: anInteger [

	maximumDifference := anInteger
]

{ #category : 'accessing' }
SpellingSuggestionRules >> maximumSimilarWords [

	^ maximumSimilarWords
]

{ #category : 'accessing' }
SpellingSuggestionRules >> maximumSimilarWords: anInteger [

	maximumSimilarWords := anInteger
]

{ #category : 'testing' }
SpellingSuggestionRules >> onlyMaximumDifference [

	^ onlyMaximumDifference
]

{ #category : 'accessing' }
SpellingSuggestionRules >> onlyMaximumDifference: aBoolean [

	onlyMaximumDifference := aBoolean
]

{ #category : 'accessing' }
SpellingSuggestionRules >> phonetics [

	^ phonetics
]

{ #category : 'accessing' }
SpellingSuggestionRules >> phonetics: aPhonetics [

	phonetics := aPhonetics
]

{ #category : 'accessing' }
SpellingSuggestionRules >> relatedTexts [

	^ relatedTexts
]

{ #category : 'accessing' }
SpellingSuggestionRules >> relatedTexts: aCollection [

	relatedTexts := aCollection
]

{ #category : 'accessing' }
SpellingSuggestionRules >> replacements [

	^ replacements
]

{ #category : 'accessing' }
SpellingSuggestionRules >> replacements: aCollection [

	replacements := aCollection
]

{ #category : 'testing' }
SpellingSuggestionRules >> splitsWords [

	^ splitsWords
]

{ #category : 'accessing' }
SpellingSuggestionRules >> splitsWords: aBoolean [

	splitsWords := aBoolean
]

{ #category : 'accessing' }
SpellingSuggestionRules >> triedCharacters [

	^ triedCharacters
]

{ #category : 'accessing' }
SpellingSuggestionRules >> triedCharacters: aString [

	triedCharacters := aString
]
