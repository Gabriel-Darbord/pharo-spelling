Class {
	#name : 'SpellingCompoundWordTest',
	#superclass : 'SpellingTestCase',
	#category : 'Spelling-Tests-Checking',
	#package : 'Spelling-Tests',
	#tag : 'Checking'
}

{ #category : 'tests' }
SpellingCompoundWordTest >> testAffixesInside [

	| lines words |
	lines := #( 'COMPOUNDFLAG C' 'SFX S Y 1' 'SFX S 0 s .' ).
	words := #( 'foo/CS' 'bar/CS' ).
	self assert: (self dictionaryWithRules: lines words: words) accepts: #( 'foobars' ) refuses: #( 'foosbar' ).
	self
		assert: (self dictionaryWithRules: #( 'COMPOUNDFLAG C' 'COMPOUNDPERMITFLAG P' 'SFX S Y 1' 'SFX S 0 s/P .' ) words: words)
		accepts: #( 'foobars' 'foosbar' )
		refuses: #( 'foossbar' )
]

{ #category : 'tests' }
SpellingCompoundWordTest >> testAnyPlace [

	| dictionary |
	dictionary := self dictionaryWithRules: #( 'COMPOUNDFLAG C' ) words: #( 'foo/C' 'bar/C' 'xy/C' 'baz' ).
	self assert: dictionary accepts: #( 'foobar' 'barfoo' 'foobarfoo' 'Foobar' 'FOOBAR' ) refuses: #( 'foobaz' 'fooxy' 'fooBar' )
]

{ #category : 'tests' }
SpellingCompoundWordTest >> testCapitalOfLastPart [
	"Finnish asks for a capital in a compound word that ends with a name."

	| dictionary |
	dictionary := self dictionaryWithRules: #( 'COMPOUNDFLAG C' 'FORCEUCASE U' ) words: #( 'foo/C' 'bar/CU' ).
	self assert: dictionary accepts: #( 'Foobar' 'FOOBAR' 'barfoo' ) refuses: #( 'foobar' )
]

{ #category : 'tests' }
SpellingCompoundWordTest >> testForbiddenEnd [
	"A forbidden word is not the end of a longer one when it can be cut into three parts or more. As two parts, it can be the end."

	self
		assert:
		(self
			 dictionaryWithRules: #( 'COMPOUNDFLAG C' 'FORBIDDENWORD F' )
			 words: #( 'foo/C' 'bar/C' 'word/C' 'foobar/F' 'barwordfoo/F' ))
		accepts: #( 'barword' 'wordfoobar' )
		refuses: #( 'foobar' 'barwordfoo' 'foobarwordfoo' )
]

{ #category : 'tests' }
SpellingCompoundWordTest >> testForbiddenForm [
	"A forbidden word with an affix is no last part, and no other way to cut the word is tried. The same is true for an earlier part."

	| rules |
	rules := #( 'COMPOUNDFLAG C' 'FORBIDDENWORD F' 'PFX U Y 1' 'PFX U 0 un/C .' 'SFX S Y 1' 'SFX S 0 s .' ).
	self
		assert: (self dictionaryWithRules: rules words: #( 'foo/C' 'house/C' 'boats/C' 'houseboat/FCS' ))
		accepts: #( 'fooboats' )
		refuses: #( 'houseboats' 'foohouseboats' ).
	self assert: (self dictionaryWithRules: rules words: #( 'do/U' 'undone/C' 'bar/C' )) accepts: #( 'undonebar' ) refuses: #(  ).
	self
		assert: (self dictionaryWithRules: rules words: #( 'do/UF' 'undone/C' 'bar/C' ))
		accepts: #( 'undone' 'barundone' )
		refuses: #( 'undonebar' )
]

{ #category : 'tests' }
SpellingCompoundWordTest >> testFormThatIsNoLastPart [
	"The last part takes no prefix with COMPOUNDFORBIDFLAG. It takes a suffix with this flag only when the part has no other affix. When the part has a prefix too, no other way to make it is tried."

	| rules words |
	rules := #( 'COMPOUNDFLAG C' 'COMPOUNDFORBIDFLAG X' 'COMPOUNDPERMITFLAG P' 'PFX A Y 2' 'PFX A 0 pe/P .' 'PFX A 0 pi/PX .'
	            'SFX B Y 1' 'SFX B 0 sa/PX .' 'SFX D Y 1' 'SFX D 0 sa .' ).
	words := #( 'bar/C' 'foo/CAB' ).
	self
		assert: (self dictionaryWithRules: rules words: words)
		accepts: #( 'barfoo' 'barpefoo' 'barfoosa' )
		refuses: #( 'barpifoo' 'barpefoosa' ).
	self
		assert: (self dictionaryWithRules: rules words: (words copyWith: 'pefoo/CD'))
		accepts: #( 'pefoosa' 'barpefoo' )
		refuses: #( 'barpefoosa' )
]

{ #category : 'tests' }
SpellingCompoundWordTest >> testFormThatIsNoPart [
	"A form with COMPOUNDFORBIDFLAG is no part of a compound word when another part or a second suffix follows it."

	| dictionary |
	dictionary := self
		              dictionaryWithRules:
		              #( 'COMPOUNDFLAG C' 'COMPOUNDMIN 3' 'COMPOUNDFORBIDFLAG F' 'SFX A Y 1' 'SFX A 0 ing/FB .' 'SFX B Y 1' 'SFX B 0 s .' )
		              words: #( 'paint/CA' 'house/C' ).
	self assert: dictionary accepts: #( 'housepaint' 'painting' 'paintings' ) refuses: #( 'paintinghouse' 'housepaintings' )
]

{ #category : 'tests' }
SpellingCompoundWordTest >> testLongCompoundWithMistake [
	"A compound of three words is refused when a simple word is one mistake away."

	| dictionary |
	dictionary := self dictionaryWithRules: #( 'COMPOUNDFLAG C' 'COMPOUNDMIN 2' ) words: #( 'ab/C' 'cd/C' 'ef/C' 'abcdfe' ).
	self assert: dictionary accepts: #( 'abcd' 'efcdab' ) refuses: #( 'abcdef' )
]

{ #category : 'tests' }
SpellingCompoundWordTest >> testLongWordTakesLittleTime [
	"Without a memory of the ends that lead to nothing, this word takes longer than anyone can wait."

	| dictionary |
	dictionary := self dictionaryWithRules: #( 'COMPOUNDFLAG C' 'COMPOUNDMIN 1' ) words: #( 'a/C' 'aa/C' 'aaa/C' ).
	self should: [ dictionary accepts: (String new: 60 withAll: $a) , 'b' ] notTakeMoreThan: 5 seconds
]

{ #category : 'tests' }
SpellingCompoundWordTest >> testNoShortestLength [
	"With a length of 0 a part still has a character."

	self
		assert: (self
				 dictionaryWithRules: #( 'CHECKCOMPOUNDCASE' 'CHECKCOMPOUNDTRIPLE' 'COMPOUNDBEGIN C' 'ONLYINCOMPOUND X' 'COMPOUNDMIN 0' )
				 words: #( 'foo/CX' ))
		accepts: #(  )
		refuses: #( 'foo' 'foofoo' 'foob' 'f' ).
	self
		assert:
		(self dictionaryWithRules: #( 'COMPOUNDFLAG C' 'CHECKCOMPOUNDTRIPLE' 'COMPOUNDMIN 0' ) words: #( 'foo/C' 'oat/C' 'a/C' ))
		accepts: #( 'foofoo' 'afoo' )
		refuses: #( 'foooat' 'foob' )
]

{ #category : 'tests' }
SpellingCompoundWordTest >> testNumberOfParts [

	self
		assert:
		(self dictionaryWithRules: #( 'COMPOUNDFLAG C' 'COMPOUNDWORDMAX 2' 'COMPOUNDROOT R' ) words: #( 'foo/C' 'bar/C' 'snowman/CR' ))
		accepts: #( 'barfoo' )
		refuses: #( 'barsnowman' 'barbarfoo' ).
	self
		assert:
		(self dictionaryWithRules: #( 'COMPOUNDFLAG C' 'COMPOUNDWORDMAX 2' 'COMPOUNDSYLLABLE 4 ao' ) words: #( 'foo/C' 'bar/C' ))
		accepts: #( 'barfoo' 'barbarfoo' )
		refuses: #( 'barfoofoo' )
]

{ #category : 'tests' }
SpellingCompoundWordTest >> testPartOnlyInside [

	| dictionary |
	dictionary := self dictionaryWithRules: #( 'COMPOUNDFLAG C' 'ONLYINCOMPOUND O' ) words: #( 'foo/C' 'pseudo/CO' ).
	self assert: dictionary accepts: #( 'pseudofoo' ) refuses: #( 'pseudo' )
]

{ #category : 'tests' }
SpellingCompoundWordTest >> testPatternWithEmptySide [
	"A length of 0 does not let a pattern look before the word."

	self
		assert: (self
				 dictionaryWithRules: #( 'COMPOUNDFLAG C' 'COMPOUNDMIN 0' 'CHECKCOMPOUNDPATTERN 1' 'CHECKCOMPOUNDPATTERN o b' )
				 words: #( 'foo/C' 'bar/C' ))
		accepts: #( 'barfoo' )
		refuses: #( 'foobar' 'foob' )
]

{ #category : 'tests' }
SpellingCompoundWordTest >> testPlaces [

	| dictionary |
	dictionary := self
		              dictionaryWithRules: #( 'COMPOUNDBEGIN B' 'COMPOUNDMIDDLE M' 'COMPOUNDEND E' )
		              words: #( 'start/B' 'inside/M' 'last/E' ).
	self
		assert: dictionary
		accepts: #( 'startlast' 'startinsidelast' 'startinsideinsidelast' )
		refuses: #( 'laststart' 'startinside' 'insidelast' 'startstart' )
]

{ #category : 'tests' }
SpellingCompoundWordTest >> testRefusedJoints [

	| words |
	words := #( 'foo/C' 'bar/C' 'opera/C' 'eel/C' 'bare/C' 'Bee/C' ).
	self
		assert: (self dictionaryWithRules: #( 'COMPOUNDFLAG C' 'CHECKCOMPOUNDDUP' ) words: words)
		accepts: #( 'foobar' 'foobarfoo' )
		refuses: #( 'foofoo' ).
	self
		assert: (self dictionaryWithRules: #( 'COMPOUNDFLAG C' 'CHECKCOMPOUNDTRIPLE' ) words: words)
		accepts: #( 'foobar' )
		refuses: #( 'fooopera' 'bareeel' ).
	self
		assert: (self dictionaryWithRules: #( 'COMPOUNDFLAG C' 'CHECKCOMPOUNDCASE' ) words: words)
		accepts: #( 'Beefoo' )
		refuses: #( 'fooBee' ).
	self
		assert: (self dictionaryWithRules: #( 'COMPOUNDFLAG C' 'CHECKCOMPOUNDPATTERN 1' 'CHECKCOMPOUNDPATTERN o b' ) words: words)
		accepts: #( 'barfoo' )
		refuses: #( 'foobar' )
]

{ #category : 'tests' }
SpellingCompoundWordTest >> testReplacedJoint [

	| dictionary |
	dictionary := self
		              dictionaryWithRules: #( 'COMPOUNDFLAG C' 'CHECKCOMPOUNDPATTERN 1' 'CHECKCOMPOUNDPATTERN o b z' )
		              words: #( 'moto/C' 'bar/C' ).
	self assert: dictionary accepts: #( 'motzar' 'barmoto' ) refuses: #( 'motobar' )
]

{ #category : 'tests' }
SpellingCompoundWordTest >> testReplacementAtTheEnds [
	"CHECKCOMPOUNDREP refuses a compound word that a replacement turns into a word. A replacement for the start or the end of a word is not tried."

	| words |
	words := #( 'veg/C' 'kep/C' 'vegkepp' ).
	self
		assert: (self dictionaryWithRules: #( 'COMPOUNDFLAG C' 'CHECKCOMPOUNDREP' 'REP 1' 'REP ^vegkep$ vegkepp' ) words: words)
		accepts: #( 'vegkep' )
		refuses: #(  ).
	self
		assert: (self dictionaryWithRules: #( 'COMPOUNDFLAG C' 'CHECKCOMPOUNDREP' 'REP 1' 'REP vegkep vegkepp' ) words: words)
		accepts: #( 'kepveg' )
		refuses: #( 'vegkep' )
]

{ #category : 'tests' }
SpellingCompoundWordTest >> testReplacementsCanOverlap [

	| dictionary |
	dictionary := self
		              dictionaryWithRules: #( 'COMPOUNDFLAG C' 'COMPOUNDMIN 1' 'CHECKCOMPOUNDREP' 'REP 1' 'REP oo b' )
		              words: #( 'o/C' 'oox/C' 'obx' ).
	self assert: dictionary accepts: #( 'oox' ) refuses: #( 'ooox' )
]

{ #category : 'tests' }
SpellingCompoundWordTest >> testSequences [
	"The English dictionary writes the ordinal numbers so."

	| dictionary |
	dictionary := self
		              dictionaryWithRules:
		              #( 'COMPOUNDMIN 1' 'ONLYINCOMPOUND c' 'COMPOUNDRULE 2' 'COMPOUNDRULE n*1t' 'COMPOUNDRULE n*mp' )
		              words: #( '0/nm' '1/n1' '2/nm' '3/nm' '1st/p' '1th/tc' '2nd/p' '2th/tc' ).
	self assert: dictionary accepts: #( '1st' '21st' '11th' '12th' '312th' '22nd' ) refuses: #( '11st' '12nd' '1th' '2th' '22th' )
]

{ #category : 'tests' }
SpellingCompoundWordTest >> testSequencesHaveNoChecksAtJoints [
	"The checks for two neighbours are not for COMPOUNDRULE: the digits of `99a` can be the same."

	| dictionary |
	dictionary := self
		              dictionaryWithRules:
		              #( 'COMPOUNDMIN 1' 'CHECKCOMPOUNDDUP' 'CHECKCOMPOUNDTRIPLE' 'COMPOUNDRULE 1' 'COMPOUNDRULE A*B' )
		              words: #( '9/A' '9-es/B' 'foo/A' 'ox/B' ).
	self assert: dictionary accepts: #( '999-es' 'fooox' ) refuses: #( '9-es9-es' )
]

{ #category : 'tests' }
SpellingCompoundWordTest >> testShortParts [

	self
		assert: (self dictionaryWithRules: #( 'COMPOUNDFLAG C' 'COMPOUNDMIN 1' ) words: #( 'foo/C' 'x/C' ))
		accepts: #( 'foox' 'xfoo' )
		refuses: #( 'fo' )
]

{ #category : 'tests' }
SpellingCompoundWordTest >> testSimplifiedTriple [
	"As in Norwegian, where `till` and `late` make `tillate`."

	| dictionary |
	dictionary := self
		              dictionaryWithRules: #( 'COMPOUNDFLAG C' 'CHECKCOMPOUNDTRIPLE' 'SIMPLIFIEDTRIPLE' )
		              words: #( 'till/C' 'late/C' 'lang/C' ).
	self assert: dictionary accepts: #( 'tillate' 'tillang' ) refuses: #( 'tilllate' 'tilllang' )
]

{ #category : 'tests' }
SpellingCompoundWordTest >> testUsualMistakes [
	"Two parts would make the first word, but it is the usual mistake for a word of the dictionary."

	| words |
	words := #( 'szer/C' 'v\u00edz/C' 'szerviz' ).
	self
		assert: (self dictionaryWithRules: #( 'COMPOUNDFLAG C' 'CHECKCOMPOUNDREP' 'REP 1' 'REP \u00ed i' ) words: words)
		accepts: #( 'szerviz' 'v\u00edzszer' )
		refuses: #( 'szerv\u00edz' )
]

{ #category : 'tests' }
SpellingCompoundWordTest >> testWordsWrittenApart [

	| rules words |
	rules := #( 'COMPOUNDFLAG C' 'SFX S Y 1' 'SFX S 0 s .' ).
	words := #( 'foo/C' 'bar/CS' ).
	self assert: (self dictionaryWithRules: rules words: words) accepts: #( 'foobar' 'foobars' ) refuses: #(  ).
	self
		assert: (self dictionaryWithRules: rules words: (words copyWith: 'foo bar'))
		accepts: #( 'barfoo' 'foobars' )
		refuses: #( 'foobar' ).
	self
		assert: (self dictionaryWithRules: rules words: (words copyWith: 'foo bar/S'))
		accepts: #( 'barfoo' )
		refuses: #( 'foobar' 'foobars' )
]
