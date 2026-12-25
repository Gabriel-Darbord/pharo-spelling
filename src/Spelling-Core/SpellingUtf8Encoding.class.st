"
I read files in UTF-8.
"
Class {
	#name : 'SpellingUtf8Encoding',
	#superclass : 'SpellingEncoding',
	#category : 'Spelling-Core-Reading',
	#package : 'Spelling-Core',
	#tag : 'Reading'
}

{ #category : 'private' }
SpellingUtf8Encoding >> decodeBytes: aString [

	^ [ ZnUTF8Encoder default decodeBytes: aString asByteArray ]
		  on: ZnCharacterEncodingError
		  do: [
			  SpellingFormatWarning signal: 'This text is not in UTF-8. Its bytes are read as characters.'.
			  aString ]
]
