"
I answer whether a word may be suggested: the dictionary has it as it is written, alone or with affixes, and no flag keeps it out of the suggestions (NOSUGGEST, FORBIDDENWORD, SUBSTANDARD).

My subclass accepts compound words only.
"
Class {
	#name : 'SpellingWordJudge',
	#superclass : 'Object',
	#instVars : [
		'rules',
		'words',
		'finder'
	],
	#category : 'Spelling-Core-Suggesting',
	#package : 'Spelling-Core',
	#tag : 'Suggesting'
}

{ #category : 'instance creation' }
SpellingWordJudge class >> rules: aRules words: aWordTable [

	^ self new
		  setRules: aRules words: aWordTable;
		  yourself
]

{ #category : 'testing' }
SpellingWordJudge >> accepts: aString [
	"Answer whether aString can be suggested."

	^ (self derivationOf: aString) isNotNil
]

{ #category : 'private' }
SpellingWordJudge >> derivationOf: aString [
	"Answer the derivation of aString, or nil when it cannot be suggested. The first derivation decides. When the dictionary has aString, only as a stem that needs an affix, Hunspell does not look for derivations with a prefix."

	| form entry |
	form := rules mirrored: aString.
	entry := words at: form.
	(entry isNotNil and: [ (self keepsBack: entry) or: [ entry hasFlag: rules substandardFlag ] ]) ifTrue: [ ^ nil ].
	finder derivationsOf: form do: [ :derivation |
			derivation entry isForCapitals ifTrue: [ ^ nil ].
			(entry isNil or: [ derivation prefix isNil ]) ifTrue: [ ^ (self keepsBack: derivation entry) ifFalse: [ derivation ] ] ].
	^ nil
]

{ #category : 'testing' }
SpellingWordJudge >> isCompoundPart: aString [
	"Answer whether aString can stand at any place of a compound word."

	^ (self derivationOf: aString) ifNil: [ false ] ifNotNil: [ :derivation | derivation entry hasFlag: rules compounds anywhereFlag ]
]

{ #category : 'testing' }
SpellingWordJudge >> isForbidden: aString [
	"Answer whether the dictionary forbids aString as it is, or as the form of a forbidden word."

	rules forbiddenFlag ifNil: [ ^ false ].
	finder derivationsOf: aString do: [ :each | (each entry hasFlag: rules forbiddenFlag) ifTrue: [ ^ true ] ].
	^ false
]

{ #category : 'testing' }
SpellingWordJudge >> keepsBack: anEntry [
	"Answer whether a flag of anEntry keeps it and its forms out of the suggestions."

	^ (anEntry hasFlag: rules forbiddenFlag) or: [ anEntry hasFlag: rules noSuggestFlag ]
]

{ #category : 'initialization' }
SpellingWordJudge >> setRules: aRules words: aWordTable [

	rules := aRules.
	words := aWordTable.
	finder := SpellingDerivationFinder rules: aRules words: aWordTable
]
