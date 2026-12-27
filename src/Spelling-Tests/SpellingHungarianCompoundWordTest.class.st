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
SpellingHungarianCompoundWordTest >> testForbiddenWordBeforeAHyphen [
	"The dictionary forbids `hidegv\u00edz`, because `hideg v\u00edz` is written apart. Two parts can still come together before a hyphen. Three cannot, and here `tan\u00e1r\u00far` is first found as three."

	| rules |
	rules := #( 'LANG hu_HU' 'COMPOUNDFLAG Y' 'FORBIDDENWORD W' 'COMPOUNDMIN 2' ).
	self
		assert: (self dictionaryWithRules: rules words: #( 'hideg/F' 'v\u00edz/Y' 'csap' 'hidegv\u00edz/W' ))
		accepts: #( 'hidegv\u00edz-csap' )
		refuses: #( 'hidegv\u00edz' 'csap-hidegv\u00edz' ).
	self
		assert:
		(self dictionaryWithRules: rules words: #( 'tan/Y' '\u00e1r/Y' 'tan\u00e1r/Y' '\u00far/Y' 'csap' 'tan\u00e1r\u00far/W' ))
		accepts: #( 'tan\u00e1r-csap' )
		refuses: #( 'tan\u00e1r\u00far-csap' )
]

{ #category : 'tests' }
SpellingHungarianCompoundWordTest >> testLongPrefixIsAWord [

	| dictionary |
	dictionary := self dictionaryWithWords: #( 'foofoo/YU' 'barbar/Y' ).
	self assert: dictionary accepts: #( 'foofoobarbar' 'abfoofoobarbar' ) refuses: #( 'antifoofoobarbar' )
]

{ #category : 'tests' }
SpellingHungarianCompoundWordTest >> testMistakeBeforeAHyphen [
	"A long compound word is refused when its start is a simple word with at most one mistake, but not before a hyphen."

	self
		assert: (self
				 dictionaryWithRules: #( 'LANG hu_HU' 'COMPOUNDFLAG Y' 'COMPOUNDWORDMAX 2' 'COMPOUNDSYLLABLE 6 aeiou'
				    'COMPOUNDMIN 2' )
				 words: #( 'fej/Y' 'lik/Y' 'agy/Y' 'kutya/Y' 'fejlik' ))
		accepts: #( 'fejlik' 'fejlikagy-kutya' )
		refuses: #( 'fejlikagy' )
]

{ #category : 'tests' }
SpellingHungarianCompoundWordTest >> testMoreWordsAfterAMovableOne [
	"A compound word before a hyphen can have five words more, but only when its first word is a movable one."

	| rules |
	rules := #( 'LANG hu_HU' 'COMPOUNDFLAG Y' 'COMPOUNDBEGIN v' 'COMPOUNDWORDMAX 2' 'COMPOUNDROOT y' 'COMPOUNDSYLLABLE 6 aeio' ).
	self
		assert: (self dictionaryWithRules: rules words: #( 'barabara/v' 'banana/Yy' 'foko/Y' ))
		accepts: #( 'barabarafoko-foko' )
		refuses: #( 'barabarabanana-foko' ).
	self
		assert: (self dictionaryWithRules: rules words: #( 'barabara/Y' 'banana/Yy' 'foko/Y' ))
		accepts: #( 'barabarabanana-foko' )
		refuses: #( 'barabarabanana' )
]

{ #category : 'tests' }
SpellingHungarianCompoundWordTest >> testMovableByTwoAffixes [
	"A suffix with the flag `x` or `%` makes a movable word when there is a second affix."

	self
		assert: (self
				 dictionaryWithRules:
					 #( 'LANG hu_HU' 'COMPOUNDFLAG Y' 'PFX U Y 1' 'PFX U 0 pre .' 'SFX S Y 3' 'SFX S 0 en/x .' 'SFX S 0 on/T .' 'SFX S 0 ul/T% .'
					    'SFX T Y 1' 'SFX T 0 ra .' )
				 words: #( 'foo/US' 'bar/Y' 'baz' ))
		accepts: #( 'prefooenbar-baz' 'prefooulbar-baz' 'fooulrabar-baz' )
		refuses: #( 'fooenbar-baz' 'prefooenbar' 'prefooonbar-baz' 'fooonrabar-baz' )
]

{ #category : 'tests' }
SpellingHungarianCompoundWordTest >> testMovableForm [
	"A form with a suffix moves only when the dictionary has no word that is written like it."

	| rules |
	rules := #( 'LANG hu_HU' 'COMPOUNDFLAG Y' 'COMPOUNDPERMITFLAG P' 'COMPOUNDWORDMAX 2' 'COMPOUNDSYLLABLE 6 aeiou'
	            'SFX L Y 1' 'SFX L 0 ul .' ).
	self
		assert: (self dictionaryWithRules: rules words: #( 'csend/YL' 'kutya/Y' ))
		accepts: #( 'csendulkutya-kutya' )
		refuses: #( 'csendulkutya' ).
	self
		assert: (self dictionaryWithRules: rules words: #( 'csend/YL' 'csendul' 'kutya/Y' ))
		accepts: #( 'csendkutya' )
		refuses: #( 'csendulkutya-kutya' )
]

{ #category : 'tests' }
SpellingHungarianCompoundWordTest >> testMovableHomonym [
	"Only the first entry of a word says whether the word moves."

	| rules |
	rules := #( 'LANG hu_HU' 'COMPOUNDFLAG Y' 'COMPOUNDWORDMAX 2' 'COMPOUNDSYLLABLE 6 aeiou' ).
	self
		assert: (self dictionaryWithRules: rules words: #( 'csendul/F' 'csendul' 'kutya/Y' ))
		accepts: #( 'csendulkutya-kutya' )
		refuses: #( 'csendulkutya' ).
	self
		assert: (self dictionaryWithRules: rules words: #( 'csendul' 'csendul/F' 'kutya/Y' ))
		accepts: #(  )
		refuses: #( 'csendulkutya-kutya' )
]

{ #category : 'tests' }
SpellingHungarianCompoundWordTest >> testSyllableBeforeAnEnding [
	"The `i` that makes an adjective does not count before another ending either."

	self
		assert: (self
				 dictionaryWithRules:
					 #( 'LANG hu_HU' 'COMPOUNDFLAG Y' 'COMPOUNDWORDMAX 2' 'COMPOUNDSYLLABLE 6 aio' 'SFX S Y 2' 'SFX S 0 i/Q .' 'SFX S 0 a/Q .'
					    'SFX Q Y 1' 'SFX Q 0 hoz .' )
				 words: #( 'foo/YS' ))
		accepts: #( 'foofoofooihoz' )
		refuses: #( 'foofoofooahoz' )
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
SpellingHungarianCompoundWordTest >> testWordWithHyphenAtItsEnd [

	self
		assert: (self dictionaryWithRules: #( 'LANG hu_HU' ) words: #( 'foobar-' 'baz' ))
		accepts: #( 'foobar-' 'foobar-baz' )
		refuses: #( 'foobar' 'baz-foobar' ).
	self assert: (self dictionaryWithRules: #(  ) words: #( 'foobar-' 'baz' )) accepts: #( 'foobar-' ) refuses: #( 'foobar-baz' )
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
