"
I write how a word sounds, with the lines of `PHONE`. Two words that sound alike get codes that look alike.

The lines come from the phonetic code of Aspell, which its manual describes: http://aspell.net/man-html/Phonetic-Code.html. At each place of the word the first line that fits writes its sound. A letter without a line is silent.

	(SpellingPhoneticTable rules: aDictionary rules suggestions phonetics) codeOf: 'KNIGHT'

Slots:
- rules: for each letter, the lines whose text starts with it, in the order of the file.
"
Class {
	#name : 'SpellingPhoneticTable',
	#superclass : 'Object',
	#instVars : [
		'rules'
	],
	#category : 'Spelling-Core-Suggesting',
	#package : 'Spelling-Core',
	#tag : 'Suggesting'
}

{ #category : 'instance creation' }
SpellingPhoneticTable class >> rules: aCollection [

	^ self new
		  setRules: aCollection;
		  yourself
]

{ #category : 'converting' }
SpellingPhoneticTable >> codeOf: aString [
	"Answer how aString, in capitals, sounds. The code is never longer than the word."

	| word index start isAgain code |
	word := aString.
	index := start := 1.
	isAgain := false.
	code := WriteStream on: (String new: word size).
	[ index <= word size ] whileTrue: [
			| rule size |
			rule := self ruleFor: word at: index start: start.
			size := rule ifNil: [ 1 ] ifNotNil: [ rule sizeIn: word at: index start: start ].
			(rule isNotNil and: [ rule continues and: [ isAgain not ] ])
				ifTrue: [
						word := word copyReplaceFrom: index to: index + size - 1 with: rule replacement.
						isAgain := true ]
				ifFalse: [
						(rule isNil or: [ rule continues ]) ifFalse: [
								self write: rule replacement on: code.
								size := size - rule keptSize max: 1.
								rule startsAgain ifTrue: [ start := index + size ] ].
						index := index + size.
						isAgain := false ] ].
	^ code contents first: (code position min: aString size)
]

{ #category : 'private' }
SpellingPhoneticTable >> ruleFor: aString at: anIndex start: aStart [
	"Answer the first line that fits and that does not give way to a longer text, or nil."

	^ (self rulesFor: (aString at: anIndex))
		  detect: [ :each |
				  | size |
				  size := each sizeIn: aString at: anIndex start: aStart.
				  size > 0 and: [
						  (self
							   yields: each
							   in: aString
							   at: anIndex + size - 1
							   start: aStart
							   after: size) not ] ]
		  ifNone: [ nil ]
]

{ #category : 'private' }
SpellingPhoneticTable >> rulesFor: aCharacter [

	^ rules at: aCharacter ifAbsent: [ #(  ) ]
]

{ #category : 'initialization' }
SpellingPhoneticTable >> setRules: aCollection [

	rules := (aCollection reject: [ :each | each text isEmpty ]) groupedBy: [ :each | each firstLetter ]
]

{ #category : 'private' }
SpellingPhoneticTable >> write: aString on: aStream [
	"Add the sound of a line. A letter that is already the last one of the code is not written twice, but the last letter of a sound is always written."

	aString doWithIndex: [ :letter :index |
		(index = aString size or: [ aStream position = 0 or: [ aStream contents last ~= letter ] ]) ifTrue: [ aStream nextPut: letter ] ]
]

{ #category : 'private' }
SpellingPhoneticTable >> yields: aRule in: aString at: anIndex start: aStart after: aSize [
	"Answer whether aRule, which ends at anIndex, gives way to a line of more than one letter that starts there."

	(aSize > 1 and: [ aRule canYield and: [ anIndex < aString size ] ]) ifFalse: [ ^ false ].
	^ (self rulesFor: (aString at: anIndex)) anySatisfy: [ :each |
		  each priority >= aRule priority and: [ (each sizeIn: aString at: anIndex start: aStart) > 1 ] ]
]
