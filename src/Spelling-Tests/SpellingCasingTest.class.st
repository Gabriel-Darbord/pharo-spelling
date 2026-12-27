"
I check the letter case of words, also in Turkish.
"
Class {
	#name : 'SpellingCasingTest',
	#superclass : 'SpellingTestCase',
	#category : 'Spelling-Tests-Core',
	#package : 'Spelling-Tests',
	#tag : 'Core'
}

{ #category : 'tests' }
SpellingCasingTest >> testConversions [

	| casing |
	casing := SpellingCasing new.
	self assert: (casing uppercase: (self text: '\u00e9t\u00e9 \u0434\u0430')) equals: (self text: '\u00c9T\u00c9 \u0414\u0410').
	self assert: (casing lowercase: (self text: '\u00c9T\u00c9 \u0414\u0410')) equals: (self text: '\u00e9t\u00e9 \u0434\u0430').
	self assert: (casing capitalized: 'ete') equals: 'Ete'.
	self assert: (casing uncapitalized: 'ETE') equals: 'eTE'.
	self assertEmpty: (casing capitalized: '')
]

{ #category : 'tests' }
SpellingCasingTest >> testKinds [

	| casing |
	casing := SpellingCasing new.
	#( 'foo' #small '1st' #small 'Foo' #capitalized 'A' #capitalized 'FOO' #capitals '1ST' #capitals 'fOo' #mixed 'FoO' #mixedCapitalized
	   '' #small ) pairsDo: [ :word :kind | self assert: (casing kindOf: word) equals: kind ]
]

{ #category : 'tests' }
SpellingCasingTest >> testOmega [

	self assert: (SpellingCasing new uppercase: (self text: '\u03c9')) equals: (self text: '\u03a9')
]

{ #category : 'tests' }
SpellingCasingTest >> testSharpSHasNoCapital [

	self assert: (SpellingCasing new uppercase: (self text: 'stra\u00dfe')) equals: (self text: 'STRA\u00dfE')
]

{ #category : 'tests' }
SpellingCasingTest >> testTurkic [

	| casing |
	casing := SpellingCasing forLanguage: 'tr_TR'.
	self assert: (casing lowercase: 'I') equals: (self text: '\u0131').
	self assert: (casing uppercase: 'i') equals: (self text: '\u0130').
	self assert: (casing lowercase: (self text: '\u0130')) equals: 'i'.
	self assert: (casing uppercase: (self text: '\u0131')) equals: 'I'
]
