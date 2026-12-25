"
I find the stems of a dictionary that share the most parts with a word, or that sound the most like it.

A search compares the word with all stems at once, by the lists of a SpellingTextIndex. I am built at the first search, because a program that only checks words does not need me.

	(SpellingStemIndex rules: aDictionary rules words: aDictionary words) entriesNear: 'permanant' withNames: false atMost: 100

Slots:
- entries: the entries that can be suggested.
- stems: their words in small letters.
- names: the numbers of the entries that are names. A search can leave them out.
- spellings: the index of the stems.
- pronounced, pronunciations: the numbers of the entries with a `ph:` field, and the index of these fields.
- phoneticTable, phoneticCodes: the lines of PHONE, and the index of the codes that they give to the stems. Both are nil without PHONE.
"
Class {
	#name : 'SpellingStemIndex',
	#superclass : 'Object',
	#instVars : [
		'entries',
		'stems',
		'spellings',
		'pronounced',
		'pronunciations',
		'phoneticTable',
		'phoneticCodes',
		'names'
	],
	#category : 'Spelling-Core-Suggesting',
	#package : 'Spelling-Core',
	#tag : 'Suggesting'
}

{ #category : 'instance creation' }
SpellingStemIndex class >> rules: aRules words: aWordTable [

	^ self new
		  setRules: aRules words: aWordTable;
		  yourself
]

{ #category : 'private' }
SpellingStemIndex >> commonStartOf: aString and: anotherString [

	| size |
	size := aString size min: anotherString size.
	1 to: size do: [ :index | (aString at: index) = (anotherString at: index) ifFalse: [ ^ index - 1 ] ].
	^ size
]

{ #category : 'searching' }
SpellingStemIndex >> entriesNear: aString withNames: aBoolean atMost: anInteger [
	"Answer the entries with the best scores. aBoolean says whether names count, or leave their places to other words."

	| scores |
	scores := self scoresFor: aString.
	aBoolean ifFalse: [ names do: [ :index | scores at: index put: 0 ] ].
	^ (self numbersOfBest: anInteger in: scores) collect: [ :index | entries at: index ]
]

{ #category : 'searching' }
SpellingStemIndex >> entriesSoundingLike: aString inCapitals: anotherString atMost: anInteger [
	"Answer associations from a score to an entry, for the entries whose phonetic code is the nearest to the one of aString. Such an entry also shares some letters with aString, and it differs by three letters at most."

	| scores sounds numbers |
	phoneticTable ifNil: [ ^ #(  ) ].
	scores := self scoresFor: aString.
	sounds := phoneticCodes scoresFor: (phoneticTable codeOf: anotherString).
	numbers := (1 to: entries size) select: [ :index |
		           (scores at: index) > 2 and: [ ((stems at: index) size - aString size) abs <= 3 ] ].
	numbers sort: [ :a :b |
			(sounds at: a) = (sounds at: b)
				ifTrue: [ a < b ]
				ifFalse: [ (sounds at: a) > (sounds at: b) ] ].
	^ (numbers first: (numbers size min: anInteger)) collect: [ :index | (sounds at: index) * 2 -> (entries at: index) ]
]

{ #category : 'private' }
SpellingStemIndex >> isHidden: anEntry for: aRules [
	"Answer whether anEntry can never be suggested."

	^ anEntry isForCapitals or: [
			  {
				  aRules forbiddenFlag.
				  aRules noSuggestFlag.
				  aRules compounds onlyInsideFlag } anySatisfy: [ :flag | anEntry hasFlag: flag ] ]
]

{ #category : 'private' }
SpellingStemIndex >> isName: anEntry for: aRules [
	"Answer whether anEntry has a capital first letter and small ones, and nothing says that it can stand for a word in small letters: neither a pronunciation of its own, nor PHONE, nor the German language, where most nouns are so."

	^ (aRules casing kindOf: anEntry word) = #capitalized and: [
		  aRules language ~= 'de' and: [ aRules suggestions phonetics isEmpty and: [ anEntry pronunciations isEmpty ] ] ]
]

{ #category : 'private' }
SpellingStemIndex >> isTooFar: aStem from: aString [

	^ (aStem size - aString size) abs > 4
]

{ #category : 'private' }
SpellingStemIndex >> limitFor: anInteger in: scores [
	"Answer the score of the last of the anInteger best ones, or 0 when there are fewer."

	| counts total |
	counts := Array new: (scores inject: 1 into: [ :max :each | max max: each ]) withAll: 0.
	scores do: [ :each | each > 0 ifTrue: [ counts at: each put: (counts at: each) + 1 ] ].
	total := 0.
	counts size to: 1 by: -1 do: [ :score |
			total := total + (counts at: score).
			total >= anInteger ifTrue: [ ^ score ] ].
	^ 0
]

{ #category : 'private' }
SpellingStemIndex >> numbersOfBest: anInteger in: scores [
	"Answer the places of the best scores above 0. When too many have the last score that counts, the first ones stay."

	| limit left |
	limit := self limitFor: anInteger in: scores.
	left := limit = 0
		        ifTrue: [ 0 ]
		        ifFalse: [ anInteger - (scores count: [ :each | each > limit ]) ].
	^ Array streamContents: [ :stream |
			  scores doWithIndex: [ :score :index |
					  score > limit ifTrue: [ stream nextPut: index ].
					  (score = limit and: [ left > 0 ]) ifTrue: [
							  left := left - 1.
							  stream nextPut: index ] ] ]
]

{ #category : 'private' }
SpellingStemIndex >> raise: scores for: aString [
	"A pronunciation can be nearer to aString than the word itself."

	(pronunciations scoresFor: aString) doWithIndex: [ :score :index |
			| number |
			number := pronounced at: index.
			(self isTooFar: (stems at: number) from: aString) ifFalse: [
				scores at: number put: ((scores at: number) max: score + (self commonStartOf: (pronunciations textAt: index) and: aString)) ] ]
]

{ #category : 'private' }
SpellingStemIndex >> scoresFor: aString [
	"Answer for each entry how near it is to aString: the parts they share, and their common start. A stem that differs by more than four letters is out."

	| scores |
	scores := spellings scoresFor: aString.
	stems doWithIndex: [ :stem :index |
			scores at: index put: ((self isTooFar: stem from: aString)
					 ifTrue: [ 0 ]
					 ifFalse: [ (scores at: index) + (self commonStartOf: stem and: aString) max: 0 ]) ].
	self raise: scores for: aString.
	^ scores
]

{ #category : 'initialization' }
SpellingStemIndex >> setPronunciationsWith: aCasing [
	"Only the first `ph:` field of an entry counts here."

	pronounced := (1 to: entries size) reject: [ :index | (entries at: index) pronunciations isEmpty ].
	pronunciations := SpellingTextIndex on:
		                  (pronounced collect: [ :index | aCasing lowercase: (entries at: index) pronunciations first ])
]

{ #category : 'initialization' }
SpellingStemIndex >> setRules: aRules words: aWordTable [

	| casing |
	casing := aRules casing.
	entries := Array streamContents: [ :stream |
		           aWordTable do: [ :each | (self isHidden: each for: aRules) ifFalse: [ stream nextPut: each ] ] ].
	stems := entries collect: [ :each | self smallFormOf: each word with: casing ].
	names := (1 to: entries size) select: [ :index | self isName: (entries at: index) for: aRules ].
	spellings := SpellingTextIndex on: stems.
	self setPronunciationsWith: casing.
	aRules suggestions phonetics ifNotEmpty: [ :phonetics |
			phoneticTable := SpellingPhoneticTable rules: phonetics.
			phoneticCodes := SpellingTextIndex on: (stems collect: [ :each | phoneticTable codeOf: (casing uppercase: each) ]) ]
]

{ #category : 'private' }
SpellingStemIndex >> smallFormOf: aString with: aCasing [
	"Most words are in small letters. Their string is not copied."

	| small |
	small := aCasing lowercase: aString.
	^ small = aString
		  ifTrue: [ aString ]
		  ifFalse: [ small ]
]
