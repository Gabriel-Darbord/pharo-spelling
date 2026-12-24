"
I cut a text into words, and I tell the place of each one.

A word is made of letters, digits, and the characters of WORDCHARS in the affix file. An apostrophe between two letters belongs to the word too. A word starts and ends with a letter or a digit, and has at least one letter: a number is no word. Addresses and code are left out, see SpellingTextMask.

```smalltalk
((SpellingTextCutter rules: aDictionary rules) wordsIn: 'It''s 5 o''clock.') collect: [ :each | each text ].
""""#('It''s' 'o''clock')""""
```
"
Class {
	#name : 'SpellingTextCutter',
	#superclass : 'Object',
	#instVars : [
		'wordCharacters',
		'mask'
	],
	#category : 'Spelling-Core-Texts',
	#package : 'Spelling-Core',
	#tag : 'Texts'
}

{ #category : 'instance creation' }
SpellingTextCutter class >> rules: aRules [

	^ self rules: aRules mask: SpellingTextMask
]

{ #category : 'instance creation' }
SpellingTextCutter class >> rules: aRules mask: aMaskClass [
	"aMaskClass hides what is no language: see SpellingTextMask class >> #hide:."

	^ self new
		  setWordCharacters: aRules wordCharacters mask: aMaskClass;
		  yourself
]

{ #category : 'testing' }
SpellingTextCutter >> isApostrophe: aCharacter [

	^ aCharacter = $' or: [ aCharacter asInteger = 16r2019 ]
]

{ #category : 'testing' }
SpellingTextCutter >> isInWord: aCharacter [

	^ (self isLetterOrDigit: aCharacter) or: [ wordCharacters includes: aCharacter ]
]

{ #category : 'testing' }
SpellingTextCutter >> isLetterOrDigit: aCharacter [
	"An accent that is a character of its own belongs to the letter before it."

	aCharacter isAlphaNumeric ifTrue: [ ^ true ].
	^ aCharacter asInteger > 16r2FF and: [ aCharacter isNonspacingMark or: [ aCharacter isSpacingCombiningMark ] ]
]

{ #category : 'initialization' }
SpellingTextCutter >> setWordCharacters: aString mask: aMaskClass [

	wordCharacters := aString.
	mask := aMaskClass
]

{ #category : 'private' }
SpellingTextCutter >> stopFrom: aStart in: aString [
	"Answer the place of the last character of the word, with the marks at its end."

	| index |
	index := aStart.
	[ index < aString size and: [ self takes: index + 1 in: aString ] ] whileTrue: [ index := index + 1 ].
	^ index
]

{ #category : 'testing' }
SpellingTextCutter >> takes: anIndex in: aString [
	"Answer whether the character at anIndex goes on with the word before it."

	(self isInWord: (aString at: anIndex)) ifTrue: [ ^ true ].
	^ (self isApostrophe: (aString at: anIndex)) and: [
		  anIndex < aString size and: [ (aString at: anIndex - 1) isLetter and: [ (aString at: anIndex + 1) isLetter ] ] ]
]

{ #category : 'cutting' }
SpellingTextCutter >> wordsIn: aString [
	"Answer the words of aString in their order, each one as a SpellingTextWord."

	^ Array streamContents: [ :stream |
			  self
				  wordsOf: (mask hide: aString)
				  do: [ :start :stop | stream nextPut: (SpellingTextWord text: (aString copyFrom: start to: stop) start: start) ] ]
]

{ #category : 'private' }
SpellingTextCutter >> wordsOf: aString do: aBlock [
	"Evaluate aBlock with the first and the last place of each word that has a letter."

	| start stop last |
	start := 1.
	[ start <= aString size ] whileTrue: [
			(self isLetterOrDigit: (aString at: start))
				ifFalse: [ start := start + 1 ]
				ifTrue: [
						stop := last := self stopFrom: start in: aString.
						[ self isLetterOrDigit: (aString at: last) ] whileFalse: [ last := last - 1 ].
						((start to: last) anySatisfy: [ :index | (aString at: index) isLetter ]) ifTrue: [ aBlock value: start value: last ].
						start := stop + 1 ] ]
]
