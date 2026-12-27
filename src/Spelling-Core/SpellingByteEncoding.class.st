"
I read files in which each byte is one character. I hold the 256 characters of my encoding, in the order of their bytes.
"
Class {
	#name : 'SpellingByteEncoding',
	#superclass : 'SpellingEncoding',
	#instVars : [
		'characters'
	],
	#category : 'Spelling-Core-Reading',
	#package : 'Spelling-Core',
	#tag : 'Reading'
}

{ #category : 'instance creation' }
SpellingByteEncoding class >> withCharacters: aString [

	^ self new
		  setCharacters: aString;
		  yourself
]

{ #category : 'instance creation' }
SpellingByteEncoding class >> withEncoder: anEncoder [
	"Answer the encoding of this encoder of Zinc. A byte that has no character in it stands for itself."

	^ self withCharacters: ((0 to: 255) collect: [ :byte |
				   [ (anEncoder decodeBytes: (ByteArray with: byte)) first ]
					   on: ZnCharacterEncodingError
					   do: [ Character value: byte ] ])
]

{ #category : 'private' }
SpellingByteEncoding >> decodeBytes: aString [

	^ aString collect: [ :each | characters at: each asInteger + 1 ]
]

{ #category : 'initialization' }
SpellingByteEncoding >> setCharacters: aString [

	characters := aString
]
