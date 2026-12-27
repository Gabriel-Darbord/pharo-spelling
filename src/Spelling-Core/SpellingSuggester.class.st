"
I suggest right words for a wrong one, the best first.

I look for mistakes of typing in each letter case that the word can stand for. When I find nothing good, I look for similar words. At last I give the suggestions the letter case of the word.
"
Class {
	#name : 'SpellingSuggester',
	#superclass : 'Object',
	#instVars : [
		'rules',
		'words',
		'checker',
		'judge',
		'similarWordFinder'
	],
	#category : 'Spelling-Core-Suggesting',
	#package : 'Spelling-Core',
	#tag : 'Suggesting'
}

{ #category : 'accessing' }
SpellingSuggester class >> maximumWordSize [
	"Answer how long a word can be to get suggestions. Longer ones are no words of a language, and the search takes more time with each letter."

	^ 100
]

{ #category : 'instance creation' }
SpellingSuggester class >> rules: aRules words: aWordTable checker: aChecker [

	^ self new
		  setRules: aRules words: aWordTable checker: aChecker;
		  yourself
]

{ #category : 'private' }
SpellingSuggester >> adapt: aCollection to: anAskedWord [
	"Answer the suggestions in the letter case of anAskedWord."

	^ self adapt: aCollection to: anAskedWord with: [ :text | self adaptText: text to: anAskedWord ]
]

{ #category : 'private' }
SpellingSuggester >> adapt: aCollection to: anAskedWord with: aBlock [
	"Answer the suggestions as aBlock writes them, in a right letter case. A capital first letter that the dictionary refuses goes away."

	(#( #small #mixed ) includes: anAskedWord kind) ifTrue: [ ^ aCollection ].
	^ (aCollection asOrderedCollection
		   collect: [ :each |
				   (self withRightCase: (aBlock value: each)) ifNil: [
					   (anAskedWord kind ~= #capitals and: [ checker accepts: each ]) ifTrue: [ each ] ] ]
		   thenReject: [ :each | each isNil ]) removeDuplicates
]

{ #category : 'private' }
SpellingSuggester >> adaptParts: aCollection to: anAskedWord [
	"Answer these suggestions, of which only one part between hyphens was corrected, in a letter case that makes the whole word right. A word in small letters needs no such check."

	anAskedWord kind = #small ifTrue: [ ^ aCollection ].
	^ aCollection
		  collect: [ :each |
		  self rightPart: each of: anAskedWord ]
		  thenReject: [ :each | each isNil ]
]

{ #category : 'private' }
SpellingSuggester >> adaptText: aString to: anAskedWord [

	^ anAskedWord kind = #capitals
		  ifTrue: [ rules casing uppercase: aString ]
		  ifFalse: [ rules casing capitalized: aString ]
]

{ #category : 'private' }
SpellingSuggester >> capitalizeSecondWordOf: aString for: aWord [
	"In `fooBar`, a missing space stands before a capital. Answer `foo Bar` for `foo bar`, or nil when there is nothing to change. Two words that are one entry of the dictionary stay as they are."

	| index second |
	index := aString indexOf: Character space.
	(index = 0 or: [ judge accepts: aString ]) ifTrue: [ ^ nil ].
	second := aString allButFirst: index.
	(second size < aWord size and: [ second ~= (aWord last: second size) ]) ifFalse: [ ^ nil ].
	^ (aString first: index) , (rules casing capitalized: second)
]

{ #category : 'private' }
SpellingSuggester >> inCapitals: aString [
	"With CHECKSHARPS, the German sharp s is written with two letters in capitals."

	| capitals |
	capitals := rules casing uppercase: aString.
	^ rules checksSharpS
		  ifTrue: [ capitals copyReplaceAll: SpellingCasing sharpS asString with: 'SS' ]
		  ifFalse: [ capitals ]
]

{ #category : 'testing' }
SpellingSuggester >> isRightPhrase: aString [

	^ (aString includes: Character space) and: [ (aString substrings: ' ') allSatisfy: [ :each | checker accepts: each ] ]
]

{ #category : 'testing' }
SpellingSuggester >> needsOnlyCapital: anAskedWord [
	"Answer whether FORCEUCASE refuses anAskedWord only because it starts with a small letter."

	^ rules compounds forceUppercaseFlag isNotNil and: [
		  anAskedWord kind = #small and: [ checker accepts: (rules casing capitalized: anAskedWord word) ] ]
]

{ #category : 'private' }
SpellingSuggester >> rightPart: aString of: anAskedWord [

	anAskedWord kind = #mixed ifTrue: [ ^ self withRightCase: aString ].
	^ (self withRightCase: (self adaptText: aString to: anAskedWord)) ifNil: [ (anAskedWord kind = #capitals and: [ checker accepts: aString ]) ifTrue: [ aString ] ]
]

{ #category : 'initialization' }
SpellingSuggester >> setRules: aRules words: aWordTable checker: aChecker [

	rules := aRules.
	words := aWordTable.
	checker := aChecker.
	judge := SpellingWordJudge rules: aRules words: aWordTable
]

{ #category : 'accessing' }
SpellingSuggester >> similarWordFinder [

	^ similarWordFinder ifNil: [ similarWordFinder := SpellingSimilarWordFinder rules: rules words: words ]
]

{ #category : 'suggesting' }
SpellingSuggester >> suggestCompoundsFor: aString by: aJudge into: aList [

	(SpellingTypingSuggester rules: rules judge: aJudge)
		suggestCompoundsFor: aString
		into: aList
		atMost: rules suggestions maximumCompounds
]

{ #category : 'private' }
SpellingSuggester >> suggestCompoundsFor: aString into: aList [
	"Add compounds of two words. Longer ones come only when there is none, and when no simple word was found that can be a part of a compound. After such a word or a pair, no similar word is searched."

	| before compoundJudge |
	before := aList size.
	compoundJudge := SpellingCompoundJudge rules: rules words: words.
	self suggestCompoundsFor: aString by: (compoundJudge maximumParts: 2) into: aList.
	aList hasCompounds: (aList size > before or: [ aList texts anySatisfy: [ :each | judge isCompoundPart: each ] ]).
	aList hasCompounds ifFalse: [ self suggestCompoundsFor: aString by: (compoundJudge maximumParts: Float infinity) into: aList ]
]

{ #category : 'suggesting' }
SpellingSuggester >> suggestFor: aString into: aList [
	"Add the words that are one mistake away from aString to aList, then the compound words."

	((SpellingTypingSuggester rules: rules judge: judge) suggestFor: aString into: aList) ifFalse: [ ^ self ].
	rules compounds allowCompounds ifTrue: [ self suggestCompoundsFor: aString into: aList ]
]

{ #category : 'suggesting' }
SpellingSuggester >> suggestForCaseOf: anAskedWord into: aList [
	"Add suggestions for the forms of anAskedWord in another letter case."

	| word small kind capitalized |
	word := anAskedWord word.
	kind := anAskedWord kind.
	small := rules casing lowercase: word.
	capitalized := rules casing capitalized: small.
	kind = #capitals
		ifTrue: [ (rules keepCaseFlag isNotNil and: [ checker accepts: small ]) ifTrue: [ aList add: small ] ]
		ifFalse: [ self suggestFor: word into: aList ].
	kind = #small ifTrue: [ ^ self ].
	kind = #mixedCapitalized ifTrue: [ self suggestFor: (rules casing uncapitalized: word) into: aList ].
	(anAskedWord isMixed and: [ checker accepts: small ]) ifTrue: [ aList addFirst: small ].
	self suggestFor: small into: aList.
	kind = #mixedCapitalized ifTrue: [ (checker accepts: capitalized) ifTrue: [ aList addFirst: capitalized ] ].
	(#( #capitals #mixedCapitalized ) includes: kind) ifTrue: [ self suggestFor: capitalized into: aList ].
	anAskedWord isMixed ifFalse: [ ^ self ].
	aList replaceAll: [ :text | self capitalizeSecondWordOf: text for: word ] with: [ :text | self withRightCase: text ].
	self suggestSpaceAfterDotIn: word into: aList
]

{ #category : 'suggesting' }
SpellingSuggester >> suggestSimilarWordsFor: anAskedWord into: aList [

	self similarWordFinder suggestFor: (rules casing lowercase: anAskedWord word) withNames: anAskedWord kind ~= #small into: aList
]

{ #category : 'suggesting' }
SpellingSuggester >> suggestSpaceAfterDotIn: aString into: aList [
	"In `end.The next` a space is missing before the capital."

	| index left right |
	index := aString indexOf: $..
	index = 0 ifTrue: [ ^ self ].
	left := aString first: index.
	right := aString allButFirst: index.
	((rules casing kindOf: right) = #capitalized and: [ checker accepts: right ]) ifTrue: [ aList addFirst: left , ' ' , right ]
]

{ #category : 'suggesting' }
SpellingSuggester >> suggestionsFor: aString [
	"Answer the suggestions for aString, the best first. Dots at its end are no part of the word, unless the dictionary has it as an abbreviation."

	| text asked dots |
	text := aString trimRight: [ :each | each = $. ].
	(text size between: 1 and: self class maximumWordSize) ifFalse: [ ^ #(  ) ].
	dots := aString allButFirst: text size.
	asked := SpellingAskedWord word: (rules inputConversions convert: text) isDotted: false rules: rules.
	^ (((self suggestionsForWord: asked isDotted: dots isNotEmpty) copyWithout: text) collect: [ :each |
		   rules outputConversions convert: each ])
		  reject: [ :each | each = text ]
		  thenCollect: [ :each | self withDots: dots after: each ]
]

{ #category : 'suggesting' }
SpellingSuggester >> suggestionsForPartOf: aString [
	"Answer aString with its first wrong part between hyphens corrected."

	| start end part |
	(aString includes: $-) ifFalse: [ ^ #(  ) ].
	start := 1.
	[
		end := (aString indexOf: $- startingAt: start ifAbsent: [ aString size + 1 ]) - 1.
		part := aString copyFrom: start to: end.
		part isEmpty or: [ checker accepts: part ] ] whileTrue: [
			end >= aString size ifTrue: [ ^ #(  ) ].
			start := end + 2 ].
	^ (self suggestionsFor: part)
		  collect: [ :each | aString copyReplaceFrom: start to: end with: each ]
		  thenReject: [ :each | judge isForbidden: (rules mirrored: each) ]
]

{ #category : 'suggesting' }
SpellingSuggester >> suggestionsForWord: asked isDotted: aBoolean [

	| list |
	(self needsOnlyCapital: asked) ifTrue: [ ^ { (rules casing capitalized: asked word) } ].
	list := SpellingSuggestionList new.
	self suggestForCaseOf: asked into: list.
	(aBoolean and: [ asked kind = #small ]) ifTrue: [ self suggestFor: asked word , '.' into: list ].
	asked kind = #capitals ifTrue: [ list texts: (self adapt: list texts to: asked with: [ :text | self inCapitals: text ]) ].
	list needsSimilarWords ifTrue: [ self suggestSimilarWordsFor: asked into: list ].
	list texts: (self adapt: list texts to: asked).
	list isGood ifFalse: [
			(list texts anySatisfy: [ :each | each includes: $- ]) ifFalse: [
				(self adaptParts: (self suggestionsForPartOf: asked word) to: asked) reverseDo: [ :each | list addFirst: each ] ] ].
	^ list texts removeDuplicates asArray
]

{ #category : 'private' }
SpellingSuggester >> withDots: aString after: aSuggestion [
	"SUGSWITHDOTS asks for the dots of the wrong word in its suggestions."

	^ (rules suggestions keepsDots and: [ (aSuggestion endsWith: '.') not ])
		  ifTrue: [ aSuggestion , aString ]
		  ifFalse: [ aSuggestion ]
]

{ #category : 'private' }
SpellingSuggester >> withRightCase: aString [
	"KEEPCASE or a forbidden word can refuse the letter case of a suggestion. Answer aString in a right one, or nil when none is right."

	| small |
	(self isRightPhrase: aString) ifTrue: [ ^ aString ].
	small := rules casing lowercase: aString.
	^ {
		  aString.
		  small.
		  (rules casing capitalized: small) } detect: [ :each | checker accepts: each ] ifNone: [ nil ]
]
