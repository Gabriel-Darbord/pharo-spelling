Class {
	#name : 'SpellingAffixedWordTest',
	#superclass : 'SpellingTestCase',
	#category : 'Spelling-Tests-Checking',
	#package : 'Spelling-Tests',
	#tag : 'Checking'
}

{ #category : 'tests' }
SpellingAffixedWordTest >> testCircumfix [
	"The German participle takes both parts or none."

	| dictionary |
	dictionary := self
		              dictionaryWithRules: #( 'CIRCUMFIX X' 'PFX G Y 1' 'PFX G 0 ge/X .' 'SFX T Y 1' 'SFX T en t/GX .' )
		              words: #( 'machen/T' ).
	self assert: dictionary accepts: #( 'machen' 'gemacht' ) refuses: #( 'macht' 'gemachen' )
]

{ #category : 'tests' }
SpellingAffixedWordTest >> testComplexPrefixes [
	"With this option, two prefixes and one suffix can stand at a word."

	| dictionary |
	dictionary := self
		              dictionaryWithRules:
		              #( 'COMPLEXPREFIXES' 'PFX A Y 1' 'PFX A 0 un/B .' 'PFX B Y 1' 'PFX B 0 re .' 'SFX S Y 1' 'SFX S 0 s .' )
		              words: #( 'lock/AS' ).
	self assert: dictionary accepts: #( 'unlock' 'reunlock' 'reunlocks' ) refuses: #( 'relock' 'unrelock' )
]

{ #category : 'tests' }
SpellingAffixedWordTest >> testForbiddenWord [
	"A forbidden word forbids the forms that affixes would make too."

	| dictionary |
	dictionary := self
		              dictionaryWithRules: #( 'FORBIDDENWORD !' 'SFX S Y 1' 'SFX S 0 s .' )
		              words: #( 'sheep/S' 'sheeps/!' 'foo/S!' ).
	self assert: dictionary accepts: #( 'sheep' ) refuses: #( 'sheeps' 'Sheeps' 'foo' 'foos' )
]

{ #category : 'tests' }
SpellingAffixedWordTest >> testNeededAffix [

	| dictionary |
	dictionary := self dictionaryWithRules: #( 'NEEDAFFIX X' 'SFX S Y 1' 'SFX S 0 s .' ) words: #( 'scissor/XS' ).
	self assert: dictionary accepts: #( 'scissors' ) refuses: #( 'scissor' )
]

{ #category : 'tests' }
SpellingAffixedWordTest >> testPrefixAndSuffixCrossOver [

	| dictionary |
	dictionary := self
		              dictionaryWithRules: #( 'PFX U Y 1' 'PFX U 0 un .' 'PFX R N 1' 'PFX R 0 re .' 'SFX S Y 1' 'SFX S 0 s .' )
		              words: #( 'lock/URS' ).
	self assert: dictionary accepts: #( 'unlock' 'unlocks' 'relock' 'locks' ) refuses: #( 'relocks' 'unrelock' )
]

{ #category : 'tests' }
SpellingAffixedWordTest >> testRareWord [

	| lines |
	lines := #( 'WARN W' ).
	self assert: (self dictionaryWithRules: lines words: #( 'foo/W' )) accepts: #( 'foo' ) refuses: #(  ).
	self assert: (self dictionaryWithRules: (lines copyWith: 'FORBIDWARN') words: #( 'foo/W' )) accepts: #(  ) refuses: #( 'foo' )
]

{ #category : 'tests' }
SpellingAffixedWordTest >> testSuffix [

	| dictionary |
	dictionary := self
		              dictionaryWithRules: #( 'SFX D Y 3' 'SFX D 0 ed [^ey]' 'SFX D 0 d e' 'SFX D y ied [^aeiou]y' )
		              words: #( 'work/D' 'bake/D' 'cry/D' 'play' ).
	self assert: dictionary accepts: #( 'work' 'worked' 'baked' 'cried' 'play' ) refuses: #( 'bakeed' 'cryed' 'played' 'ed' )
]

{ #category : 'tests' }
SpellingAffixedWordTest >> testTwoSuffixes [

	| dictionary |
	dictionary := self dictionaryWithRules: #( 'SFX A Y 1' 'SFX A 0 able/N .' 'SFX N Y 1' 'SFX N 0 s .' ) words: #( 'drink/A' ).
	self assert: dictionary accepts: #( 'drinkable' 'drinkables' ) refuses: #( 'drinks' 'drinkablesable' )
]

{ #category : 'tests' }
SpellingAffixedWordTest >> testWholeWordCanBeStripped [

	| lines |
	lines := #( 'SFX S Y 1' 'SFX S go went go' ).
	self assert: (self dictionaryWithRules: lines words: #( 'go/S' )) accepts: #( 'go' ) refuses: #( 'went' ).
	self
		assert: (self dictionaryWithRules: (lines copyWithFirst: 'FULLSTRIP') words: #( 'go/S' ))
		accepts: #( 'go' 'went' )
		refuses: #( 'goes' )
]
