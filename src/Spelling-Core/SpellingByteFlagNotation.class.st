"
I am the notation without the option `FLAG`: each byte of the file is a flag, also in a file in UTF-8.
"
Class {
	#name : 'SpellingByteFlagNotation',
	#superclass : 'SpellingFlagNotation',
	#category : 'Spelling-Core-Reading',
	#package : 'Spelling-Core',
	#tag : 'Reading'
}

{ #category : 'reading' }
SpellingByteFlagNotation >> flagsIn: aString [

	^ aString asArray collect: [ :each | each asInteger ]
]
