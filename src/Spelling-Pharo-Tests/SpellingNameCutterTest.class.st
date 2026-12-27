Class {
	#name : 'SpellingNameCutterTest',
	#superclass : 'TestCase',
	#category : 'Spelling-Pharo-Tests',
	#package : 'Spelling-Pharo-Tests'
}

{ #category : 'asserting' }
SpellingNameCutterTest >> assert: aString hasParts: aCollection [

	self assert: ((SpellingNameCutter new wordsIn: aString) collect: [ :each | each text ] as: Array) equals: aCollection
]

{ #category : 'tests' }
SpellingNameCutterTest >> testCapitals [

	self assert: 'selectedTextColour' hasParts: #( 'selected' 'Text' 'Colour' ).
	self assert: 'HTTPServer' hasParts: #( 'HTTP' 'Server' ).
	self assert: 'asHTML' hasParts: #( 'as' 'HTML' ).
	self assert: 'aText' hasParts: #( 'a' 'Text' )
]

{ #category : 'tests' }
SpellingNameCutterTest >> testPlaces [

	self assert: ((SpellingNameCutter new wordsIn: 'at:putText:') collect: [ :each | each start -> each stop ] as: Array) equals: {
			(1 -> 2).
			(4 -> 6).
			(7 -> 10) }
]

{ #category : 'tests' }
SpellingNameCutterTest >> testSigns [

	self assert: 'at:put:' hasParts: #( 'at' 'put' ).
	self assert: 'utf8Text' hasParts: #( 'utf' 'Text' ).
	self assert: 'snake_case' hasParts: #( 'snake' 'case' ).
	self assert: '>=' hasParts: #(  )
]
