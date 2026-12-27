"
I check that affixes are added and taken off, with their conditions, and that the tree finds them in the right order.
"
Class {
	#name : 'SpellingAffixTest',
	#superclass : 'SpellingTestCase',
	#category : 'Spelling-Tests-Core',
	#package : 'Spelling-Tests',
	#tag : 'Core'
}

{ #category : 'running' }
SpellingAffixTest >> prefix: aString stripping: anotherString condition: aThirdString [

	^ SpellingPrefix new
		  text: aString;
		  stripped: anotherString;
		  condition: (SpellingCondition from: aThirdString);
		  yourself
]

{ #category : 'running' }
SpellingAffixTest >> suffix: aString stripping: anotherString condition: aThirdString [

	^ SpellingSuffix new
		  text: aString;
		  stripped: anotherString;
		  condition: (SpellingCondition from: aThirdString);
		  yourself
]

{ #category : 'tests' }
SpellingAffixTest >> testLaterAffixOfSameTextComesFirst [

	| tree first second found |
	tree := SpellingAffixTree new.
	tree addPrefix: (first := self prefix: 're' stripping: '' condition: '.').
	tree addPrefix: (second := self prefix: 're' stripping: '' condition: '.').
	found := OrderedCollection new.
	tree prefixesOf: 'redo' do: [ :each | found add: each ].
	self assert: found first identicalTo: second.
	self assert: found second identicalTo: first
]

{ #category : 'tests' }
SpellingAffixTest >> testPrefix [

	| prefix |
	prefix := self prefix: 'im' stripping: '' condition: 'p'.
	self assert: (prefix applyTo: 'polite') equals: 'impolite'.
	self assert: (prefix applyTo: 'direct') isNil.
	self assert: (prefix stemOf: 'impolite') equals: 'polite'
]

{ #category : 'tests' }
SpellingAffixTest >> testSuffix [

	| suffix |
	suffix := self suffix: 'ied' stripping: 'y' condition: '[^aeiou]y'.
	self assert: (suffix applyTo: 'try') equals: 'tried'.
	self assert: (suffix applyTo: 'play') isNil.
	self assert: (suffix stemOf: 'tried') equals: 'try'.
	self assert: (suffix stemOf: 'plaied') isNil
]

{ #category : 'tests' }
SpellingAffixTest >> testTreeAnswersShortTextsFirst [

	| tree found |
	tree := SpellingAffixTree new.
	#( 's' 'ies' 'es' 't' '' ) do: [ :each | tree addSuffix: (self suffix: each stripping: '' condition: '.') ].
	found := OrderedCollection new.
	tree suffixesOf: 'tries' do: [ :each | found add: each text ].
	self assert: found asArray equals: #( '' 's' 'es' 'ies' )
]

{ #category : 'tests' }
SpellingAffixTest >> testWholeWordNeedsFullStrip [

	| suffix |
	suffix := self suffix: 'x' stripping: 'ab' condition: '.'.
	self assert: (suffix stemOf: 'x') isNil.
	self assert: (suffix applyTo: 'ab') isNil.
	suffix strippingAll: true.
	self assert: (suffix stemOf: 'x') equals: 'ab'.
	self assert: (suffix applyTo: 'ab') equals: 'x'
]
