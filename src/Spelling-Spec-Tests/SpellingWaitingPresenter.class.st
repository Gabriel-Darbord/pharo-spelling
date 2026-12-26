"
I am the window for the tests. A search for suggestions waits until the test asks for its end, so the test decides what the person does before.
"
Class {
	#name : 'SpellingWaitingPresenter',
	#superclass : 'SpellingFindingsPresenter',
	#instVars : [
		'waiting'
	],
	#category : 'Spelling-Spec-Tests',
	#package : 'Spelling-Spec-Tests'
}

{ #category : 'actions' }
SpellingWaitingPresenter >> finishSearches [
	"End all searches, also those that nobody waits for any more."

	waiting do: [ :each | each value ].
	waiting removeAll
]

{ #category : 'initialization' }
SpellingWaitingPresenter >> initialize [

	super initialize.
	waiting := OrderedCollection new
]

{ #category : 'private' }
SpellingWaitingPresenter >> search: aBlock thenDo: anotherBlock [

	waiting add: [ anotherBlock value: aBlock value ]
]
