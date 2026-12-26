"
I answer whether a compound word may be suggested. I accept compounds of at most `maximumParts` words.
"
Class {
	#name : 'SpellingCompoundJudge',
	#superclass : 'SpellingWordJudge',
	#instVars : [
		'compoundFinder',
		'maximumParts'
	],
	#category : 'Spelling-Core-Suggesting',
	#package : 'Spelling-Core',
	#tag : 'Suggesting'
}

{ #category : 'testing' }
SpellingCompoundJudge >> accepts: aString [
	"A compound cannot be suggested when a flag keeps one of its parts or the whole word back, or when it asks for a capital first letter."

	| form parts |
	form := rules mirrored: aString.
	parts := compoundFinder compoundOf: form.
	^ parts isNotNil and: [
			  parts size <= maximumParts and: [
					  (parts anySatisfy: [ :each | self keepsBack: each entry ]) not and: [
						  (parts last entry hasFlag: rules compounds forceUppercaseFlag) not and: [ (self isForbidden: form) not ] ] ] ]
]

{ #category : 'accessing' }
SpellingCompoundJudge >> maximumParts: aNumber [

	maximumParts := aNumber
]

{ #category : 'initialization' }
SpellingCompoundJudge >> setRules: aRules words: aWordTable [

	super setRules: aRules words: aWordTable.
	compoundFinder := aRules compounds allowCompounds
		                  ifTrue: [ SpellingCompoundFinder rules: rules words: words isBeforeHyphen: false ]
		                  ifFalse: [ SpellingNoCompoundFinder new ].
	compoundFinder beRemembering
]
