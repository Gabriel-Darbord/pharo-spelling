"
I check that the bytes of a file become the right characters.
"
Class {
	#name : 'SpellingEncodingTest',
	#superclass : 'SpellingTestCase',
	#category : 'Spelling-Tests-Core',
	#package : 'Spelling-Tests',
	#tag : 'Core'
}

{ #category : 'tests' }
SpellingEncodingTest >> testByteEncodings [

	{
		#( 'ISO8859-1' #[ 233 ] '\u00e9' ).
		#( 'ISO8859-2' #[ 185 ] '\u0161' ).
		#( 'ISO8859-13' #[ 224 ] '\u0105' ).
		#( 'ISO8859-15' #[ 164 ] '\u20ac' ).
		#( 'KOI8-R' #[ 196 193 ] '\u0434\u0430' ).
		#( 'KOI8-U' #[ 164 ] '\u0454' ).
		#( 'microsoft-cp1251' #[ 228 224 ] '\u0434\u0430' ).
		#( 'TIS620' #[ 161 ] '\u0e01' ) } do: [ :each |
		self assert: ((SpellingEncoding named: each first) decode: each second asString) equals: (self text: each third) ]
]

{ #category : 'tests' }
SpellingEncodingTest >> testDevanagari [
	"The name of India, in the Indian standard for its scripts."

	self
		assert: ((SpellingEncoding named: 'ISCII-DEVANAGARI') decode: #[ 16rCB 16rDA 16rCF 16rC2 ] asString)
		equals: (self text: '\u092d\u093e\u0930\u0924')
]

{ #category : 'tests' }
SpellingEncodingTest >> testUnknownEncoding [

	self should: [ SpellingEncoding named: 'EBCDIC-FR' ] raise: SpellingFormatError
]

{ #category : 'tests' }
SpellingEncodingTest >> testUtf8 [

	| word |
	word := self text: 'na\u00efve \u0434\u0430'.
	self assert: ((SpellingEncoding named: 'UTF-8') decode: word utf8Encoded asString) equals: word
]
