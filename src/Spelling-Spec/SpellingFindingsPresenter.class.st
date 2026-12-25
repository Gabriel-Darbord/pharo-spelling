"
I show the wrong words that a SpellingPharoChecker found. For the selected word I show its line and the suggestions.

```smalltalk
| checker |
checker := SpellingPharoChecker dictionary: (SpellingDictionary fromFile: 'en_US.aff').
(SpellingFindingsPresenter on: (checker findingsInPackage: 'Kernel' asPackage) dictionary: checker dictionary) open
```

- `Replace` puts the word of the input field in the place of the wrong one, in the image. A click on a suggestion only writes it into this field. For a part of a name the button is off: rename it with a refactoring.
- `Add word` tells the dictionary that the word is right, and all its findings leave the list. With `usePersonalFile:` the dictionary also writes it to a file.
- `Browse` opens the class or the method.

Code changes only after a click on `Replace`.
"
Class {
	#name : 'SpellingFindingsPresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'findings',
		'dictionary',
		'table',
		'lineText',
		'suggestionList',
		'replacementInput',
		'replaceButton',
		'addButton',
		'browseButton'
	],
	#category : 'Spelling-Spec',
	#package : 'Spelling-Spec'
}

{ #category : 'instance creation' }
SpellingFindingsPresenter class >> on: aCollection dictionary: aDictionary [
	"aCollection holds instances of SpellingFinding."

	^ self new
		  setFindings: aCollection dictionary: aDictionary;
		  yourself
]

{ #category : 'accessing - presenters' }
SpellingFindingsPresenter >> addButton [

	^ addButton
]

{ #category : 'actions' }
SpellingFindingsPresenter >> addWord [
	"Tell the dictionary that the selected word is right."

	self selectedFinding ifNotNil: [ :finding |
			dictionary add: finding word.
			self removeFindings: [ :each | dictionary accepts: each word ] ]
]

{ #category : 'actions' }
SpellingFindingsPresenter >> browse [

	self selectedFinding ifNotNil: [ :finding | finding browse ]
]

{ #category : 'accessing - presenters' }
SpellingFindingsPresenter >> browseButton [

	^ browseButton
]

{ #category : 'initialization' }
SpellingFindingsPresenter >> connectPresenters [

	table whenSelectionChangedDo: [ :selection | self showFinding: selection selectedItem ].
	suggestionList whenSelectionChangedDo: [ :selection | selection selectedItem ifNotNil: [ :word | replacementInput text: word ] ].
	self showFinding: nil
]

{ #category : 'layout' }
SpellingFindingsPresenter >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  spacing: 5;
		  add: table;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 5;
				   add: lineText;
				   add: suggestionList width: 200;
				   yourself)
		  height: 120;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 5;
				   add: replacementInput;
				   add: replaceButton expand: false;
				   add: addButton expand: false;
				   add: browseButton expand: false;
				   yourself)
		  expand: false;
		  yourself
]

{ #category : 'accessing' }
SpellingFindingsPresenter >> findings [
	"Answer the findings that are still in the list."

	^ findings
]

{ #category : 'initialization' }
SpellingFindingsPresenter >> initializePresenters [

	table := self newTable.
	table
		addColumn: (SpStringTableColumn title: 'Word' evaluated: [ :each | each word ]);
		addColumn: (SpStringTableColumn title: 'Kind' evaluated: [ :each | each kind ]);
		addColumn: (SpStringTableColumn title: 'Place' evaluated: [ :each | each location ]).
	lineText := self newText
		            beNotEditable;
		            yourself.
	suggestionList := self newList.
	replacementInput := self newTextInput.
	replaceButton := self newButton
		                 label: 'Replace';
		                 action: [ self replace ];
		                 yourself.
	addButton := self newButton
		             label: 'Add word';
		             action: [ self addWord ];
		             yourself.
	browseButton := self newButton
		                label: 'Browse';
		                action: [ self browse ];
		                yourself
]

{ #category : 'initialization' }
SpellingFindingsPresenter >> initializeWindow: aWindowPresenter [

	super initializeWindow: aWindowPresenter.
	aWindowPresenter
		title: 'Spelling';
		initialExtent: 800 @ 500
]

{ #category : 'accessing - presenters' }
SpellingFindingsPresenter >> lineText [

	^ lineText
]

{ #category : 'updating' }
SpellingFindingsPresenter >> removeFindings: aBlock [
	"Remove the findings for which aBlock answers true, and select the one that comes after them."

	| index |
	index := table selection selectedIndex.
	findings := findings reject: aBlock.
	self showFindings.
	findings ifNotEmpty: [ table selectIndex: (index min: findings size) ]
]

{ #category : 'actions' }
SpellingFindingsPresenter >> replace [
	"Change the code, and go on with the next finding. When the code is not the same as at the check, tell the person and change nothing."

	| finding |
	finding := self selectedFinding.
	(finding isNil or: [ replacementInput text isEmpty ]) ifTrue: [ ^ self ].
	[
		finding replaceWith: replacementInput text.
		self removeFindings: [ :each | each == finding ] ]
		on: SpellingOutdatedCode
		do: [ :error | self inform: error messageText , ' Check the code again.' ]
]

{ #category : 'accessing - presenters' }
SpellingFindingsPresenter >> replaceButton [

	^ replaceButton
]

{ #category : 'accessing - presenters' }
SpellingFindingsPresenter >> replacementInput [

	^ replacementInput
]

{ #category : 'accessing' }
SpellingFindingsPresenter >> selectedFinding [

	^ table selection selectedItem
]

{ #category : 'initialization' }
SpellingFindingsPresenter >> setFindings: aCollection dictionary: aDictionary [

	findings := aCollection asOrderedCollection.
	dictionary := aDictionary.
	self showFindings
]

{ #category : 'updating' }
SpellingFindingsPresenter >> showFinding: aFinding [
	"aFinding is nil when nothing is selected."

	| suggestions |
	suggestions := aFinding ifNil: [ #(  ) ] ifNotNil: [ :finding | finding suggestions ].
	lineText text: (aFinding ifNil: [ '' ] ifNotNil: [ :finding | finding line ]).
	suggestionList items: suggestions.
	replacementInput text: (suggestions ifEmpty: [ '' ] ifNotEmpty: [ suggestions first ]).
	replaceButton enabled: (aFinding isNotNil and: [ aFinding canReplace ]).
	addButton enabled: aFinding isNotNil.
	browseButton enabled: aFinding isNotNil
]

{ #category : 'updating' }
SpellingFindingsPresenter >> showFindings [

	table items: findings.
	table unselectAll.
	self showFinding: nil
]

{ #category : 'accessing - presenters' }
SpellingFindingsPresenter >> suggestionList [

	^ suggestionList
]

{ #category : 'accessing - presenters' }
SpellingFindingsPresenter >> table [

	^ table
]
