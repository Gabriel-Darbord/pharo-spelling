"
I am the notation of `FLAG num`: the flags are numbers with commas between them.
"
Class {
	#name : 'SpellingNumberFlagNotation',
	#superclass : 'SpellingFlagNotation',
	#category : 'Spelling-Core-Reading',
	#package : 'Spelling-Core',
	#tag : 'Reading'
}

{ #category : 'reading' }
SpellingNumberFlagNotation >> flagsIn: aString [

	^ (aString substrings: ',') asArray collect: [ :each | self numberIn: each ] thenSelect: [ :each | each isNotNil ]
]

{ #category : 'reading' }
SpellingNumberFlagNotation >> numberIn: aString [
	"Answer the number aString starts with, or nil when it is no flag."

	| number |
	number := Integer readFrom: aString trimBoth readStream ifFail: [ 0 ].
	(number between: 1 and: 65535) ifTrue: [ ^ number ].
	SpellingFormatWarning signal: aString , ' is no flag. A flag is a number from 1 to 65000.'.
	^ nil
]

{ #category : 'writing' }
SpellingNumberFlagNotation >> textOf: aFlag [

	^ aFlag printString
]
