"
I hide the parts of a text that are not written in a language: addresses, names of files and code. I put spaces in their place, so all other words stay where they are.

```smalltalk
SpellingTextMask hide: 'See `x := 3` at https://pharo.org now'.
""""'See          at                   now'""""
```

Code is what Markdown marks as code, with one or three backquotes, and what has the signs of a program, such as `my_name`, `Class>>selector` or `#selector`.
"
Class {
	#name : 'SpellingTextMask',
	#superclass : 'Object',
	#instVars : [
		'text'
	],
	#category : 'Spelling-Core-Texts',
	#package : 'Spelling-Core',
	#tag : 'Texts'
}

{ #category : 'hiding' }
SpellingTextMask class >> hide: aString [
	"Answer a copy of aString with spaces in the place of addresses and code."

	^ self new
		  setText: aString copy;
		  hideAll;
		  text
]

{ #category : 'private' }
SpellingTextMask >> chunksDo: aBlock [
	"Evaluate aBlock with the first and the last place of each run of characters between spaces."

	| start stop |
	start := 1.
	[ start <= text size ] whileTrue: [
			stop := start.
			[ stop <= text size and: [ (text at: stop) isSeparator not ] ] whileTrue: [ stop := stop + 1 ].
			stop > start ifTrue: [ aBlock value: start value: stop - 1 ].
			start := stop + 1 ]
]

{ #category : 'testing' }
SpellingTextMask >> hasInnerDot: aString [
	"Answer whether aString looks like `readme.txt` or `pharo.org`: a dot after two letters or more, and before a small letter. So `e.g.` stays, and so does a sentence that starts without a space."

	| index |
	index := 1.
	[ (index := aString indexOf: $. startingAt: index + 1) = 0 ] whileFalse: [
			((aString at: index + 1 ifAbsent: [ $  ]) isLowercase and: [
				 index > 2 and: [ (aString at: index - 1) isAlphaNumeric and: [ (aString at: index - 2) isAlphaNumeric ] ] ]) ifTrue: [
				^ true ] ].
	^ false
]

{ #category : 'hiding' }
SpellingTextMask >> hideAll [

	self hideBlocks.
	self hideSpans.
	self chunksDo: [ :start :stop | self hideChunkFrom: start to: stop ]
]

{ #category : 'hiding' }
SpellingTextMask >> hideBlocks [
	"Hide the lines between two lines that start with three backquotes. Without a second one, all lines up to the end are code."

	| isCode |
	(text includesSubstring: '```') ifFalse: [ ^ self ].
	isCode := false.
	self linesDo: [ :start :stop |
			| isFence |
			isFence := (text copyFrom: start to: stop) trimLeft beginsWith: '```'.
			(isCode or: [ isFence ]) ifTrue: [ self hideFrom: start to: stop ].
			isFence ifTrue: [ isCode := isCode not ] ]
]

{ #category : 'hiding' }
SpellingTextMask >> hideChunkFrom: aStart to: aStop [
	"The marks around the chunk do not count."

	| start stop chunk |
	start := aStart.
	stop := aStop.
	[ start < stop and: [ '([{<"''*' includes: (text at: start) ] ] whileTrue: [ start := start + 1 ].
	[ start < stop and: [ ')]}>"''*.,;:!?' includes: (text at: stop) ] ] whileTrue: [ stop := stop - 1 ].
	chunk := text copyFrom: start to: stop.
	((self isAddress: chunk) or: [ (self isCode: chunk) or: [ (self hasInnerDot: chunk) or: [ self isCall: (text copyFrom: aStart to: aStop) ] ] ]) ifTrue: [ self hideFrom: aStart to: aStop ]
]

{ #category : 'hiding' }
SpellingTextMask >> hideFrom: aStart to: aStop [

	aStart to: aStop do: [ :index | (text at: index) isSeparator ifFalse: [ text at: index put: Character space ] ]
]

{ #category : 'hiding' }
SpellingTextMask >> hideSpans [
	"Hide what stands between two backquotes of one line."

	(text includes: $`) ifFalse: [ ^ self ].
	self linesDo: [ :start :stop |
			| first last |
			first := self placeOf: $` from: start to: stop.
			[ first > 0 and: [ (last := self placeOf: $` from: first + 1 to: stop) > 0 ] ] whileTrue: [
					self hideFrom: first to: last.
					first := self placeOf: $` from: last + 1 to: stop ] ]
]

{ #category : 'testing' }
SpellingTextMask >> isAddress: aString [
	"Answer whether aString is the address of a page, of a person or of a file. `and/or` is none."

	| place |
	(aString includesSubstring: '://') ifTrue: [ ^ true ].
	(#( 'www.' 'mailto:' '~/' './' '../' ) anySatisfy: [ :each | aString beginsWith: each ]) ifTrue: [ ^ true ].
	place := aString indexOf: $@.
	(place > 0 and: [ place < aString size ]) ifTrue: [ ^ true ].
	(aString size > 1 and: [ aString first = $/ ]) ifTrue: [ ^ true ].
	^ (aString includes: $\) or: [ (aString occurrencesOf: $/) > 1 ]
]

{ #category : 'testing' }
SpellingTextMask >> isCall: aString [
	"Answer whether aString has a pair of parentheses without a space or a word between them, as in `fopen()`."

	^ aString includesSubstring: '()'
]

{ #category : 'testing' }
SpellingTextMask >> isCode: aString [
	"Answer whether aString has a sign that programs use and that sentences do not."

	(#( $_ $= $< $> $| $^ $# ) anySatisfy: [ :each | aString includes: each ]) ifTrue: [
		^ aString anySatisfy: [ :each | each isLetter ] ].
	^ #( '->' ':=' '::' ) anySatisfy: [ :each | aString includesSubstring: each ]
]

{ #category : 'private' }
SpellingTextMask >> linesDo: aBlock [
	"Evaluate aBlock with the first and the last place of each line."

	| start |
	start := 1.
	text doWithIndex: [ :each :index |
			(each = Character cr or: [ each = Character lf ]) ifTrue: [
					aBlock value: start value: index - 1.
					start := index + 1 ] ].
	aBlock value: start value: text size
]

{ #category : 'private' }
SpellingTextMask >> placeOf: aCharacter from: aStart to: aStop [
	"Answer the first place of aCharacter in this range, or 0."

	aStart to: aStop do: [ :index | (text at: index) = aCharacter ifTrue: [ ^ index ] ].
	^ 0
]

{ #category : 'initialization' }
SpellingTextMask >> setText: aString [

	text := aString
]

{ #category : 'accessing' }
SpellingTextMask >> text [

	^ text
]
