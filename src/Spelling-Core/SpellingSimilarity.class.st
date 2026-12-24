"
I measure how much other words look like my word.

I count the parts of one, two, three and four letters that two words share, their common start, and the letters they have in the same order. The numbers are those of Hunspell, found by experiments, because the order of its suggestions depends on them.

	(SpellingSimilarity to: 'permanent') scoreOf: 'permament'
"
Class {
	#name : 'SpellingSimilarity',
	#superclass : 'Object',
	#instVars : [
		'word'
	],
	#category : 'Spelling-Core-Suggesting',
	#package : 'Spelling-Core',
	#tag : 'Suggesting'
}

{ #category : 'instance creation' }
SpellingSimilarity class >> to: aString [

	^ self new
		  word: aString;
		  yourself
]

{ #category : 'measuring' }
SpellingSimilarity >> commonStartWith: aString [
	"Answer how many letters aString and my word have in common before the first difference."

	| size |
	size := word size min: aString size.
	1 to: size do: [ :index | (word at: index) = (aString at: index) ifFalse: [ ^ index - 1 ] ].
	^ size
]

{ #category : 'private' }
SpellingSimilarity >> is: aString at: anIndex size: aSize in: anotherString [
	"Answer whether anotherString holds the part of aString that starts at anIndex."

	| first |
	first := aString at: anIndex.
	1 to: anotherString size - aSize + 1 do: [ :start |
			(anotherString at: start) = first ifTrue: [
					| offset |
					offset := 1.
					[ offset < aSize and: [ (anotherString at: start + offset) = (aString at: anIndex + offset) ] ] whileTrue: [
						offset := offset + 1 ].
					offset = aSize ifTrue: [ ^ true ] ] ].
	^ false
]

{ #category : 'measuring' }
SpellingSimilarity >> pairsOf: aString in: anotherString [
	"Answer how many letters and pairs of letters of aString stand somewhere in anotherString, less those that do not. One that is missing at the start or the end counts twice."

	| total |
	total := 0.
	1 to: 2 do: [ :size |
			| last |
			last := aString size - size + 1.
			1 to: last do: [ :index |
					total := total + ((self
						           is: aString
						           at: index
						           size: size
						           in: anotherString)
						          ifTrue: [ 1 ]
						          ifFalse: [
								          (index = 1 or: [ index = last ])
									          ifTrue: [ -2 ]
									          ifFalse: [ -1 ] ]) ] ].
	^ total - (self penaltyFor: aString size - anotherString size)
]

{ #category : 'private' }
SpellingSimilarity >> partsOf: aString size: aSize in: anotherString [
	"Answer how many parts of this size in aString stand somewhere in anotherString."

	| count |
	count := 0.
	1 to: aString size - aSize + 1 do: [ :index |
			(self
				 is: aString
				 at: index
				 size: aSize
				 in: anotherString) ifTrue: [ count := count + 1 ] ].
	^ count
]

{ #category : 'measuring' }
SpellingSimilarity >> partsUpTo: aSize in: aString [
	"Answer how many parts of my word, of one letter up to this size, stand somewhere in aString. Longer parts are not counted after a size with less than two. A difference of more than two letters between the words takes points away."

	| total |
	total := 0.
	1 to: aSize do: [ :size |
			| count |
			count := self partsOf: word size: size in: aString.
			total := total + count.
			count < 2 ifTrue: [ ^ total - (self penaltyFor: word size - aString size) ] ].
	^ total - (self penaltyFor: word size - aString size)
]

{ #category : 'private' }
SpellingSimilarity >> penaltyFor: aDifference [

	^ aDifference abs - 2 max: 0
]

{ #category : 'measuring' }
SpellingSimilarity >> roughLimit [
	"Answer the rough score that a word must pass. It is what my word itself gets, on average, with every fourth letter spoiled."

	| total |
	total := 0.
	2 to: 4 do: [ :start |
			| spoiled |
			spoiled := word copy.
			start to: word size by: 4 do: [ :index | spoiled at: index put: $* ].
			total := total + (self partsUpTo: word size in: spoiled) ].
	^ total // 3 - 1
]

{ #category : 'measuring' }
SpellingSimilarity >> roughScoreOf: aString [

	^ (self partsUpTo: word size in: aString) + (self commonStartWith: aString)
]

{ #category : 'measuring' }
SpellingSimilarity >> sameOrderWith: aString [
	"Answer the size of the longest row of letters that both words have in the same order, with other letters between them or not."

	| lengths |
	lengths := Array new: aString size + 1 withAll: 0.
	word do: [ :letter |
			| before |
			before := 0.
			1 to: aString size do: [ :index |
					| above |
					above := lengths at: index + 1.
					lengths at: index + 1 put: (letter = (aString at: index)
							 ifTrue: [ before + 1 ]
							 ifFalse: [ above max: (lengths at: index) ]).
					before := above ] ].
	^ lengths last
]

{ #category : 'measuring' }
SpellingSimilarity >> samePlacesWith: aString [
	"Answer 1 when some letter stands at the same place in both words, and 10 more when they differ only by two swapped letters."

	| size differences isSwap |
	size := word size min: aString size.
	differences := (1 to: size) reject: [ :index | (word at: index) = (aString at: index) ].
	isSwap := word size = aString size and: [
			          differences size = 2 and: [
					          (word at: differences first) = (aString at: differences last) and: [
						          (word at: differences last) = (aString at: differences first) ] ] ].
	^ (differences size < size
		   ifTrue: [ 1 ]
		   ifFalse: [ 0 ]) + (isSwap
		   ifTrue: [ 10 ]
		   ifFalse: [ 0 ])
]

{ #category : 'measuring' }
SpellingSimilarity >> scoreOf: aString needingPairs: aNumber [
	"Answer how much aString looks like my word: more than 1000 when it has the same letters in the same order, and less than -100 when it is too far away. That is so when the score of their pairs of letters is below aNumber."

	| same pairs score |
	same := self sameOrderWith: aString.
	pairs := (self pairsOf: word in: aString) + (self pairsOf: aString in: word).
	score := 2 * same - (word size - aString size) abs + (self commonStartWith: aString) + (self samePlacesWith: aString)
	         + (self partsUpTo: 4 in: aString) + pairs.
	(same = word size and: [ same = aString size ]) ifTrue: [ ^ score + 2000 ].
	^ pairs < aNumber
		  ifTrue: [ score - 1000 ]
		  ifFalse: [ score ]
]

{ #category : 'comparing' }
SpellingSimilarity >> spellingScoreOf: aString [
	"Answer how much the letters of aString are those of my word: the ones in the same order, the common start, and the size."

	^ 2 * (self sameOrderWith: aString) - (word size - aString size) abs + (self commonStartWith: aString)
]

{ #category : 'accessing' }
SpellingSimilarity >> word [

	^ word
]

{ #category : 'accessing' }
SpellingSimilarity >> word: aString [

	word := aString
]
