"
I test the analyses, the stems and the other forms of a word.
"
Class {
	#name : 'SpellingAnalysisTest',
	#superclass : 'SpellingTestCase',
	#category : 'Spelling-Tests-Analysing',
	#package : 'Spelling-Tests',
	#tag : 'Analysing'
}

{ #category : 'asserting' }
SpellingAnalysisTest >> assert: aDictionary describes: aString as: aCollection [

	self assert: ((aDictionary analysesOf: aString) collect: [ :each | each description ] as: Array) equals: aCollection
]

{ #category : 'building' }
SpellingAnalysisTest >> drinkDictionary [

	^ self
		  dictionaryWithRules:
		  #( 'PFX P Y 1' 'PFX P 0 un . dp:pfx_un sp:un' 'SFX S Y 1' 'SFX S 0 s . is:plur' 'SFX R Y 1' 'SFX R 0 able/PS . ds:der_able' )
		  words:
			  #( 'drink/S po:noun' 'drink/R po:verb al:drank al:drunk' 'drank po:verb st:drink is:past_1'
			     'drunk po:verb st:drink is:past_2' 'eat/R po:verb al:ate' 'ate po:verb st:eat is:past_1' )
]

{ #category : 'tests' }
SpellingAnalysisTest >> testAnalysisOfAffixes [

	| dictionary |
	dictionary := self drinkDictionary.
	self assert: dictionary describes: 'drink' as: #( 'st:drink po:noun' 'st:drink po:verb al:drank al:drunk' ).
	self assert: dictionary describes: 'drinks' as: #( 'st:drink po:noun is:plur' ).
	self
		assert: dictionary
		describes: 'undrinkables'
		as: #( 'dp:pfx_un sp:un st:drink po:verb al:drank al:drunk ds:der_able is:plur' )
]

{ #category : 'tests' }
SpellingAnalysisTest >> testAnalysisOfCompoundWord [

	| dictionary |
	dictionary := self
		              dictionaryWithRules: #( 'COMPOUNDFLAG C' 'SFX S Y 1' 'SFX S 0 s . is:plur' )
		              words: #( 'foot/C po:noun' 'ball/CS po:noun' ).
	self assert: dictionary describes: 'footballs' as: #( 'pa:foot st:foot po:noun pa:balls st:ball po:noun is:plur' ).
	self assert: (dictionary stemsOf: 'footballs') equals: #( 'football' ).
	self assert: (dictionary formsOf: 'football') equals: #( 'football' 'footballs' )
]

{ #category : 'tests' }
SpellingAnalysisTest >> testAnalysisOfWrongWord [

	self assertEmpty: (self drinkDictionary analysesOf: 'dronk').
	self assertEmpty: (self drinkDictionary stemsOf: 'dronk').
	self assertEmpty: (self drinkDictionary formsOf: 'dronk')
]

{ #category : 'tests' }
SpellingAnalysisTest >> testAnalysisWithoutFields [
	"The flag stands for the affix."

	| dictionary |
	dictionary := self dictionaryWithRules: #( 'SFX S Y 1' 'SFX S 0 s .' 'PFX P Y 1' 'PFX P 0 un .' ) words: #( 'word/SP' ).
	self assert: dictionary describes: 'words' as: #( 'st:word fl:S' ).
	self assert: dictionary describes: 'unwords' as: #( 'fl:P st:word fl:S' ).
	self assert: dictionary describes: 'unword' as: #( 'un st:word fl:P' )
]

{ #category : 'tests' }
SpellingAnalysisTest >> testForms [

	self assertCollection: (self drinkDictionary formsOf: 'eat') hasSameElements: #( 'eat' 'eatable' 'eatables' 'ate' )
]

{ #category : 'tests' }
SpellingAnalysisTest >> testFormsDo [

	| forms |
	forms := Set new.
	self drinkDictionary formsOf: 'ate' do: [ :each | forms add: each ].
	self assertCollection: forms hasSameElements: #( 'eat' 'eatable' 'eatables' 'ate' )
]

{ #category : 'tests' }
SpellingAnalysisTest >> testFormsLike [

	| dictionary |
	dictionary := self drinkDictionary.
	self assert: (dictionary formsOf: 'drinkable' like: 'drinks') equals: #( 'drinkables' ).
	self assert: (dictionary formsOf: 'undrinkable' like: 'drinks') equals: #( 'undrinkables' ).
	self assert: (dictionary formsOf: 'drink' like: 'ate') equals: #( 'drank' ).
	self assert: (dictionary formsOf: 'ate' like: 'drinkable') equals: #( 'eatable' ).
	self assertEmpty: (dictionary formsOf: 'eat' like: 'drunk')
]

{ #category : 'tests' }
SpellingAnalysisTest >> testFormsWithoutForbiddenOne [

	| dictionary |
	dictionary := self dictionaryWithRules: #( 'FORBIDDENWORD !' 'SFX S Y 1' 'SFX S 0 s .' ) words: #( 'sheep/S' 'sheeps/!' ).
	self assert: (dictionary formsOf: 'sheep') equals: #( 'sheep' )
]

{ #category : 'tests' }
SpellingAnalysisTest >> testStems [

	| dictionary |
	dictionary := self drinkDictionary.
	self assert: (dictionary stemsOf: 'drinks') equals: #( 'drink' ).
	self assert: (dictionary stemsOf: 'drank') equals: #( 'drink' ).
	self assert: (dictionary stemsOf: 'undrinkables') equals: #( 'undrinkable' )
]

{ #category : 'tests' }
SpellingAnalysisTest >> testTwoSuffixesFromTheRight [
	"With COMPLEXPREFIXES a word takes two prefixes, and the outer one is described first."

	| dictionary |
	dictionary := self
		              dictionaryWithRules: #( 'COMPLEXPREFIXES' 'PFX A Y 1' 'PFX A 0 tek . dp:in' 'PFX B Y 1' 'PFX B 0 met/A . dp:my' )
		              words: #( 'ouro/B' ).
	self assert: dictionary describes: 'tekmetouro' as: #( 'dp:in dp:my st:ouro' )
]
