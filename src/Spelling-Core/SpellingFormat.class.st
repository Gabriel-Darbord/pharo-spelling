"
I know how the two files of a dictionary are written: the encoding, the notation of the flags, the aliases of `AF` and `AM`, the characters that `IGNORE` removes, and whether the words are kept backwards for `COMPLEXPREFIXES`.

The reader of the affix file fills me, and the reader of the word file needs me. I answer the same flag set for the same text, because a dictionary writes few different ones.
"
Class {
	#name : 'SpellingFormat',
	#superclass : 'Object',
	#instVars : [
		'encoding',
		'notation',
		'flagAliases',
		'descriptionAliases',
		'ignoredCharacters',
		'readsBackwards',
		'flagSets'
	],
	#category : 'Spelling-Core-Reading',
	#package : 'Spelling-Core',
	#tag : 'Reading'
}

{ #category : 'reading' }
SpellingFormat class >> numberIn: aString [
	"Answer the number that the digits at the start of aString make, or nil when there is none. What follows them does not count, as in Hunspell."

	| size |
	size := (1 to: aString size) detect: [ :index | ((aString at: index) between: $0 and: $9) not ] ifNone: [ aString size + 1 ].
	^ size = 1 ifFalse: [ Integer readFrom: (aString first: size - 1) ]
]

{ #category : 'private' }
SpellingFormat >> aliasIn: aString from: aCollection [

	| number |
	number := (self class numberIn: aString) ifNil: [ 0 ].
	^ aCollection at: number ifAbsent: [
			  number = 0 ifFalse: [ SpellingFormatWarning signal: 'There is no alias ' , aString , '.' ].
			  nil ]
]

{ #category : 'accessing' }
SpellingFormat >> descriptionAliases [

	^ descriptionAliases
]

{ #category : 'accessing' }
SpellingFormat >> descriptionAliases: anObject [

	descriptionAliases := anObject
]

{ #category : 'reading' }
SpellingFormat >> descriptionIn: aString [
	"Answer the description written in aString, or nil when there is none."

	aString ifEmpty: [ ^ nil ].
	^ (descriptionAliases isNotEmpty and: [ aString allSatisfy: #isDigit ])
		  ifTrue: [ self aliasIn: aString from: descriptionAliases ]
		  ifFalse: [ encoding decode: aString ]
]

{ #category : 'accessing' }
SpellingFormat >> encoding [

	^ encoding
]

{ #category : 'accessing' }
SpellingFormat >> encoding: anObject [

	encoding := anObject
]

{ #category : 'accessing' }
SpellingFormat >> flagAliases [

	^ flagAliases
]

{ #category : 'accessing' }
SpellingFormat >> flagAliases: anObject [

	flagAliases := anObject
]

{ #category : 'reading' }
SpellingFormat >> flagIn: aString [

	^ notation flagIn: aString
]

{ #category : 'reading' }
SpellingFormat >> flagsIn: aString [
	"Answer the flag set written in aString, which is the number of an alias when there are some."

	aString ifEmpty: [ ^ SpellingFlagSet empty ].
	^ flagSets at: aString ifAbsentPut: [
			  flagAliases
				  ifEmpty: [ SpellingFlagSet withAll: (notation flagsIn: aString) ]
				  ifNotEmpty: [ (self aliasIn: aString from: flagAliases) ifNil: [ SpellingFlagSet empty ] ] ]
]

{ #category : 'accessing' }
SpellingFormat >> ignoredCharacters [

	^ ignoredCharacters
]

{ #category : 'accessing' }
SpellingFormat >> ignoredCharacters: anObject [

	ignoredCharacters := anObject
]

{ #category : 'initialization' }
SpellingFormat >> initialize [

	super initialize.
	encoding := SpellingEncoding named: 'ISO8859-1'.
	notation := SpellingByteFlagNotation new.
	ignoredCharacters := ''.
	readsBackwards := false.
	flagAliases := OrderedCollection new.
	descriptionAliases := OrderedCollection new.
	flagSets := Dictionary new
]

{ #category : 'accessing' }
SpellingFormat >> notation [

	^ notation
]

{ #category : 'accessing' }
SpellingFormat >> notation: anObject [

	notation := anObject
]

{ #category : 'accessing' }
SpellingFormat >> readsBackwards [

	^ readsBackwards
]

{ #category : 'accessing' }
SpellingFormat >> readsBackwards: anObject [

	readsBackwards := anObject
]

{ #category : 'reading' }
SpellingFormat >> textIn: aString [
	"Answer aString as the dictionary keeps its words: without the characters to ignore, and backwards when the words are kept so."

	| text |
	text := self withoutIgnored: (encoding decode: aString).
	^ readsBackwards
		  ifTrue: [ text reversed ]
		  ifFalse: [ text ]
]

{ #category : 'reading' }
SpellingFormat >> withoutIgnored: aString [

	^ (ignoredCharacters isEmpty or: [ aString noneSatisfy: [ :each | ignoredCharacters includes: each ] ])
		  ifTrue: [ aString ]
		  ifFalse: [ aString reject: [ :each | ignoredCharacters includes: each ] ]
]
