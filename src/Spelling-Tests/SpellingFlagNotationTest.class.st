"
I check the four notations of flags.
"
Class {
	#name : 'SpellingFlagNotationTest',
	#superclass : 'SpellingTestCase',
	#category : 'Spelling-Tests-Core',
	#package : 'Spelling-Tests',
	#tag : 'Core'
}

{ #category : 'tests' }
SpellingFlagNotationTest >> testBytes [

	self assert: (SpellingByteFlagNotation new flagsIn: #[ 65 233 ] asString) equals: #( 65 233 )
]

{ #category : 'tests' }
SpellingFlagNotationTest >> testCharacters [

	self assert: ((SpellingFlagNotation named: 'UTF-8') flagsIn: (self text: 'A\u00e9') utf8Encoded asString) equals: #( 65 233 )
]

{ #category : 'tests' }
SpellingFlagNotationTest >> testNumberEndsBeforeOtherCharacters [

	self assert: ((SpellingFlagNotation named: 'num') flagsIn: '12_,1_3') equals: #( 12 1 )
]

{ #category : 'tests' }
SpellingFlagNotationTest >> testNumbers [

	self assert: ((SpellingFlagNotation named: 'num') flagsIn: '12,2756') equals: #( 12 2756 )
]

{ #category : 'tests' }
SpellingFlagNotationTest >> testPairs [

	| notation |
	notation := SpellingFlagNotation named: 'long'.
	self assert: (notation flagsIn: 'AaBb') size equals: 2.
	self deny: (notation flagsIn: 'Aa') equals: (notation flagsIn: 'aA')
]

{ #category : 'tests' }
SpellingFlagNotationTest >> testSequenceOfCharacters [

	| sequence |
	sequence := SpellingCompoundSequence
		            from: (self text: '\u00e9*(x)?y') utf8Encoded asString
		            in: (SpellingFlagNotation named: 'UTF-8').
	self assert: sequence elements equals: {
			(233 -> $*).
			($x asInteger -> $?).
			($y asInteger -> nil) }
]

{ #category : 'tests' }
SpellingFlagNotationTest >> testUnknownNotation [

	self should: [ SpellingFlagNotation named: 'short' ] raise: SpellingFormatError
]

{ #category : 'tests' }
SpellingFlagNotationTest >> testWrongNumberIsLeftOut [

	self assert: ((SpellingFlagNotation named: 'num') flagsIn: '12,x,70000') equals: #( 12 ).
	self should: [ (SpellingFlagNotation named: 'num') flagsIn: 'x' ] raise: SpellingFormatWarning
]
