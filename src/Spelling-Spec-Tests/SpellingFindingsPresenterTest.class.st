Class {
	#name : 'SpellingFindingsPresenterTest',
	#superclass : 'SpellingPharoTestCase',
	#instVars : [
		'presenter'
	],
	#category : 'Spelling-Spec-Tests',
	#package : 'Spelling-Spec-Tests'
}

{ #category : 'running' }
SpellingFindingsPresenterTest >> setUp [

	super setUp.
	checkedClass comment: 'I receve the mesage. a mesage txet'.
	presenter := SpellingWaitingPresenter on: (checker findingsInCommentOf: checkedClass) dictionary: checker dictionary
]

{ #category : 'tests' }
SpellingFindingsPresenterTest >> testAddWord [
	"All findings of the word leave the list."

	presenter table selectIndex: 2.
	presenter addButton click.
	self assert: (presenter findings collect: [ :each | each word ] as: Array) equals: #( 'receve' 'txet' ).
	self assert: (checker dictionary accepts: 'mesage')
]

{ #category : 'tests' }
SpellingFindingsPresenterTest >> testNameCannotBeReplaced [

	presenter := SpellingFindingsPresenter on: (checker findingsInMethod: (self compile: 'mesage')) dictionary: checker dictionary.
	presenter table selectIndex: 1.
	self deny: presenter replaceButton isEnabled
]

{ #category : 'tests' }
SpellingFindingsPresenterTest >> testNothingSelected [

	self assert: presenter table items size equals: 4.
	self deny: presenter replaceButton isEnabled.
	self deny: presenter addButton isEnabled
]

{ #category : 'tests' }
SpellingFindingsPresenterTest >> testReplaceOnlyAfterClick [
	"To select a suggestion only fills the input field."

	presenter table selectIndex: 1.
	presenter finishSearches.
	presenter suggestionList selectIndex: 1.
	self assert: checkedClass comment equals: 'I receve the mesage. a mesage txet'.
	presenter replaceButton click.
	self assert: checkedClass comment equals: 'I receive the mesage. a mesage txet'.
	self assert: presenter selectedFinding word equals: 'mesage'.
	self assert: presenter findings size equals: 3
]

{ #category : 'tests' }
SpellingFindingsPresenterTest >> testSelect [

	presenter table selectIndex: 1.
	self assert: presenter lineText text equals: 'I receve the mesage. a mesage txet'.
	self assert: presenter replaceButton isEnabled.
	presenter finishSearches.
	self assert: presenter suggestionList items asArray equals: #( 'receive' ).
	self assert: presenter replacementInput text equals: 'receive'
]

{ #category : 'tests' }
SpellingFindingsPresenterTest >> testSuggestionsComeLater [
	"The window does not wait for them, and shows none of another word."

	presenter table selectIndex: 1.
	self assertEmpty: presenter suggestionList items.
	presenter table selectIndex: 2.
	presenter finishSearches.
	self assert: presenter suggestionList items asArray equals: #( 'message' )
]

{ #category : 'tests' }
SpellingFindingsPresenterTest >> testSuggestionsKeepWhatIsWritten [

	presenter table selectIndex: 1.
	presenter replacementInput text: 'received'.
	presenter finishSearches.
	self assert: presenter replacementInput text equals: 'received'.
	self assert: presenter suggestionList items asArray equals: #( 'receive' )
]
