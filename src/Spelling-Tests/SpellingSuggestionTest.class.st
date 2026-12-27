"
I test the suggestions for a wrong word, and their order. Most of my dictionaries set MAXNGRAMSUGS to 0: without the similar words, a suggestion can only come from the kind of mistake that is tested.
"
Class {
	#name : 'SpellingSuggestionTest',
	#superclass : 'SpellingTestCase',
	#category : 'Spelling-Tests-Suggesting',
	#package : 'Spelling-Tests',
	#tag : 'Suggesting'
}

{ #category : 'tests' }
SpellingSuggestionTest >> testCompoundWords [

	| dictionary |
	dictionary := self
		              dictionaryWithRules: #( 'COMPOUNDFLAG C' 'TRY abcdefghijklmnopqrstuvwxyz' 'MAXNGRAMSUGS 0' )
		              words: #( 'foot/C' 'ball/C' ).
	self assert: dictionary for: 'fotball' suggests: #( 'football' )
]

{ #category : 'tests' }
SpellingSuggestionTest >> testDoubledPair [

	self assert: (self dictionaryWithRules: #( 'MAXNGRAMSUGS 0' ) words: #( 'vacation' )) for: 'vacacation' suggests: #( 'vacation' )
]

{ #category : 'tests' }
SpellingSuggestionTest >> testGivenMistakes [
	"The field `ph:` of a word holds a frequent mistake."

	| dictionary |
	dictionary := self dictionaryWithRules: #(  ) words: #( 'Wednesday ph:wensday' 'which ph:wich' 'pretty ph:prity->pretty' ).
	self assert: dictionary for: 'Wensday' suggests: #( 'Wednesday' ).
	self assert: dictionary for: 'wich' suggests: #( 'which' ).
	self assert: dictionary for: 'prity' suggests: #( 'pretty' )
]

{ #category : 'tests' }
SpellingSuggestionTest >> testLastDots [

	| words |
	words := #( 'word' ).
	self assert: (self dictionaryWithRules: #( 'MAXNGRAMSUGS 0' ) words: words) for: 'wrod.' suggests: #( 'word' ).
	self assert: (self dictionaryWithRules: #( 'SUGSWITHDOTS' 'MAXNGRAMSUGS 0' ) words: words) for: 'wrod.' suggests: #( 'word.' )
]

{ #category : 'tests' }
SpellingSuggestionTest >> testLetterCase [

	| dictionary |
	dictionary := self dictionaryWithRules: #( 'MAXNGRAMSUGS 0' 'TRY l' ) words: #( 'Paris' 'NATO' 'hello' 'iPhone' ).
	self assert: dictionary for: 'paris' suggests: #( 'Paris' ).
	self assert: dictionary for: 'nato' suggests: #( 'NATO' ).
	self assert: dictionary for: 'iphone' suggests: #( 'iPhone' ).
	self assert: dictionary for: 'Helo' suggests: #( 'Hello' ).
	self assert: dictionary for: 'HELO' suggests: #( 'HELLO' )
]

{ #category : 'tests' }
SpellingSuggestionTest >> testManySimilarNames [
	"Names do not take the places of other words, when a word in small letters asks for similar ones."

	| names |
	names := (1 to: 150) collect: [ :index |
		         'Kelmor' , (String with: (Character value: 97 + (index // 26)) with: (Character value: 97 + (index \\ 26))) ].
	self assert: (self dictionaryWithRules: #(  ) words: names , #( 'kelmers' )) for: 'kelmor' suggests: #( 'kelmers' )
]

{ #category : 'tests' }
SpellingSuggestionTest >> testMissingSpace [

	| dictionary |
	dictionary := self dictionaryWithRules: #( 'MAXNGRAMSUGS 0' ) words: #( 'one' 'two' 'in' 'spite' 'in spite' ).
	self assert: dictionary for: 'onetwo' suggests: #( 'one two' ).
	self assert: dictionary for: 'inspite' suggests: #( 'in spite' ).
	self
		assert: (self dictionaryWithRules: #( 'NOSPLITSUGS' 'MAXNGRAMSUGS 0' ) words: #( 'one' 'two' ))
		for: 'onetwo'
		suggests: #(  )
]

{ #category : 'tests' }
SpellingSuggestionTest >> testNeighboursOnTheKeyboard [

	| dictionary |
	dictionary := self dictionaryWithRules: #( 'KEY qwertyuiop|asdfghjkl' 'MAXNGRAMSUGS 0' ) words: #( 'hello' ).
	self assert: dictionary for: 'hrllo' suggests: #( 'hello' ).
	self assert: dictionary for: 'hallo' suggests: #(  )
]

{ #category : 'tests' }
SpellingSuggestionTest >> testNoTriedLetters [
	"Without TRY no letter is added or replaced."

	| dictionary |
	dictionary := self dictionaryWithRules: #( 'MAXNGRAMSUGS 0' ) words: #( 'word' ).
	self assert: dictionary for: 'wrd' suggests: #(  ).
	self assert: dictionary for: 'wrod' suggests: #( 'word' )
]

{ #category : 'tests' }
SpellingSuggestionTest >> testOneLetterMistakes [

	| dictionary |
	dictionary := self
		              dictionaryWithRules: #( 'TRY abcdefghijklmnopqrstuvwxyz' 'MAXNGRAMSUGS 0' )
		              words: #( 'word' 'sword' 'words' 'lord' ).
	self assert: dictionary for: 'wrod' suggests: #( 'word' ).
	self assert: dictionary for: 'wrd' suggests: #( 'word' ).
	self assert: dictionary for: 'woord' suggests: #( 'word' ).
	self assert: dictionary for: 'wird' suggests: #( 'word' ).
	self assert: dictionary for: 'ordw' suggests: #( 'word' )
]

{ #category : 'tests' }
SpellingSuggestionTest >> testOrderOfMistakes [
	"A neighbour on the keyboard comes before a letter too much."

	| words |
	words := #( 'word' 'words' ).
	self assert: (self dictionaryWithRules: #( 'MAXNGRAMSUGS 0' ) words: words) for: 'wordd' suggests: #( 'words' 'word' ).
	self assert: (self dictionaryWithRules: #( 'KEY qwertyuiop' 'MAXNGRAMSUGS 0' ) words: words) for: 'wordd' suggests: #( 'word' )
]

{ #category : 'tests' }
SpellingSuggestionTest >> testOutputConversion [

	self
		assert: (self dictionaryWithRules: #( 'OCONV 1' 'OCONV '' \u2019' 'MAXNGRAMSUGS 0' ) words: #( 'don''t' ))
		for: 'don''tt'
		suggests: #( 'don\u2019t' )
]

{ #category : 'tests' }
SpellingSuggestionTest >> testPartsWithHyphen [

	self
		assert: (self dictionaryWithRules: #( 'TRY e' 'MAXNGRAMSUGS 0' ) words: #( 'scot' 'free' ))
		for: 'scot-fre'
		suggests: #( 'scot-free' )
]

{ #category : 'tests' }
SpellingSuggestionTest >> testRelatedCharacters [

	| dictionary |
	dictionary := self
		              dictionaryWithRules: #( 'MAP 2' 'MAP e(ee)\u00e9' 'MAP s(ss)\u00df' 'MAXNGRAMSUGS 0' )
		              words: #( 'caf\u00e9' 'stra\u00dfe' ).
	self assert: dictionary for: 'cafe' suggests: #( 'caf\u00e9' ).
	self assert: dictionary for: 'strasse' suggests: #( 'stra\u00dfe' )
]

{ #category : 'tests' }
SpellingSuggestionTest >> testRelatedNothing [
	"An empty text in a group is left out. It would match everywhere without end."

	#( 'MAP a(' 'MAP a()' 'MAP ()()' ) do: [ :each |
			self
				assert: (self
						 dictionaryWithRules: {
								 'MAP 1'.
								 each.
								 'MAXNGRAMSUGS 0' }
						 words: #( 'foo' ))
				for: 'baax'
				suggests: #(  ) ].
	self
		assert: (self dictionaryWithRules: #( 'MAP 1' 'MAP a()o' 'MAXNGRAMSUGS 0' ) words: #( 'foo' 'boox' ))
		for: 'baax'
		suggests: #( 'boox' )
]

{ #category : 'tests' }
SpellingSuggestionTest >> testReplacements [

	| dictionary |
	dictionary := self
		              dictionaryWithRules: #( 'REP 3' 'REP f ph' 'REP ^alot$ a_lot' 'REP shun$ tion' 'MAXNGRAMSUGS 0' )
		              words: #( 'phone' 'a' 'lot' 'nation' 'shunt' ).
	self assert: dictionary for: 'fone' suggests: #( 'phone' ).
	self assert: dictionary for: 'nashun' suggests: #( 'nation' ).
	self assert: (dictionary suggestionsFor: 'alot') first equals: 'a lot'
]

{ #category : 'tests' }
SpellingSuggestionTest >> testRightWord [
	"A right word needs no suggestion."

	self assert: (self dictionaryWithRules: #(  ) words: #( 'word' )) for: 'word' suggests: #(  )
]

{ #category : 'tests' }
SpellingSuggestionTest >> testSimilarWords [

	| rules words |
	rules := #( 'SFX S Y 1' 'SFX S 0 s .' ).
	words := #( 'permanent/S' 'permission' 'person/S' ).
	self assert: (self dictionaryWithRules: rules words: words) for: 'permenannts' suggests: #( 'permanents' 'permanent' ).
	self
		assert: (self dictionaryWithRules: rules , #( 'MAXNGRAMSUGS 1' ) words: words)
		for: 'permenannts'
		suggests: #( 'permanents' )
]

{ #category : 'tests' }
SpellingSuggestionTest >> testSoundsOfWords [
	"The letters of `kouf` are far from `cough`, but the two sound the same."

	| words |
	words := #( 'cough' 'rough' 'table' ).
	self
		assert: (self dictionaryWithRules: #( 'PHONE 3' 'PHONE GH F' 'PHONE C K' 'PHONE K K' ) words: words)
		for: 'kouf'
		suggests: #( 'cough' 'rough' ).
	self assert: (self dictionaryWithRules: #(  ) words: words) for: 'kouf' suggests: #(  )
]

{ #category : 'tests' }
SpellingSuggestionTest >> testVeryLongWord [
	"A word of more than a hundred characters gets no suggestions."

	| dictionary |
	dictionary := self dictionaryWithRules: #( 'TRY a' 'COMPOUNDFLAG C' 'COMPOUNDMIN 1' ) words: #( 'a/C' 'aa/C' 'aaa/C' ).
	self denyEmpty: (dictionary suggestionsFor: (String new: 99 withAll: $a) , 'b').
	self assertEmpty: (dictionary suggestionsFor: (String new: 100 withAll: $a) , 'b').
	self assert: (dictionary accepts: (String new: 300 withAll: $a))
]

{ #category : 'tests' }
SpellingSuggestionTest >> testWordsNeverSuggested [

	| dictionary |
	dictionary := self
		              dictionaryWithRules: #( 'NOSUGGEST !' 'FORBIDDENWORD ?' 'SUBSTANDARD ~' )
		              words: #( 'damn/!' 'dawn' 'dams/?' 'damp/~' ).
	self assert: dictionary for: 'damm' suggests: #( 'dawn' )
]
