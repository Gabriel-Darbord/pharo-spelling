Class {
	#name : 'SpellingReplacementTest',
	#superclass : 'SpellingPharoTestCase',
	#category : 'Spelling-Pharo-Tests',
	#package : 'Spelling-Pharo-Tests'
}

{ #category : 'tests' }
SpellingReplacementTest >> testCheckChangesNothing [

	| source |
	source := 'mesage
	"a mesage"'.
	self compile: source.
	checkedClass comment: 'I receve'.
	(checker findingsInClass: checkedClass) do: [ :each | each suggestions ].
	self assert: checkedClass comment equals: 'I receve'.
	self assert: (checkedClass >> #mesage) sourceCode equals: source
]

{ #category : 'tests' }
SpellingReplacementTest >> testClassComment [
	"The places stay right after a longer word."

	checkedClass comment: 'I receve a mesage. I receve the txet.'.
	(checker findingsInCommentOf: checkedClass) do: [ :each |
			each replaceWith: (each word = 'txet'
					 ifTrue: [ 'text' ]
					 ifFalse: [ 'much longer ' , each suggestions first ]) ].
	self assert: checkedClass comment equals: 'I much longer receive a much longer message. I much longer receive the text.'
]

{ #category : 'tests' }
SpellingReplacementTest >> testName [

	| finding |
	finding := (checker findingsInMethod: (self compile: 'mesage')) first.
	self deny: finding canReplace.
	self
		should: [ finding replaceWith: 'message' ]
		raise: Error
		whoseDescriptionIncludes: 'refactoring'
		description: 'a name is replaced'
]

{ #category : 'tests' }
SpellingReplacementTest >> testOrder [
	"The person replaces in the order of his or her choice."

	checkedClass comment: 'I receve a mesage.'.
	(checker findingsInCommentOf: checkedClass) reverseDo: [ :each | each replaceWith: each suggestions first ].
	self assert: checkedClass comment equals: 'I receive a message.'
]

{ #category : 'tests' }
SpellingReplacementTest >> testOutdated [
	"Somebody changed the comment after the check."

	| finding |
	checkedClass comment: 'I receve'.
	finding := (checker findingsInCommentOf: checkedClass) first.
	checkedClass comment: 'see the text'.
	self should: [ finding replaceWith: 'receive' ] raise: SpellingOutdatedCode.
	self assert: checkedClass comment equals: 'see the text'
]

{ #category : 'tests' }
SpellingReplacementTest >> testQuotesInMethod [
	"In the source a quote inside a string or a comment is doubled."

	| method |
	method := self compile: 'text
	"the ""text"" mesage"
	^ ''the ''''mesage'''' dont'''.
	(checker findingsInMethod: method) do: [ :each |
			each replaceWith: (each word = 'dont'
					 ifTrue: [ 'don''t' ]
					 ifFalse: [ 'message' ]) ].
	self assert: (checkedClass >> #text) sourceCode equals: 'text
	"the ""text"" message"
	^ ''the ''''message'''' don''''t'''.
	self assert: checkedClass new text equals: 'the ''message'' don''t'.
	self assert: (checkedClass protocolNameOfSelector: #text) equals: 'testing'
]
