Class {
	#name : 'SpellingTextTest',
	#superclass : 'SpellingTestCase',
	#instVars : [
		'dictionary'
	],
	#category : 'Spelling-Tests-Texts',
	#package : 'Spelling-Tests',
	#tag : 'Texts'
}

{ #category : 'asserting' }
SpellingTextTest >> assert: aString hasMistakes: aCollection [

	self assert: ((dictionary mistakesIn: aString) collect: [ :each | each text ] as: Array) equals: aCollection
]

{ #category : 'running' }
SpellingTextTest >> setUp [

	super setUp.
	dictionary := self
		              dictionaryWithRules: #( 'TRY esr' )
		              words: #( 'the' 'fox' 'is' 'don''t' 'e.g.' 'see' 'and' 'or' 'at' 'word' 'quick' )
]

{ #category : 'tests' }
SpellingTextTest >> testAbbreviation [
	"The dot belongs to the word here, and in other places it ends the sentence."

	dictionary := self dictionaryWithRules: #(  ) words: #( 'fox' 'etc.' ).
	self assert: 'fox etc. fox.' hasMistakes: #(  ).
	self assert: 'etc fox' hasMistakes: #( 'etc' )
]

{ #category : 'tests' }
SpellingTextTest >> testAddresses [

	self
		assert: 'see https://exmaple.org/pgae, www.exmaple.org, xyz@exmaple.org or /usr/lcoal/bin and the lcoal'
		hasMistakes: #( 'lcoal' )
]

{ #category : 'tests' }
SpellingTextTest >> testApostrophe [
	"An apostrophe inside a word belongs to it. Around a word it is a quote."

	self assert: 'don''t ''the'' ''fxo''' hasMistakes: #( 'fxo' )
]

{ #category : 'tests' }
SpellingTextTest >> testCode [

	self assert: 'see `fxo` and fxo_id or fxo() at xfo' hasMistakes: #( 'xfo' )
]

{ #category : 'tests' }
SpellingTextTest >> testCodeBlocks [

	self assert: (String cr join: #( 'see fxo' '```smalltalk' 'xof' '```' 'and xfo' )) hasMistakes: #( 'fxo' 'xfo' )
]

{ #category : 'tests' }
SpellingTextTest >> testEmptyText [

	self assert: '' hasMistakes: #(  )
]

{ #category : 'tests' }
SpellingTextTest >> testFileNames [

	self assert: 'see raedme.md and raedme' hasMistakes: #( 'raedme' )
]

{ #category : 'tests' }
SpellingTextTest >> testNumbersAndNames [
	"A word with a digit or with an inner capital names something. One letter again and again is a filler."

	self assert: '42 utf8 1st fileName xxxx fxo' hasMistakes: #( 'fxo' )
]

{ #category : 'tests' }
SpellingTextTest >> testPlaces [

	| mistakes |
	mistakes := dictionary mistakesIn: 'The qiuck fox. Fxo'.
	self
		assert: (mistakes collect: [ :each |
					 {
						 each text.
						 each start.
						 each stop } ] as: Array)
		equals: #( #( 'qiuck' 5 9 ) #( 'Fxo' 16 18 ) )
]

{ #category : 'tests' }
SpellingTextTest >> testSuggestions [

	self assert: (dictionary mistakesIn: 'the qiuck fox') first suggestions asArray equals: #( 'quick' )
]

{ #category : 'tests' }
SpellingTextTest >> testTypographicApostrophe [
	"Most dictionaries convert it to the simple one."

	dictionary := self dictionaryWithRules: #( 'ICONV 1' 'ICONV \u2019 ''' ) words: #( 'don''t' ).
	self assert: (self text: 'don\u2019t \u2019don\u2019t\u2019') hasMistakes: #(  )
]

{ #category : 'tests' }
SpellingTextTest >> testTypographicApostropheWithoutConversion [
	"A dictionary that has only the simple apostrophe takes the typographic one too."

	self assert: (self text: 'the fox don\u2019t \u2019see\u2019 and wo\u2019t') hasMistakes: { (self text: 'wo\u2019t') }.
	self assert: (dictionary stemsOf: (self text: 'don\u2019t')) equals: #( 'don''t' ).
	dictionary := self dictionaryWithRules: #(  ) words: #( 'l\u2019eau' ).
	self assert: dictionary accepts: #( 'l\u2019eau' ) refuses: #( 'l''eau' )
]

{ #category : 'tests' }
SpellingTextTest >> testWordCharacters [
	"The dictionary says which other characters belong to words."

	dictionary := self dictionaryWithRules: #( 'WORDCHARS -' 'BREAK 0' ) words: #( 'e-mail' ).
	self assert: 'e-mail e-mial' hasMistakes: #( 'e-mial' )
]
