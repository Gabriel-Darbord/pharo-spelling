"
I check the conversions of `ICONV` and `OCONV`.
"
Class {
	#name : 'SpellingConversionTableTest',
	#superclass : 'SpellingTestCase',
	#category : 'Spelling-Tests-Core',
	#package : 'Spelling-Tests',
	#tag : 'Core'
}

{ #category : 'running' }
SpellingConversionTableTest >> table: anArray [

	| table |
	table := SpellingConversionTable new.
	anArray pairsDo: [ :text :replacement | table add: text as: replacement ].
	^ table
]

{ #category : 'tests' }
SpellingConversionTableTest >> testLongestTextWins [

	self assert: ((self table: #( 'a' 'x' 'ab' 'y' )) convert: 'aabc') equals: 'xyc'
]

{ #category : 'tests' }
SpellingConversionTableTest >> testNothingToConvert [

	self assert: ((self table: #( 'a' 'b' )) convert: 'xyz') equals: 'xyz'.
	self assertEmpty: (self table: #(  ))
]

{ #category : 'tests' }
SpellingConversionTableTest >> testPlaces [

	| table |
	table := self table: #( '_a' '1' 'a_' '2' '_a_' '3' 'a' '4' ).
	self assert: (table convert: 'aaa') equals: '142'.
	self assert: (table convert: 'a') equals: '3'
]

{ #category : 'tests' }
SpellingConversionTableTest >> testResultIsNotConvertedAgain [

	self assert: ((self table: #( 'a' 'b' 'b' 'c' )) convert: 'ab') equals: 'bc'
]
