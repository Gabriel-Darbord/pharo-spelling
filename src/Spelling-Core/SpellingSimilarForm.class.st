"
I am a word that may be suggested, while the similar words are searched.

	SpellingSimilarForm text: 'Wednesday' spelling: 'wednesday'

A word with a `ph:` field makes a second one, which is found by this field:

	SpellingSimilarForm text: 'Wednesday' sound: 'wensday'

Slots:
- text: the word as it is suggested.
- spelling: what the wrong word is compared with, in small letters.
- isBySound: whether the spelling is a `ph:` field and not the text.
- score: how near the spelling is to the wrong word, at the step where the search stands.
"
Class {
	#name : 'SpellingSimilarForm',
	#superclass : 'Object',
	#instVars : [
		'text',
		'score',
		'spelling',
		'isBySound'
	],
	#category : 'Spelling-Core-Suggesting',
	#package : 'Spelling-Core',
	#tag : 'Suggesting'
}

{ #category : 'instance creation' }
SpellingSimilarForm class >> text: aString sound: anotherString [

	^ self new
		  setText: aString spelling: anotherString isBySound: true;
		  yourself
]

{ #category : 'instance creation' }
SpellingSimilarForm class >> text: aString spelling: anotherString [

	^ self new
		  setText: aString spelling: anotherString isBySound: false;
		  yourself
]

{ #category : 'testing' }
SpellingSimilarForm >> hasSameLetters [
	"Answer whether the last score says that I have the letters of the wrong word, in the same order."

	^ score > 1000
]

{ #category : 'testing' }
SpellingSimilarForm >> isBySound [

	^ isBySound
]

{ #category : 'testing' }
SpellingSimilarForm >> isFar [
	"Answer whether the last score says that I am too far away from the wrong word."

	^ score < -100
]

{ #category : 'testing' }
SpellingSimilarForm >> isFoundByOneOf: aCollection [
	"Answer whether my `ph:` field is itself one of these words."

	^ isBySound and: [ aCollection includes: spelling ]
]

{ #category : 'measuring' }
SpellingSimilarForm >> measure: aBlock [
	"Give me the score that aBlock answers for my spelling."

	score := aBlock value: spelling
]

{ #category : 'accessing' }
SpellingSimilarForm >> score [

	^ score
]

{ #category : 'initialization' }
SpellingSimilarForm >> setText: aString spelling: anotherString isBySound: aBoolean [

	text := aString.
	spelling := anotherString.
	isBySound := aBoolean
]

{ #category : 'accessing' }
SpellingSimilarForm >> text [

	^ text
]
