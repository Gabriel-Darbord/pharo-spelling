"
I ask the program hunspell about words, to compare its answers with those of this library.

	| program |
	program := SpellingHunspellProgram file: '/usr/bin/hunspell'.
	program answersFor: #('dog' 'dgo') with: 'en_US.aff'.
	program stemsFor: #('dogs') with: 'en_US.aff'.

Each answer is a pair: whether the program takes the word for right, and its suggestions. The stems of a word are an array.
"
Class {
	#name : 'SpellingHunspellProgram',
	#superclass : 'Object',
	#instVars : [
		'file',
		'folder'
	],
	#category : 'Spelling-Conformance',
	#package : 'Spelling-Conformance'
}

{ #category : 'instance creation' }
SpellingHunspellProgram class >> file: aFileReference [

	^ self new
		  setFile: aFileReference asFileReference;
		  yourself
]

{ #category : 'asking' }
SpellingHunspellProgram >> answersFor: aCollection with: anAffixFile [
	"Answer, for each word of aCollection, whether the program takes it for right, and its suggestions."

	| output |
	output := self run: '-1 -a' on: (aCollection collect: [ :each | self questionFor: each ]) with: anAffixFile.
	^ output readStreamDo: [ :stream |
			  stream nextLine.
			  aCollection collect: [ :each | self nextAnswerFor: each from: stream ] ]
]

{ #category : 'asking' }
SpellingHunspellProgram >> deleteFiles [
	"Delete what I asked and what the program answered."

	folder ensureDeleteAll
]

{ #category : 'asking' }
SpellingHunspellProgram >> nextAnswerFor: aWord from: aStream [
	"The first letter of a line says what the program thinks: `*` and others for a right word, `#` for a wrong one, and `& word count place: one, two` for a wrong one with suggestions. An empty line ends the answer to a word."

	| line answer |
	answer := true -> #(  ).
	[ (line := aStream nextLine) isEmptyOrNil ] whileFalse: [
			line first = $# ifTrue: [ answer := false -> #(  ) ].
			line first = $& ifTrue: [ answer := false -> (', ' split: ((line allButFirst: aWord size + 3) copyAfter: $:) trimLeft) asArray ] ].
	^ answer
]

{ #category : 'asking' }
SpellingHunspellProgram >> nextStemsOf: aWord from: aStream [
	"Each line has the word and one of its stems, or only the word when it has none. An empty line ends the answer to a word."

	^ Array streamContents: [ :stems |
			  | line |
			  [ (line := aStream nextLine) isEmptyOrNil ] whileFalse: [
				  line size > aWord size ifTrue: [ stems nextPut: (line allButFirst: aWord size + 1) ] ] ]
]

{ #category : 'asking' }
SpellingHunspellProgram >> questionFor: aWord [
	"The first sign keeps the program from taking aWord for a command, and a tab after it from cutting it."

	^ String streamContents: [ :line |
			  line
				  nextPut: $^;
				  nextPutAll: aWord;
				  tab ]
]

{ #category : 'asking' }
SpellingHunspellProgram >> run: aString on: aCollection with: anAffixFile [
	"Run the program with the options in aString and one line for each element of aCollection. Answer the file with its output."

	| input output |
	input := folder / 'words.txt'.
	output := folder / 'answers.txt'.
	input ensureDelete.
	output ensureDelete.
	input writeStreamDo: [ :stream |
			aCollection do: [ :each |
					stream
						nextPutAll: each;
						nextPut: Character lf ] ].
	LibC runCommand: ('LC_ALL=en_US.UTF-8 "{1}" -i UTF-8 {2} -d "{3}" < "{4}" > "{5}"' format: {
				 file pathString.
				 aString.
				 anAffixFile asFileReference withoutExtension pathString.
				 input pathString.
				 output pathString }).
	^ output
]

{ #category : 'asking' }
SpellingHunspellProgram >> setFile: aFileReference [

	file := aFileReference.
	folder := FileLocator temp asFileReference / ('spelling-' , UUID new asString).
	folder ensureCreateDirectory
]

{ #category : 'asking' }
SpellingHunspellProgram >> stemsFor: aCollection with: anAffixFile [
	"Answer, for each word of aCollection, the stems that the program finds. Only words of letters can be asked, because the program cuts the others."

	^ (self run: '-s' on: aCollection with: anAffixFile) readStreamDo: [ :stream |
		  aCollection collect: [ :each | self nextStemsOf: each from: stream ] ]
]
