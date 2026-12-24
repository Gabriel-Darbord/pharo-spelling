"
I am the notation of `FLAG UTF-8`: each character is a flag.
"
Class {
	#name : 'SpellingCharacterFlagNotation',
	#superclass : 'SpellingFlagNotation',
	#category : 'Spelling-Core-Reading',
	#package : 'Spelling-Core',
	#tag : 'Reading'
}

{ #category : 'reading' }
SpellingCharacterFlagNotation >> flagsFrom: aStream [
	"In UTF-8, the bytes from 128 to 191 go on with the character before them."

	^ self flagsIn: (String streamContents: [ :bytes |
				   bytes nextPut: aStream next.
				   [ aStream atEnd not and: [ aStream peek asInteger between: 128 and: 191 ] ] whileTrue: [ bytes nextPut: aStream next ] ])
]

{ #category : 'reading' }
SpellingCharacterFlagNotation >> flagsIn: aString [

	^ (SpellingUtf8Encoding new decode: aString) asArray collect: [ :each | each asInteger ]
]
