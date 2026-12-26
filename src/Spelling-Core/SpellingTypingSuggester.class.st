"
I suggest the words that are one mistake of typing away from a wrong word: wrong capitals, a replacement of the dictionary (REP), letters that are easily confused (MAP), swapped letters, a neighbour on the keyboard (KEY), a letter too many, a missing one (TRY), a moved one, a wrong one, two letters written twice, and a missing space.

The order of these steps is the order of the suggestions. What a wrong word is changed into counts when my judge accepts it.
"
Class {
	#name : 'SpellingTypingSuggester',
	#superclass : 'Object',
	#instVars : [
		'rules',
		'judge',
		'word',
		'list',
		'triesLeft',
		'enough'
	],
	#category : 'Spelling-Core-Suggesting',
	#package : 'Spelling-Core',
	#tag : 'Suggesting'
}

{ #category : 'accessing' }
SpellingTypingSuggester class >> maximumDistance [
	"Answer how far apart two swapped letters can stand, and how far a letter can move."

	^ 4
]

{ #category : 'accessing' }
SpellingTypingSuggester class >> maximumRelatedCompounds [
	"Answer how many forms of a word are tried with MAP when compound words are searched."

	^ 1000
]

{ #category : 'accessing' }
SpellingTypingSuggester class >> maximumRelatedForms [
	"Answer how many forms of a word are tried with MAP. Hunspell limits the time instead, so that its answer depends on the machine."

	^ 10000
]

{ #category : 'accessing' }
SpellingTypingSuggester class >> mistakes [
	"Answer the selectors of the kinds of mistakes, in the order in which Hunspell tries them after REP and MAP."

	^ #( trySwaps tryDistantSwaps tryKeyboard tryWithoutLetter tryMissingLetter tryMovedLetter tryWrongLetter tryDoubledPair )
]

{ #category : 'instance creation' }
SpellingTypingSuggester class >> rules: aRules judge: aJudge [

	^ self new
		  setRules: aRules judge: aJudge;
		  yourself
]

{ #category : 'initialization' }
SpellingTypingSuggester >> beginWith: aString in: aList atMost: anInteger [

	word := aString.
	list := aList.
	enough := list size + anInteger
]

{ #category : 'testing' }
SpellingTypingSuggester >> hasEnough [

	^ list size >= enough
]

{ #category : 'testing' }
SpellingTypingSuggester >> isRightPhrase: aString [
	"Answer whether aString is made of several right words with one space between them."

	^ (aString includes: Character space) and: [
		  (aString splitOn: Character space) allSatisfy: [ :each | each isNotEmpty and: [ judge accepts: each ] ] ]
]

{ #category : 'private' }
SpellingTypingSuggester >> neighboursOf: aCharacter do: aBlock [
	"Evaluate aBlock with the characters next to aCharacter in KEY. A bar stands between the rows."

	| keyboard |
	keyboard := rules suggestions keyboard.
	keyboard doWithIndex: [ :each :index |
			each = aCharacter ifTrue: [
					{
						(index - 1).
						(index + 1) } do: [ :place |
						((place between: 1 and: keyboard size) and: [ (keyboard at: place) ~= $| ]) ifTrue: [ aBlock value: (keyboard at: place) ] ] ] ]
]

{ #category : 'private' }
SpellingTypingSuggester >> pairsAt: anIndex do: aBlock [
	"Evaluate aBlock with the entries of the dictionary that are my word with a space or a hyphen after anIndex."

	(self usesHyphens
		 ifTrue: [ ' -' ]
		 ifFalse: [ ' ' ]) do: [ :separator |
			| pair |
			pair := self wordWith: separator after: anIndex.
			(judge accepts: pair) ifTrue: [ aBlock value: pair ] ]
]

{ #category : 'initialization' }
SpellingTypingSuggester >> setRules: aRules judge: aJudge [

	rules := aRules.
	judge := aJudge
]

{ #category : 'suggesting' }
SpellingTypingSuggester >> suggestCompoundsFor: aString into: aList atMost: anInteger [
	"Add to aList the compound words that are one mistake away from aString. No further kind of mistake is tried after this number of suggestions. A compound word takes much more time than a simple one, so fewer forms are tried with MAP."

	self beginWith: aString in: aList atMost: anInteger.
	self tryCapitals.
	(self hasEnough or: [ self tryReplacements ]) ifTrue: [ ^ self ].
	self hasEnough ifFalse: [ self tryRelatedTextsAtMost: self class maximumRelatedCompounds ].
	self tryMistakes.
	self hasEnough ifFalse: [ self trySplits ]
]

{ #category : 'suggesting' }
SpellingTypingSuggester >> suggestFor: aString into: aList [
	"Add to aList the words that are one mistake away from aString, and at last two words with a space between them. Answer whether compound words are worth a try."

	| before isGood |
	self beginWith: aString in: aList atMost: SpellingSuggestionList maximumSize.
	list
		hasRelated: false;
		hasCompounds: false.
	before := list size.
	self tryCapitals.
	self tryReplacements ifTrue: [
			list beGood.
			^ false ].
	isGood := list size > before.
	before := list size.
	self tryRelatedTextsAtMost: self class maximumRelatedForms.
	list hasRelated: (before = 0 and: [ list isNotEmpty ]).
	self tryMistakes.
	(self tryPairs: isGood) ifTrue: [
			list beGood.
			^ false ].
	isGood
		ifTrue: [ list beGood ]
		ifFalse: [ self trySplits ].
	^ list isGood not
]

{ #category : 'private' }
SpellingTypingSuggester >> try: aString [

	list add: aString ifAcceptedBy: judge
]

{ #category : 'mistakes' }
SpellingTypingSuggester >> tryCapitals [

	self try: (rules casing uppercase: word)
]

{ #category : 'mistakes' }
SpellingTypingSuggester >> tryDistantSwaps [

	1 to: word size do: [ :first |
		first + 2 to: (first + self class maximumDistance min: word size) do: [ :second |
		
					(word at: first) = (word at: second) ifFalse: [ self try: (word copy swap: first with: second) ] ] ]
]

{ #category : 'mistakes' }
SpellingTypingSuggester >> tryDoubledPair [
	"Two letters written twice, as in `regretteted`. At the start of a word, half of a third time must follow."

	1 to: word size - 3 do: [ :index |
			((word at: index) = (word at: index + 2) and: [
				 (word at: index + 1) = (word at: index + 3) and: [ index > 1 or: [ word size > 4 and: [ word first = (word at: 5) ] ] ] ])
				ifTrue: [ self try: (word first: index + 1) , (word allButFirst: index + 3) ] ]
]

{ #category : 'mistakes' }
SpellingTypingSuggester >> tryKeyboard [
	"The shift key was missed, or a neighbour was hit."

	word doWithIndex: [ :letter :index |
			(rules casing uppercaseOf: letter) = letter ifFalse: [
				self try: (word copy
						 at: index put: (rules casing uppercaseOf: letter);
						 yourself) ].
			self neighboursOf: letter do: [ :other |
					self try: (word copy
							 at: index put: other;
							 yourself) ] ]
]

{ #category : 'mistakes' }
SpellingTypingSuggester >> tryMissingLetter [

	rules suggestions triedCharacters do: [ :letter |
		word size to: 0 by: -1 do: [ :index | self try: ((word first: index) copyWith: letter) , (word allButFirst: index) ] ]
]

{ #category : 'mistakes' }
SpellingTypingSuggester >> tryMistakes [

	self class mistakes do: [ :each | self hasEnough ifFalse: [ self perform: each ] ]
]

{ #category : 'mistakes' }
SpellingTypingSuggester >> tryMovedLetter [
	"Move each letter to the right, then each one to the left."

	| size distance |
	size := word size.
	distance := self class maximumDistance.
	1 to: size do: [ :from | from + 2 to: (from + distance min: size) do: [ :to | self tryMoving: from to: to ] ].
	size to: 1 by: -1 do: [ :from | from - 2 to: (from - distance max: 1) by: -1 do: [ :to | self tryMoving: from to: to ] ]
]

{ #category : 'private' }
SpellingTypingSuggester >> tryMoving: anIndex to: anotherIndex [

	self try: ((word copyWithoutIndex: anIndex) copyReplaceFrom: anotherIndex to: anotherIndex - 1 with: (word at: anIndex) asString)
]

{ #category : 'mistakes' }
SpellingTypingSuggester >> tryPairs: aBoolean [
	"A space or a hyphen is missing in a pair of words that is one entry of the dictionary. Such a pair goes before all other suggestions, and replaces them unless aBoolean says that one of them is good. Answer whether there is a pair."

	| hasPair |
	hasPair := false.
	word size < 3 ifTrue: [ ^ hasPair ].
	1 to: word size - 1 do: [ :index |
			self pairsAt: index do: [ :pair |
					(aBoolean or: [ hasPair ]) ifFalse: [ list removeAll ].
					hasPair := true.
					list addFirst: pair ] ].
	^ hasPair
]

{ #category : 'mistakes' }
SpellingTypingSuggester >> tryRelatedTextsAfter: aString from: anIndex [
	"An empty text can take the place of another one, but nothing can take its place."

	| isRelated |
	(list isFull or: [ triesLeft = 0 ]) ifTrue: [ ^ self ].
	anIndex > word size ifTrue: [
			triesLeft := triesLeft - 1.
			aString = word ifFalse: [ self try: aString ].
			^ self ].
	isRelated := false.
	rules suggestions relatedTexts do: [ :group |
			group do: [ :text |
					(text isNotEmpty and: [ word includesSubstring: text at: anIndex ]) ifTrue: [
							isRelated := true.
							group do: [ :other | self tryRelatedTextsAfter: aString , other from: anIndex + text size ] ] ] ].
	isRelated ifFalse: [ self tryRelatedTextsAfter: (aString copyWith: (word at: anIndex)) from: anIndex + 1 ]
]

{ #category : 'mistakes' }
SpellingTypingSuggester >> tryRelatedTextsAtMost: anInteger [
	"Write each text of MAP in place of the others, at any number of places. The forms of a long word are too many to try them all, so this number of them is tried."

	rules suggestions relatedTexts ifEmpty: [ ^ self ].
	word size < 2 ifTrue: [ ^ self ].
	triesLeft := anInteger.
	self tryRelatedTextsAfter: '' from: 1
]

{ #category : 'mistakes' }
SpellingTypingSuggester >> tryReplacements [
	"A replacement can hold spaces. It counts when the dictionary has it as a whole, and also when each of its words is right. Answer whether the dictionary has one of them."

	| hasEntry |
	hasEntry := false.
	word size < 2 ifTrue: [ ^ hasEntry ].
	rules suggestions replacements do: [ :each |
			each alternativesFor: word do: [ :text |
					| before |
					before := list size.
					self try: text.
					list size > before ifTrue: [ hasEntry := true ].
					(self isRightPhrase: text) ifTrue: [ list add: text ] ] ].
	^ hasEntry
]

{ #category : 'mistakes' }
SpellingTypingSuggester >> trySplits [
	"A space is missing between two right words, or a hyphen."

	(word size > 2 and: [ rules suggestions splitsWords ]) ifFalse: [ ^ self ].
	1 to: word size - 1 do: [ :index |
			((judge accepts: (word first: index)) and: [ judge accepts: (word allButFirst: index) ]) ifTrue: [
					list add: (self wordWith: Character space after: index).
					(self usesHyphens and: [ index between: 2 and: word size - 2 ]) ifTrue: [ list add: (self wordWith: $- after: index) ] ] ]
]

{ #category : 'mistakes' }
SpellingTypingSuggester >> trySwaps [
	"Two neighbours swapped, and in a word of four or five letters two such pairs, as in `ahev` for `have`."

	1 to: word size - 1 do: [ :index | self try: (word copy swap: index with: index + 1) ].
	(word size between: 4 and: 5) ifFalse: [ ^ self ].
	self try: ((word copy swap: 1 with: 2) swap: word size - 1 with: word size).
	word size = 5 ifTrue: [ self try: ((word copy swap: 2 with: 3) swap: 4 with: 5) ]
]

{ #category : 'mistakes' }
SpellingTypingSuggester >> tryWithoutLetter [

	word size < 2 ifTrue: [ ^ self ].
	word size to: 1 by: -1 do: [ :index | self try: (word first: index - 1) , (word allButFirst: index) ]
]

{ #category : 'mistakes' }
SpellingTypingSuggester >> tryWrongLetter [

	rules suggestions triedCharacters do: [ :letter |
			word size to: 1 by: -1 do: [ :index |
					(word at: index) = letter ifFalse: [
							self try: (word copy
									 at: index put: letter;
									 yourself) ] ] ]
]

{ #category : 'testing' }
SpellingTypingSuggester >> usesHyphens [
	"Answer whether the language joins words with a hyphen: TRY holds one, or it is a language of the Latin script."

	^ rules suggestions triedCharacters includesAny: '-a'
]

{ #category : 'private' }
SpellingTypingSuggester >> wordWith: aCharacter after: anIndex [

	^ word copyReplaceFrom: anIndex + 1 to: anIndex with: aCharacter asString
]
