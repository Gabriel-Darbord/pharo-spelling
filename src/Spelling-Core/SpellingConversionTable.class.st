"
I am the table of ICONV or OCONV: texts to replace in a word before it is checked, or in what is answered.

At each place of the word the longest text that applies wins. An underscore ties a text to the start or to the end of the word, or to both.

	(SpellingConversionTable new
		add: 'ﬁ' as: 'fi';
		convert: 'ﬁne') ""'fine'""

I keep a SpellingConversion for each text, and the first characters of all texts, because most words hold none of them.
"
Class {
	#name : 'SpellingConversionTable',
	#superclass : 'Object',
	#instVars : [
		'conversions',
		'firstCharacters',
		'longest'
	],
	#category : 'Spelling-Core-Model',
	#package : 'Spelling-Core',
	#tag : 'Model'
}

{ #category : 'adding' }
SpellingConversionTable >> add: aString as: anotherString [
	"Convert the first text to the second one. Underscores around the first text stand for the start and the end of the word."

	| text conversion atStart atEnd |
	atStart := aString beginsWith: '_'.
	atEnd := aString size > 1 and: [ aString endsWith: '_' ].
	text := aString.
	atStart ifTrue: [ text := text allButFirst ].
	atEnd ifTrue: [ text := text allButLast ].
	text ifEmpty: [ ^ self ].
	conversion := conversions at: text ifAbsentPut: [ SpellingConversion new ].
	longest := longest max: text size.
	(firstCharacters includes: text first) ifFalse: [ firstCharacters := firstCharacters copyWith: text first ].
	atStart ifTrue: [
			^ atEnd
				  ifTrue: [ conversion whole: anotherString ]
				  ifFalse: [ conversion atStart: anotherString ] ].
	atEnd
		ifTrue: [ conversion atEnd: anotherString ]
		ifFalse: [ conversion anywhere: anotherString ]
]

{ #category : 'converting' }
SpellingConversionTable >> convert: aString [
	"Answer aString with every replacement done, in one pass from left to right."

	| index |
	(aString anySatisfy: [ :each | firstCharacters includes: each ]) ifFalse: [ ^ aString ].
	index := 1.
	^ String streamContents: [ :stream |
		  [ index <= aString size ] whileTrue: [ index := index + (self convert: aString at: index on: stream) ] ]
]

{ #category : 'private' }
SpellingConversionTable >> convert: aString at: start on: aStream [
	"Write what the text at this place becomes, and answer how many characters it had."

	(firstCharacters includes: (aString at: start)) ifTrue: [
			(longest min: aString size - start + 1) to: 1 by: -1 do: [ :size |
					(self replacementOf: aString from: start size: size) ifNotNil: [ :replacement |
							aStream nextPutAll: replacement.
							^ size ] ] ].
	aStream nextPut: (aString at: start).
	^ 1
]

{ #category : 'initialization' }
SpellingConversionTable >> initialize [

	super initialize.
	conversions := Dictionary new.
	firstCharacters := ''.
	longest := 0
]

{ #category : 'testing' }
SpellingConversionTable >> isEmpty [

	^ conversions isEmpty
]

{ #category : 'private' }
SpellingConversionTable >> replacementOf: aString from: start size: size [

	| conversion |
	conversion := conversions at: (aString copyFrom: start to: start + size - 1) ifAbsent: [ ^ nil ].
	^ conversion replacementAtStart: start = 1 atEnd: start + size - 1 = aString size
]
