Class {
	#name : 'SpellingHungarianCompoundWordTest',
	#superclass : 'SpellingTestCase',
	#category : 'Spelling-Tests-Checking',
	#package : 'Spelling-Tests',
	#tag : 'Checking'
}

{ #category : 'tests' }
SpellingHungarianCompoundWordTest >> dictionaryWithWords: aCollection [

	^ self
		  dictionaryWithRules:
			  #( 'LANG hu_HU' 'COMPOUNDFLAG Y' 'COMPOUNDFORBIDFLAG X' 'COMPOUNDPERMITFLAG P' 'COMPOUNDWORDMAX 2' 'COMPOUNDSYLLABLE 6 aio'
			     'PFX U Y 2' 'PFX U 0 anti/P .' 'PFX U 0 ab/P .' 'SFX S Y 2' 'SFX S 0 i/Q .' 'SFX S 0 on .' 'SFX Q Y 1' 'SFX Q 0 ak .' )
		  words: aCollection
]

{ #category : 'tests' }
SpellingHungarianCompoundWordTest >> testLongPrefixIsAWord [

	| dictionary |
	dictionary := self dictionaryWithWords: #( 'foofoo/YU' 'barbar/Y' ).
	self assert: dictionary accepts: #( 'foofoobarbar' 'abfoofoobarbar' ) refuses: #( 'antifoofoobarbar' )
]

{ #category : 'tests' }
SpellingHungarianCompoundWordTest >> testSyllables [
	"Three words can have six syllables. An ending that nothing can follow does not count, and neither does the `i` that makes an adjective."

	| dictionary |
	dictionary := self dictionaryWithWords: #( 'foo/YS' 'bar/YS' ).
	self
		assert: dictionary
		accepts: #( 'foofoobar' 'foofoobaron' 'foofoofoo' 'foofoofooon' 'foofoofooi' )
		refuses: #( 'foofoofoobar' 'foofoofoobaron' )
]

{ #category : 'tests' }
SpellingHungarianCompoundWordTest >> testWordsJoinBeforeAHyphen [
	"Two words that are written apart come together when a hyphen and another word follow."

	| dictionary |
	dictionary := self dictionaryWithWords: #( 'forr\u00f3/F' 'v\u00edz/Y' 'tart\u00e1ly/Y' 'foo/YS' ).
	self
		assert: dictionary
		accepts: #( 'forr\u00f3v\u00edz-tart\u00e1ly' 'fooiv\u00edz-tart\u00e1ly' 'foofoofoofoofoofoofoo-foo' )
		refuses: #( 'forr\u00f3v\u00edz' 'tart\u00e1ly-forr\u00f3v\u00edz' 'fooiv\u00edz' )
]
