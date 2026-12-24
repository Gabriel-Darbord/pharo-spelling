"
I read the flags written after a word or an affix. My subclasses are the four notations that the option `FLAG` chooses from. All of them answer whole numbers, which are quick to compare.

```smalltalk
(SpellingFlagNotation named: 'num') flagsIn: '12,2756' ""#(12 2756)""
```
"
Class {
	#name : 'SpellingFlagNotation',
	#superclass : 'Object',
	#category : 'Spelling-Core-Reading',
	#package : 'Spelling-Core',
	#tag : 'Reading'
}

{ #category : 'instance creation' }
SpellingFlagNotation class >> named: aString [
	"Answer the notation that `FLAG` calls by this name. Signal a SpellingFormatError when there is none."

	aString = 'long' ifTrue: [ ^ SpellingLongFlagNotation new ].
	aString = 'num' ifTrue: [ ^ SpellingNumberFlagNotation new ].
	aString = 'UTF-8' ifTrue: [ ^ SpellingCharacterFlagNotation new ].
	^ SpellingFormatError signal: 'The kind of flags ' , aString , ' is not known.'
]

{ #category : 'reading' }
SpellingFlagNotation >> flagIn: aString [
	"Answer the one flag written in aString, or nil when there is none."

	| flags |
	flags := self flagsIn: aString.
	flags ifEmpty: [
			SpellingFormatWarning signal: 'A flag is missing.'.
			^ nil ].
	^ flags first
]

{ #category : 'reading' }
SpellingFlagNotation >> flagsFrom: aStream [
	"Answer the flags of the next character of aStream."

	^ self flagsIn: aStream next asString
]

{ #category : 'reading' }
SpellingFlagNotation >> flagsIn: aString [
	"Answer the flags written in aString, in their order. The characters of aString are the bytes of the file: flags do not always follow its encoding."

	^ self subclassResponsibility
]

{ #category : 'writing' }
SpellingFlagNotation >> textOf: aFlag [
	"Answer aFlag as a dictionary writes it."

	^ (Character value: aFlag) asString
]
