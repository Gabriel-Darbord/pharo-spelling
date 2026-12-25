"
I am the notation of `FLAG long`: two bytes make a flag.
"
Class {
	#name : 'SpellingLongFlagNotation',
	#superclass : 'SpellingByteFlagNotation',
	#category : 'Spelling-Core-Reading',
	#package : 'Spelling-Core',
	#tag : 'Reading'
}

{ #category : 'reading' }
SpellingLongFlagNotation >> flagsIn: aString [

	| bytes |
	bytes := super flagsIn: aString.
	bytes size odd ifTrue: [ SpellingFormatWarning signal: 'The last flag of ' , aString , ' lacks its second character.' ].
	^ (1 to: bytes size - 1 by: 2) asArray collect: [ :index | ((bytes at: index) bitShift: 16) + (bytes at: index + 1) ]
]

{ #category : 'writing' }
SpellingLongFlagNotation >> textOf: aFlag [

	^ String with: (Character value: (aFlag bitShift: -16)) with: (Character value: (aFlag bitAnd: 16rFFFF))
]
