"
I turn the bytes of a dictionary file into characters. My subclasses know the kinds of encodings, and I choose one of them by the name that `SET` gives.

A text that is wrong in its encoding is read all the same, byte by byte: one bad letter in a file of a hundred thousand lines should not make the whole dictionary unusable.

```smalltalk
(SpellingEncoding named: 'KOI8-R') decode: #[ 196 193 ] asString ""'да'""
```
"
Class {
	#name : 'SpellingEncoding',
	#superclass : 'Object',
	#category : 'Spelling-Core-Reading',
	#package : 'Spelling-Core',
	#tag : 'Reading'
}

{ #category : 'private' }
SpellingEncoding class >> devanagariCharacters [
	"Answer the 256 characters of ISCII for Devanagari, from the Indian standard IS 13194. A byte the standard leaves free stands for itself."

	| characters codes |
	characters := WideString new: 256.
	0 to: 255 do: [ :byte | characters at: byte + 1 put: (Character value: byte) ].
	codes := #( 16r901 16r902 16r903 16r905 16r906 16r907 16r908 16r909 16r90A 16r90B 16r90E 16r90F 16r910 16r90D 16r912 16r913
	            16r914 16r911 ) , (16r915 to: 16r92F) asArray , #( 16r95F ) , (16r930 to: 16r939) asArray
	         ,
	         #( 16r200D 16r93E 16r93F 16r940 16r941 16r942 16r943 16r946 16r947 16r948 16r945 16r94A 16r94B 16r94C 16r949 16r94D
	            16r93C 16r964 ).
	codes doWithIndex: [ :code :index | characters at: 16rA1 + index put: (Character value: code) ].
	0 to: 9 do: [ :digit | characters at: 16rF1 + digit + 1 put: (Character value: 16r966 + digit) ].
	^ characters
]

{ #category : 'instance creation' }
SpellingEncoding class >> named: aString [
	"Answer the encoding that `SET` calls by this name. Signal a SpellingFormatError when there is none."

	| identifier |
	identifier := ((aString asLowercase copyWithout: $-) copyWithout: $_) withoutPrefix: 'microsoft'.
	identifier = 'utf8' ifTrue: [ ^ SpellingUtf8Encoding new ].
	identifier = 'isciidevanagari' ifTrue: [ ^ SpellingByteEncoding withCharacters: self devanagariCharacters ].
	identifier = 'tis620' ifTrue: [ ^ self named: 'ISO8859-11' ].
	^ (ZnCharacterEncoder knownEncodingIdentifiers includes: identifier)
		  ifTrue: [ SpellingByteEncoding withEncoder: (ZnCharacterEncoder newForEncoding: identifier) ]
		  ifFalse: [ SpellingFormatError signal: 'The encoding ' , aString , ' is not known.' ]
]

{ #category : 'converting' }
SpellingEncoding >> decode: aString [
	"Answer the text of aString, whose characters are the bytes of a file."

	^ (aString allSatisfy: [ :each | each asInteger < 128 ])
		  ifTrue: [ aString ]
		  ifFalse: [ self decodeBytes: aString ]
]

{ #category : 'private' }
SpellingEncoding >> decodeBytes: aString [

	^ self subclassResponsibility
]
