"
I tell for many texts at once how many parts of one, two or three letters they share with another text.

For each part I keep the numbers of the texts that hold it. A search reads only the lists of the parts of the asked text, so it does not compare it with each of mine.

	(SpellingTextIndex on: #( 'word' 'world' 'sword' )) scoresFor: 'wrold'

Slots:
- texts: what I look into.
- codes: a small number for each letter.
- places: for each part, the numbers of the texts that hold it. A text that holds it twice is there twice, one after the other.
"
Class {
	#name : 'SpellingTextIndex',
	#superclass : 'Object',
	#instVars : [
		'texts',
		'codes',
		'places'
	],
	#category : 'Spelling-Core-Suggesting',
	#package : 'Spelling-Core',
	#tag : 'Suggesting'
}

{ #category : 'instance creation' }
SpellingTextIndex class >> on: anArray [

	^ self new
		  setTexts: anArray;
		  yourself
]

{ #category : 'private' }
SpellingTextIndex >> count: numbers in: aByteArray [
	"Add one for each text in numbers. No word is so long that a byte is too small for it, and a longer one stops at the greatest number."

	| last |
	last := 0.
	1 to: numbers size do: [ :index |
			| number |
			number := numbers at: index.
			number = last ifFalse: [
					aByteArray at: number put: ((aByteArray at: number) + 1 min: 255).
					last := number ] ]
]

{ #category : 'initialization' }
SpellingTextIndex >> fillPlaces [
	"First count the texts of each part, to make its list in the right size."

	| counts |
	counts := Dictionary new.
	texts do: [ :text | self partsOf: text do: [ :part :size | counts at: part put: (counts at: part ifAbsent: [ 0 ]) + 1 ] ].
	places := Dictionary new: counts size.
	counts copy associationsDo: [ :each |
			places at: each key put: (WordArray new: each value).
			counts at: each key put: 0 ].
	texts doWithIndex: [ :text :number |
			self partsOf: text do: [ :part :size |
					| count |
					count := (counts at: part) + 1.
					counts at: part put: count.
					(places at: part) at: count put: number ] ]
]

{ #category : 'initialization' }
SpellingTextIndex >> numberLetters [

	codes := Dictionary new.
	texts do: [ :text | text do: [ :letter | codes at: letter ifAbsentPut: [ codes size + 1 ] ] ]
]

{ #category : 'private' }
SpellingTextIndex >> partsOf: aString do: aBlock [
	"Evaluate aBlock with the number of each part of one, two or three letters in aString, and with its size. A letter that no text holds makes no part."

	| before last |
	before := last := 0.
	aString do: [ :letter |
			| code |
			code := codes at: letter ifAbsent: [ 0 ].
			code = 0
				ifTrue: [ before := last := 0 ]
				ifFalse: [
						aBlock value: code value: 1.
						last = 0 ifFalse: [ aBlock value: (last bitShift: 16) + code value: 2 ].
						before = 0 ifFalse: [ aBlock value: ((before bitShift: 16) + last bitShift: 16) + code value: 3 ].
						before := last.
						last := code ] ]
]

{ #category : 'comparing' }
SpellingTextIndex >> scoresFor: aString [
	"Answer for each text how many parts of aString it holds. Longer parts are not counted after a size with less than two. A text that is much longer than aString loses points."

	| shares ones twos threes size |
	shares := self sharesOf: aString.
	ones := shares first.
	twos := shares second.
	threes := shares third.
	size := aString size.
	^ (1 to: texts size) collect: [ :index |
			  | score |
			  score := ones at: index.
			  score < 2 ifFalse: [
					  score := score + (twos at: index).
					  (twos at: index) < 2 ifFalse: [ score := score + (threes at: index) ] ].
			  score - ((texts at: index) size - size - 2 max: 0) ]
]

{ #category : 'initialization' }
SpellingTextIndex >> setTexts: anArray [

	texts := anArray.
	self numberLetters.
	self fillPlaces
]

{ #category : 'private' }
SpellingTextIndex >> sharesOf: aString [
	"Answer three arrays, for the parts of one, two and three letters. Each one says for each text how many parts of aString it holds."

	| shares |
	shares := (1 to: 3) collect: [ :size | ByteArray new: texts size ].
	self partsOf: aString do: [ :part :size | places at: part ifPresent: [ :numbers | self count: numbers in: (shares at: size) ] ].
	^ shares
]

{ #category : 'accessing' }
SpellingTextIndex >> textAt: aNumber [

	^ texts at: aNumber
]
