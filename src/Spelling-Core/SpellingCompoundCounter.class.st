"
I answer whether a compound word is short enough. It is when it has at most the words of COMPOUNDWORDMAX, or at most the syllables of COMPOUNDSYLLABLE. A word with the flag of COMPOUNDROOT is a compound word already and counts as two.
"
Class {
	#name : 'SpellingCompoundCounter',
	#superclass : 'Object',
	#instVars : [
		'rules'
	],
	#category : 'Spelling-Core-Checking',
	#package : 'Spelling-Core',
	#tag : 'Checking'
}

{ #category : 'instance creation' }
SpellingCompoundCounter class >> for: aRules [
	"Answer the counter for the language of aRules."

	| counterClass |
	counterClass := aRules isHungarian
		                ifTrue: [ SpellingHungarianCompoundCounter ]
		                ifFalse: [ SpellingCompoundCounter ].
	^ counterClass new
		  setRules: aRules;
		  yourself
]

{ #category : 'testing' }
SpellingCompoundCounter >> allows: aCollection [
	"Answer whether the parts in aCollection are not too many, or have few syllables."

	| maximumWords maximumSyllables |
	maximumWords := self maximumWordsFor: aCollection first.
	maximumWords ifNil: [ ^ true ].
	(self wordsInAll: aCollection) <= maximumWords ifTrue: [ ^ true ].
	maximumSyllables := rules compounds maximumSyllables.
	^ maximumSyllables > 0 and: [ (self syllablesInAll: aCollection) <= maximumSyllables ]
]

{ #category : 'counting' }
SpellingCompoundCounter >> countOf: aCollection [
	"Answer what the limits need to know about the first parts of a word. Without a limit, that is nothing."

	^ (self maximumWordsFor: aCollection first) ifNotNil: [ :maximum |
			  {
				  maximum.
				  (self wordsInAll: aCollection).
				  (aCollection sumNumbers: [ :each | self syllablesIn: each text ]) } ]
]

{ #category : 'private' }
SpellingCompoundCounter >> maximumWordsFor: aPart [
	"Answer the most words of a compound word that starts with aPart, or nil when there is no limit."

	^ rules compounds maximumWords
]

{ #category : 'testing' }
SpellingCompoundCounter >> setRules: aRules [

	rules := aRules
]

{ #category : 'testing' }
SpellingCompoundCounter >> syllablesIn: aString [

	^ aString count: [ :each | rules compounds vowels includes: each ]
]

{ #category : 'testing' }
SpellingCompoundCounter >> syllablesInAll: aCollection [

	^ aCollection sumNumbers: [ :each | self syllablesIn: each text ]
]

{ #category : 'testing' }
SpellingCompoundCounter >> wordsIn: aPart [

	^ (aPart entry hasFlag: rules compounds rootFlag)
		  ifTrue: [ 2 ]
		  ifFalse: [ 1 ]
]

{ #category : 'counting' }
SpellingCompoundCounter >> wordsInAll: aCollection [

	^ aCollection sumNumbers: [ :each | self wordsIn: each ]
]
