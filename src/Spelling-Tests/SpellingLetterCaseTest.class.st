Class {
	#name : 'SpellingLetterCaseTest',
	#superclass : 'SpellingTestCase',
	#category : 'Spelling-Tests-Checking',
	#package : 'Spelling-Tests',
	#tag : 'Checking'
}

{ #category : 'tests' }
SpellingLetterCaseTest >> testForbiddenFormWithCapitalsInside [
	"`FooBar` is forbidden, but `fooBar` at the start of a sentence is written the same."

	| dictionary |
	dictionary := self dictionaryWithRules: #( 'FORBIDDENWORD !' ) words: #( 'FooBar/!' 'fooBar' 'Bar/!' 'bar' ).
	self assert: dictionary accepts: #( 'fooBar' 'FooBar' 'bar' ) refuses: #( 'Bar' )
]

{ #category : 'tests' }
SpellingLetterCaseTest >> testKeptCase [

	| dictionary |
	dictionary := self dictionaryWithRules: #( 'KEEPCASE K' ) words: #( 'kg/K' 'pH/K' ).
	self assert: dictionary accepts: #( 'kg' 'pH' ) refuses: #( 'Kg' 'KG' 'PH' 'ph' )
]

{ #category : 'tests' }
SpellingLetterCaseTest >> testLetterCase [

	| dictionary |
	dictionary := self dictionaryWithRules: #(  ) words: #( 'foo' 'Bar' 'UNESCO' 'OpenOffice.org' ).
	self
		assert: dictionary
		accepts: #( 'foo' 'Foo' 'FOO' 'Bar' 'BAR' 'UNESCO' 'OpenOffice.org' 'OPENOFFICE.ORG' 'UNICODE' ) allButLast
		refuses: #( 'fOO' 'FoO' 'bar' 'Unesco' 'Openoffice.org' 'openoffice.org' )
]

{ #category : 'tests' }
SpellingLetterCaseTest >> testNameAfterApostrophe [

	| dictionary |
	dictionary := self dictionaryWithRules: #(  ) words: #( 'dell''Emilia' ).
	self assert: dictionary accepts: #( 'dell''Emilia' 'DELL''EMILIA' ) refuses: #( 'dell''emilia' )
]

{ #category : 'tests' }
SpellingLetterCaseTest >> testRefusedCaseEndsTheSearch [
	"The small letters are found, and KEEPCASE refuses the capital. The form with a dot is not tried then."

	| dictionary |
	dictionary := self dictionaryWithRules: #( 'KEEPCASE K' ) words: #( 'foo/K' 'Foo.' ).
	self assert: dictionary accepts: #( 'foo' ) refuses: #( 'Foo.' 'FOO.' )
]

{ #category : 'tests' }
SpellingLetterCaseTest >> testSharpS [

	| dictionary |
	dictionary := self dictionaryWithRules: #( 'CHECKSHARPS' 'KEEPCASE K' ) words: #( 'stra\u00dfe' 'mu\u00df/K' ).
	self
		assert: dictionary
		accepts: #( 'stra\u00dfe' 'Stra\u00dfe' 'STRASSE' 'STRA\u00dfE' 'MUSS' )
		refuses: #( 'strasse' 'MU\u00df' )
]

{ #category : 'tests' }
SpellingLetterCaseTest >> testTurkicLetters [
	"The small letter of a capital I has no dot in Turkish."

	| words |
	words := #( 'k\u0131z' 'istanbul' ).
	self
		assert: (self dictionaryWithRules: #( 'LANG tr_TR' ) words: words)
		accepts: #( 'KIZ' '\u0130STANBUL' '\u0130stanbul' )
		refuses: #( 'ISTANBUL' 'Istanbul' ).
	self assert: (self dictionaryWithRules: #(  ) words: words) accepts: #( 'ISTANBUL' 'Istanbul' ) refuses: #(  )
]

{ #category : 'tests' }
SpellingLetterCaseTest >> testWordForCapitalsGoesAway [
	"An entry such as `LK` also makes one for `LKS`. The other entry `Lk` replaces it."

	| lines |
	lines := #( 'SFX S Y 1' 'SFX S 0 s .' ).
	self assert: (self dictionaryWithRules: lines words: #( 'LK/S' )) accepts: #( 'LK' 'LKs' 'LKS' ) refuses: #( 'Lk' ).
	self assert: (self dictionaryWithRules: lines words: #( 'LK/S' 'Lk' )) accepts: #( 'LK' 'LKs' 'Lk' ) refuses: #( 'LKS' )
]
