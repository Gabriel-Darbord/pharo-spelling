"
I answer the other forms of a word: all of them, or the one that is made like the form of another word.

```smalltalk
aDictionary formsOf: 'cat'. ""#('cat' 'cats')""
aDictionary formsOf: 'drink' like: 'eaten'. ""#('drunk')""
```

An irregular form is an entry of its own. The fields `st:` and `al:` tie it to its stem:

```
drink al:drunk
drunk st:drink is:past_2
```
"
Class {
	#name : 'SpellingInflector',
	#superclass : 'Object',
	#instVars : [
		'words',
		'analyzer',
		'checker',
		'formFinder',
		'rules'
	],
	#category : 'Spelling-Core-Analysing',
	#package : 'Spelling-Core',
	#tag : 'Analysing'
}

{ #category : 'instance creation' }
SpellingInflector class >> rules: aRules words: aWordTable analyzer: anAnalyzer checker: aChecker [

	^ self new
		  setRules: aRules
		  words: aWordTable
		  analyzer: anAnalyzer
		  checker: aChecker;
		  yourself
]

{ #category : 'private' }
SpellingInflector >> addEntriesOf: aString to: aCollection [

	(words at: (rules mirrored: aString)) ifNotNil: [ :first |
		first homonymsDo: [ :entry | (aCollection includes: entry) ifFalse: [ aCollection add: entry ] ] ]
]

{ #category : 'private' }
SpellingInflector >> entriesOf: anEntry [
	"Answer anEntry, the entries of its stem when it is an irregular form, and all other irregular forms of this stem."

	| entries |
	entries := OrderedCollection with: anEntry.
	(anEntry fieldsNamed: 'st:') do: [ :stem | self addEntriesOf: stem to: entries ].
	entries copy do: [ :entry | (entry fieldsNamed: 'al:') do: [ :word | self addEntriesOf: word to: entries ] ].
	^ entries
]

{ #category : 'finding' }
SpellingInflector >> formsOf: aString [
	"Answer all forms of the stems of aString. A compound word keeps its first parts."

	| forms |
	forms := OrderedCollection new.
	self formsOf: aString do: [ :form | forms add: form ].
	^ forms removeDuplicates asArray
]

{ #category : 'finding' }
SpellingInflector >> formsOf: aString do: aBlock [
	"Evaluate aBlock with each form, as soon as it is made. A form that is made in two ways comes twice."

	(analyzer analysesOf: aString) do: [ :analysis |
			self formsOfStemOf: analysis with: formFinder do: [ :form |
					| text |
					text := self textOf: form after: analysis.
					(checker accepts: text) ifTrue: [ aBlock value: text ] ] ]
]

{ #category : 'finding' }
SpellingInflector >> formsOf: aString like: anotherString [
	"Answer the forms of aString that are made as anotherString is made of its stem. Both words can be any form. Each analysis of the two words can give another form."

	| analyses forms |
	analyses := analyzer analysesOf: aString.
	forms := OrderedCollection new.
	((analyzer analysesOf: anotherString) collect: [ :each | each inflection ] as: OrderedCollection) removeDuplicates do: [
			:inflection |
			analyses do: [ :analysis |
				(self formsOfStemOf: analysis inflectedAs: inflection) do: [ :form | forms add: (self textOf: form after: analysis) ] ] ].
	^ self rightOnesOf: forms
]

{ #category : 'private' }
SpellingInflector >> formsOfStemOf: anAnalysis inflectedAs: inflection [
	"The stem of anAnalysis can end with derivational suffixes, as `drinkable`. They stay when such a form exists."

	| derived forms |
	derived := anAnalysis derivationalFields , inflection.
	forms := OrderedCollection new.
	self
		formsOfStemOf: anAnalysis
		with: (formFinder selectAffixes: [ :affix | self is: affix usefulFor: derived ])
		do: [ :form | forms add: form ].
	^ (forms select: [ :each | each inflection = derived ]) ifEmpty: [ forms select: [ :each | each inflection = inflection ] ]
]

{ #category : 'private' }
SpellingInflector >> formsOfStemOf: anAnalysis with: aFormFinder do: aBlock [
	"Evaluate aBlock with an analysis of each form. A surface prefix is a part of the stem, so all forms have it."

	(self entriesOf: anAnalysis entry) do: [ :entry |
			aFormFinder formsOf: entry do: [ :text :derivation |
					| form |
					form := analyzer analysisOf: derivation of: text.
					form surfacePrefix = anAnalysis surfacePrefix ifTrue: [ aBlock value: form ] ] ]
]

{ #category : 'private' }
SpellingInflector >> is: anAffix usefulFor: inflection [
	"A surface prefix, and a terminal suffix before another one, do not show in an inflection."

	| fields |
	fields := anAffix fieldsIn: analyzer notation.
	^ (fields anySatisfy: [ :field | field beginsWith: 'sp:' ]) or: [
		  fields allSatisfy: [ :field | (inflection includes: field) or: [ field beginsWith: 'ts:' ] ] ]
]

{ #category : 'private' }
SpellingInflector >> rightOnesOf: aCollection [
	"The dictionary can forbid a single form."

	^ (aCollection removeDuplicates select: [ :each | checker accepts: each ]) asArray
]

{ #category : 'initialization' }
SpellingInflector >> setRules: aRules words: aWordTable analyzer: anAnalyzer checker: aChecker [

	rules := aRules.
	words := aWordTable.
	analyzer := anAnalyzer.
	checker := aChecker.
	formFinder := SpellingFormFinder rules: aRules words: aWordTable
]

{ #category : 'private' }
SpellingInflector >> textOf: aForm after: anAnalysis [

	^ anAnalysis textBeforeLastPart , aForm textOfLastPart
]
