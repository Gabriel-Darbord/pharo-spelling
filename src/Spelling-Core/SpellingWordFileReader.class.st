"
I read a word file (`.dic`) into a `SpellingWordTable`. I need the format and the rules that the reader of the affix file found.
"
Class {
	#name : 'SpellingWordFileReader',
	#superclass : 'SpellingReader',
	#instVars : [
		'words'
	],
	#category : 'Spelling-Core-Reading',
	#package : 'Spelling-Core',
	#tag : 'Reading'
}

{ #category : 'reading' }
SpellingWordFileReader >> addReplacementsOf: anEntry [
	"A `ph:` field names a common mistake for the word. It works as a line of REP."

	anEntry pronunciations do: [ :each |
		rules suggestions replacements add: (SpellingReplacement for: anEntry word pronounced: each) ]
]

{ #category : 'private' }
SpellingWordFileReader >> entryIn: aString description: anotherString [
	"Answer the entry of a word with its flags, or nil when there is no word."

	| index word |
	aString ifEmpty: [ ^ nil ].
	index := self startOfFlagsIn: aString.
	word := format textIn: (aString first: index - 1).
	(word includes: $\) ifTrue: [ word := word copyReplaceAll: '\/' with: '/' ].
	word ifEmpty: [ ^ nil ].
	^ SpellingEntry word: word flags: (format flagsIn: (self textIn: aString after: index)) description: anotherString
]

{ #category : 'initialization' }
SpellingWordFileReader >> initialize [

	super initialize.
	words := SpellingWordTable new
]

{ #category : 'private' }
SpellingWordFileReader >> readFirstLine: aString [
	"The first line says how many words there are. Nothing here needs that number."

	(aString isNotEmpty and: [ aString first isDigit ]) ifTrue: [ ^ self ].
	SpellingFormatWarning signal: 'The first line should be the number of words. It is read as a word.'.
	self readLine: aString
]

{ #category : 'reading' }
SpellingWordFileReader >> readLine: aString [

	| index |
	aString ifEmpty: [ ^ self ].
	index := self startOfDescriptionIn: aString.
	(self
		 entryIn: (aString first: index - 1) trimRight
		 description: (format descriptionIn: (aString copyFrom: index to: aString size) trimBoth)) ifNotNil: [ :entry |
			words add: entry by: rules.
			self addReplacementsOf: entry ]
]

{ #category : 'private' }
SpellingWordFileReader >> readLinesOf: aByteArray [

	self linesOf: aByteArray do: [ :line |
			lineNumber = 1
				ifTrue: [ self readFirstLine: line ]
				ifFalse: [ self readLine: line ] ].
	lineNumber = 0 ifTrue: [ SpellingFormatWarning signal: 'The file is empty.' ]
]

{ #category : 'accessing' }
SpellingWordFileReader >> rules: aRules [

	rules := aRules
]

{ #category : 'private' }
SpellingWordFileReader >> startOfDescriptionIn: aString [
	"The description starts at a tab, or at a space before the name of a field, which is two letters and a colon. Other spaces are part of the word."

	1 to: aString size do: [ :index |
			| character |
			character := aString at: index.
			character = Character tab ifTrue: [ ^ index ].
			(character = Character space and: [ (aString at: index + 3 ifAbsent: [ nil ]) = $: ]) ifTrue: [ ^ index ] ].
	^ aString size + 1
]

{ #category : 'private' }
SpellingWordFileReader >> startOfFlagsIn: aString [
	"Answer the place of the slash before the flags. A slash that starts the line, or that follows a backslash, is part of the word."

	2 to: aString size do: [ :index | ((aString at: index) = $/ and: [ (aString at: index - 1) ~= $\ ]) ifTrue: [ ^ index ] ].
	^ aString size + 1
]

{ #category : 'accessing' }
SpellingWordFileReader >> words [

	^ words
]
