"
I find the words that look like a wrong one, when no single mistake explains it.

First I take the stems that share the most parts with the word. Then I make those of their forms that end or start as the word does, and keep the ones that are near enough. A finer measure gives their order. MAXNGRAMSUGS, MAXDIFF and ONLYMAXDIFF say how many stay. At last come the words that sound like the wrong one, when the dictionary has PHONE.

	| list |
	list := SpellingSuggestionList new.
	(SpellingSimilarWordFinder rules: aDictionary rules words: aDictionary words)
		suggestFor: 'permenantly'
		withNames: false
		into: list.
	list texts
"
Class {
	#name : 'SpellingSimilarWordFinder',
	#superclass : 'Object',
	#instVars : [
		'rules',
		'words',
		'index',
		'judge'
	],
	#category : 'Spelling-Core-Suggesting',
	#package : 'Spelling-Core',
	#tag : 'Suggesting'
}

{ #category : 'accessing' }
SpellingSimilarWordFinder class >> maximumForms [
	"Answer how many forms of these stems get the finer measure."

	^ 200
]

{ #category : 'constants' }
SpellingSimilarWordFinder class >> maximumSounds [
	"Answer how many words are suggested at most because they sound like the wrong one."

	^ 2
]

{ #category : 'accessing' }
SpellingSimilarWordFinder class >> maximumStems [
	"Answer how many stems are looked at closely."

	^ 100
]

{ #category : 'instance creation' }
SpellingSimilarWordFinder class >> rules: aRules words: aWordTable [

	^ self new
		  setRules: aRules words: aWordTable;
		  yourself
]

{ #category : 'private' }
SpellingSimilarWordFinder >> addBestOf: aCollection to: aList [
	"After a form with the letters of the word come only others of this kind. When no form is near enough, the best of the others is tried."

	| maximum left hasSameLetters |
	maximum := rules suggestions maximumSimilarWords.
	left := maximum.
	hasSameLetters := false.
	(self sorted: aCollection) select: [ :each | judge accepts: (rules mirrored: each text) ] thenDo: [ :each |
			each hasSameLetters ifTrue: [ hasSameLetters := true ].
			(each isFar and: [ left < maximum or: [ rules suggestions onlyMaximumDifference ] ]) ifTrue: [ ^ self ].
			((hasSameLetters and: [ each hasSameLetters not ]) or: [ self isUseless: each after: aList ]) ifFalse: [
					aList add: (rules mirrored: each text).
					left := left - 1 ].
			(each isFar or: [ left = 0 ]) ifTrue: [ ^ self ] ]
]

{ #category : 'private' }
SpellingSimilarWordFinder >> addSoundsLike: aString with: aSimilarity to: aList [
	"Add the stems that sound the most like aString by the lines of PHONE."

	| left |
	left := self class maximumSounds.
	(self sorted:
		 ((self index entriesSoundingLike: aString inCapitals: (rules casing uppercase: aString) atMost: self class maximumStems)
			  collect: [ :each | self measured: each value sounding: each key with: aSimilarity ])) do: [ :form |
			| text |
			text := rules mirrored: form text.
			((aList holdsPartOf: text) or: [ (judge accepts: text) not ]) ifFalse: [
					aList add: text.
					left := left - 1.
					left = 0 ifTrue: [ ^ self ] ] ]
]

{ #category : 'private' }
SpellingSimilarWordFinder >> apply: anAffix to: aString of: anEntry do: aBlock [
	"Evaluate aBlock with the form of aString that anAffix makes, when anEntry takes it and the form can stand alone."

	(anEntry hasFlag: anAffix flag) ifFalse: [ ^ self ].
	({
		 rules needAffixFlag.
		 rules circumfixFlag.
		 rules compounds onlyInsideFlag } anySatisfy: [ :flag | anAffix allows: flag ]) ifTrue: [ ^ self ].
	(anAffix applyTo: aString) ifNotNil: [ :form | aBlock value: form ]
]

{ #category : 'private' }
SpellingSimilarWordFinder >> formsOf: anEntry like: aString do: aBlock [
	"Evaluate aBlock with the word of anEntry, and with its forms whose affixes stand in aString."

	| suffixed |
	(anEntry hasFlag: rules needAffixFlag) ifFalse: [ aBlock value: anEntry word ].
	suffixed := OrderedCollection new.
	rules suffixes suffixesOf: aString do: [ :suffix |
			self
				apply: suffix
				to: anEntry word
				of: anEntry
				do: [ :form |
						aBlock value: form.
						suffix crossesOver ifTrue: [ suffixed add: form ] ] ].
	rules prefixes prefixesOf: aString do: [ :prefix |
			prefix crossesOver ifTrue: [
					suffixed do: [ :each |
							self
								apply: prefix
								to: each
								of: anEntry
								do: aBlock ] ].
			self
				apply: prefix
				to: anEntry word
				of: anEntry
				do: aBlock ]
]

{ #category : 'accessing' }
SpellingSimilarWordFinder >> index [

	^ index ifNil: [ index := SpellingStemIndex rules: rules words: words ]
]

{ #category : 'private' }
SpellingSimilarWordFinder >> isName: anEntry [
	"Answer whether anEntry has a capital first letter and small ones, and nothing says that it can stand for a word in small letters: neither a pronunciation of its own, nor PHONE, nor the German language, where most nouns are so."

	^ (rules casing kindOf: anEntry word) = #capitalized and: [
		  rules language ~= 'de' and: [ rules suggestions phonetics isEmpty and: [ anEntry pronunciations isEmpty ] ] ]
]

{ #category : 'private' }
SpellingSimilarWordFinder >> isUseless: aForm after: aList [
	"Answer whether aForm adds nothing to the suggestions. One that holds an earlier suggestion, such as its plural, is left out. One that is found by its `ph:` field counts only when it is the first suggestion, or when an earlier suggestion is this field."

	(aList holdsPartOf: (rules mirrored: aForm text)) ifTrue: [ ^ true ].
	(aForm isBySound and: [ aList isNotEmpty ]) ifFalse: [ ^ false ].
	^ (aForm isFoundByOneOf: (aList texts collect: [ :each | rules casing lowercase: each ])) not
]

{ #category : 'private' }
SpellingSimilarWordFinder >> measured: anEntry sounding: aScore with: aSimilarity [

	^ (SpellingSimilarForm text: anEntry word spelling: (rules casing lowercase: anEntry word))
		  measure: [ :each | aScore + (aSimilarity spellingScoreOf: each) ];
		  yourself
]

{ #category : 'private' }
SpellingSimilarWordFinder >> measured: aCollection with: aSimilarity [
	"Give these forms their last score. One that differs only by its letter case is the last one looked at."

	^ Array streamContents: [ :stream |
			  aCollection do: [ :form |
					  form measure: [ :each | aSimilarity scoreOf: each needingPairs: (self pairsNeededBy: each to: aSimilarity) ].
					  stream nextPut: form.
					  form hasSameLetters ifTrue: [ ^ stream contents ] ] ]
]

{ #category : 'private' }
SpellingSimilarWordFinder >> nearFormsOf: aString with: aSimilarity withNames: aBoolean [
	"Answer the forms with a rough score that is good enough, the best ones when there are too many."

	| limit forms |
	limit := aSimilarity roughLimit.
	forms := OrderedCollection new.
	(self index entriesNear: aString atMost: self class maximumStems) do: [ :entry |
			(aBoolean or: [ (self isName: entry) not ]) ifTrue: [
					self similarFormsOf: entry like: aString do: [ :form |
							form measure: [ :each | aSimilarity roughScoreOf: each ].
							((form text size - aString size) abs <= 4 and: [ form score > limit ]) ifTrue: [ forms add: form ] ] ] ].
	^ (self sorted: forms) first: (forms size min: self class maximumForms)
]

{ #category : 'private' }
SpellingSimilarWordFinder >> pairsNeededBy: aString to: aSimilarity [
	"Answer the score of its pairs of letters that aString needs, or else it is too far away. MAXDIFF lowers it, from twice the letters of both words down to nothing. A dictionary with PHONE counts only the letters of aString."

	| size |
	size := rules suggestions phonetics ifEmpty: [ aString size + aSimilarity word size ] ifNotEmpty: [ aString size ].
	^ size * (10 - rules suggestions maximumDifference) / 5
]

{ #category : 'initialization' }
SpellingSimilarWordFinder >> setRules: aRules words: aWordTable [

	rules := aRules.
	words := aWordTable.
	judge := SpellingWordJudge rules: aRules words: aWordTable
]

{ #category : 'private' }
SpellingSimilarWordFinder >> similarFormsOf: anEntry like: aString do: aBlock [
	"Evaluate aBlock with the forms of anEntry to measure. Its first `ph:` field makes one more."

	self
		formsOf: anEntry
		like: aString
		do: [ :text | aBlock value: (SpellingSimilarForm text: text spelling: (rules casing lowercase: text)) ].
	(anEntry hasFlag: rules needAffixFlag) ifTrue: [ ^ self ].
	anEntry pronunciations ifNotEmpty: [ :sounds |
		aBlock value: (SpellingSimilarForm text: anEntry word sound: (rules casing lowercase: sounds first)) ]
]

{ #category : 'private' }
SpellingSimilarWordFinder >> sorted: aCollection [
	"Answer these forms with the greatest score first. Equal ones stay in their order."

	| numbered |
	numbered := aCollection asArray withIndexCollect: [ :each :place | each -> place ].
	numbered sort: [ :a :b |
			a key score = b key score
				ifTrue: [ a value < b value ]
				ifFalse: [ a key score > b key score ] ].
	^ numbered collect: [ :each | each key ]
]

{ #category : 'searching' }
SpellingSimilarWordFinder >> suggestFor: aString withNames: aBoolean into: aList [
	"Add the words that look like aString, which is in small letters, the most similar first, and then those that sound like it. aBoolean says whether a word with a capital first letter can be one of them."

	| word similarity |
	rules suggestions maximumSimilarWords = 0 ifTrue: [ ^ self ].
	word := rules mirrored: aString.
	similarity := SpellingSimilarity to: word.
	self addBestOf: (self measured: (self nearFormsOf: word with: similarity withNames: aBoolean) with: similarity) to: aList.
	self addSoundsLike: word with: similarity to: aList
]
