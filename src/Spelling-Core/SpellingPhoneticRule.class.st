"
I am a line of `PHONE`: a text, and how it sounds.

	SpellingPhoneticRule from: 'DG(EIY)-' to: 'J'

After its letters, the text of a line can hold these signs, in this order:
- `(EIY)`: one of these letters must follow.
- `-`: the last letter is needed, but it is not used up. The next line starts with it. Each further `-` keeps one letter more.
- `<`: the sound is not an end. It is put in the word, and the lines are tried on it once more.
- a digit: the priority, 5 when there is none. A line of more than one letter gives way when, from its last letter on, a longer text has a line with the same priority or a higher one.
- `^`: only at the start of the word. With `^^`, what follows counts as a new start.
- `$`: only at the end of the word.
"
Class {
	#name : 'SpellingPhoneticRule',
	#superclass : 'Object',
	#instVars : [
		'text',
		'replacement',
		'letters',
		'keptSize',
		'continues',
		'priority',
		'atStart',
		'startsAgain',
		'atEnd'
	],
	#category : 'Spelling-Core-Model',
	#package : 'Spelling-Core',
	#tag : 'Model'
}

{ #category : 'instance creation' }
SpellingPhoneticRule class >> from: aString to: anotherString [
	"Answer the line as it is written after PHONE. An underscore stands for no sound."

	^ self new
		  setText: aString replacement: (anotherString copyWithout: $_);
		  yourself
]

{ #category : 'testing' }
SpellingPhoneticRule >> canYield [
	"Answer whether a line for a longer text can take my place."

	^ keptSize = 0
]

{ #category : 'testing' }
SpellingPhoneticRule >> continues [

	^ continues
]

{ #category : 'accessing' }
SpellingPhoneticRule >> firstLetter [

	^ text first
]

{ #category : 'initialization' }
SpellingPhoneticRule >> initialize [

	super initialize.
	text := letters := replacement := ''.
	keptSize := 0.
	priority := 5.
	continues := atStart := startsAgain := atEnd := false
]

{ #category : 'accessing' }
SpellingPhoneticRule >> keptSize [
	"Answer how many of the last letters are not used up."

	^ keptSize
]

{ #category : 'accessing' }
SpellingPhoneticRule >> priority [

	^ priority
]

{ #category : 'accessing' }
SpellingPhoneticRule >> replacement [

	^ replacement
]

{ #category : 'initialization' }
SpellingPhoneticRule >> setText: aString replacement: anotherString [

	| stream |
	replacement := anotherString.
	stream := aString readStream.
	text := stream upToAny: '(-<0123456789^$'.
	stream position: text size.
	(stream peekFor: $() ifTrue: [ letters := stream upTo: $) ].
	[ '-<' includes: (stream peek ifNil: [ Character space ]) ] whileTrue: [
			stream next = $-
				ifTrue: [ keptSize := keptSize + 1 ]
				ifFalse: [ continues := true ] ].
	(stream atEnd not and: [ stream peek isDigit ]) ifTrue: [ priority := stream next digitValue ].
	atStart := stream peekFor: $^.
	startsAgain := stream peekFor: $^.
	atEnd := stream peekFor: $$
]

{ #category : 'accessing' }
SpellingPhoneticRule >> sizeIn: aString at: anIndex start: aStart [
	"Answer how many letters I need at this place of aString, or 0 when I do not fit. aStart is the place where the word starts for me."

	| size |
	(atStart and: [ anIndex ~= aStart ]) ifTrue: [ ^ 0 ].
	(aString includesSubstring: text at: anIndex) ifFalse: [ ^ 0 ].
	size := text size.
	letters ifNotEmpty: [
			(letters includes: (aString at: anIndex + size ifAbsent: [ ^ 0 ])) ifFalse: [ ^ 0 ].
			size := size + 1 ].
	(atEnd and: [ anIndex + size <= aString size ]) ifTrue: [ ^ 0 ].
	^ size
]

{ #category : 'testing' }
SpellingPhoneticRule >> startsAgain [

	^ startsAgain
]

{ #category : 'accessing' }
SpellingPhoneticRule >> text [

	^ text
]
