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
SpellingHungarianCompoundWordTest >> testWordsJoinBeforeAHyphen [
	"Two words that are written apart come together when a hyphen and another word follow."

	| dictionary |
	dictionary := self dictionaryWithWords: #( 'forr\u00f3/F' 'v\u00edz/Y' 'tart\u00e1ly/Y' 'foo/YS' ).
	self
		assert: dictionary
		accepts: #( 'forr\u00f3v\u00edz-tart\u00e1ly' 'fooiv\u00edz-tart\u00e1ly' 'foofoofoofoofoofoofoo-foo' )
		refuses: #( 'forr\u00f3v\u00edz' 'tart\u00e1ly-forr\u00f3v\u00edz' 'fooiv\u00edz' )
]
