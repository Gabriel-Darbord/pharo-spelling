"
I cut the name of a class, a method or a variable into words, each with its place in the name.

```smalltalk
(SpellingNameCutter new wordsIn: 'selectedTextColour') collect: [ :each | each text ].
""#('selected' 'Text' 'Colour')""
```

A word starts at a capital. Of capitals that follow each other only the last one can start a word: `HTTPServer` is `HTTP` and `Server`. Digits, colons and other signs belong to no word.
"
Class {
	#name : 'SpellingNameCutter',
	#superclass : 'Object',
	#category : 'Spelling-Pharo',
	#package : 'Spelling-Pharo'
}

{ #category : 'testing' }
SpellingNameCutter >> startsWordAt: anIndex in: aString [
	"Answer whether a new word starts at the letter at anIndex, after another letter."

	(aString at: anIndex) isUppercase ifFalse: [ ^ false ].
	(aString at: anIndex - 1) isUppercase ifFalse: [ ^ true ].
	^ anIndex < aString size and: [ (aString at: anIndex + 1) isLowercase ]
]

{ #category : 'cutting' }
SpellingNameCutter >> wordsIn: aString [
	"Answer the words of a name, each one as a SpellingTextWord."

	| start |
	start := 0.
	^ Array streamContents: [ :stream |
			  1 to: aString size + 1 do: [ :index |
					  | isLetter |
					  isLetter := index <= aString size and: [ (aString at: index) isLetter ].
					  (start > 0 and: [ isLetter not or: [ self startsWordAt: index in: aString ] ]) ifTrue: [
							  stream nextPut: (SpellingTextWord text: (aString copyFrom: start to: index - 1) start: start).
							  start := 0 ].
					  (isLetter and: [ start = 0 ]) ifTrue: [ start := index ] ] ]
]
