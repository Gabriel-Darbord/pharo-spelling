Class {
	#name : 'SpellingWordPartsTest',
	#superclass : 'SpellingTestCase',
	#category : 'Spelling-Tests-Checking',
	#package : 'Spelling-Tests',
	#tag : 'Checking'
}

{ #category : 'tests' }
SpellingWordPartsTest >> testBreakPoints [

	| dictionary |
	dictionary := self dictionaryWithRules: #( 'BREAK 2' 'BREAK =' 'BREAK ^+' ) words: #( 'foo' 'bar' ).
	self assert: dictionary accepts: #( 'foo=bar' '+foo' '+foo=bar' ) refuses: #( 'foo-bar' 'foo+' 'foo+bar' )
]

{ #category : 'tests' }
SpellingWordPartsTest >> testForbiddenWordWithHyphen [

	| dictionary |
	dictionary := self dictionaryWithRules: #( 'FORBIDDENWORD !' ) words: #( 'foo' 'bar' 'foo-bar/!' ).
	self assert: dictionary accepts: #( 'bar-foo' ) refuses: #( 'foo-bar' )
]

{ #category : 'tests' }
SpellingWordPartsTest >> testHyphens [

	| dictionary |
	dictionary := self dictionaryWithRules: #(  ) words: #( 'foo' 'bar' ).
	self assert: dictionary accepts: #( 'foo-bar' 'foo-bar-foo' '-foo' 'foo-' ) refuses: #( 'foo-baz' 'foobar' )
]

{ #category : 'tests' }
SpellingWordPartsTest >> testIgnoredCharacters [
	"The vowel signs of Arabic are often left out."

	| dictionary |
	dictionary := self dictionaryWithRules: #( 'IGNORE \u064e\u0650' ) words: #( '\u0643\u064e\u062a\u0628' ).
	self assert: dictionary accepts: #( '\u0643\u062a\u0628' '\u0643\u062a\u0650\u0628' ) refuses: #( '\u0643\u062a' )
]

{ #category : 'tests' }
SpellingWordPartsTest >> testIgnoredCharactersAndCapitals [
	"The capital at the start can be an ignored character in small letters."

	self
		assert: (self dictionaryWithRules: #( 'IGNORE aeiou' ) words: #( 'example' 'expression' 'Emile' ))
		accepts: #( 'example' 'Example' 'EXAMPLE' 'Expression' 'exmpl' 'Exmpl' 'Emile' 'EMILE' )
		refuses: #( 'emile' 'EXample' )
]

{ #category : 'tests' }
SpellingWordPartsTest >> testInputConversion [

	| dictionary |
	dictionary := self dictionaryWithRules: #( 'ICONV 1' 'ICONV \u2019 ''' ) words: #( 'don''t' ).
	self assert: dictionary accepts: #( 'don''t' 'don\u2019t' ) refuses: #( 'dont' )
]

{ #category : 'tests' }
SpellingWordPartsTest >> testLastDots [

	| dictionary |
	dictionary := self dictionaryWithRules: #(  ) words: #( 'foo' 'etc.' 'Dr.' ).
	self assert: dictionary accepts: #( 'foo.' 'foo...' 'etc.' 'Etc.' 'ETC.' 'Dr.' ) refuses: #( 'etc' 'dr.' )
]

{ #category : 'tests' }
SpellingWordPartsTest >> testNoBreakPoint [

	self assert: (self dictionaryWithRules: #( 'BREAK 0' ) words: #( 'foo' 'bar' )) accepts: #( 'foo' ) refuses: #( 'foo-bar' )
]

{ #category : 'tests' }
SpellingWordPartsTest >> testNumbers [

	self
		assert: (self dictionaryWithRules: #(  ) words: #( 'foo' ))
		accepts: #( '1' '1984' '1.5' '1,000.25' '1-2' )
		refuses: #( '1a' '1..5a' )
]
