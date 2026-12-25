"
I ask the program hunspell about words, to compare its answers with those of this library.

	(SpellingHunspellProgram file: '/usr/bin/hunspell')
		answersFor: #('dog' 'dgo')
		with: 'en_US.aff'

Each answer is a pair: whether the program takes the word for right, and its suggestions.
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
	"Answer, for each word of aCollection, whether the program takes it for right, and its suggestions. A tab after the word keeps the program from cutting it."

	| input output |
	input := folder / 'words.txt'.
	output := folder / 'answers.txt'.
	input ensureDelete.
	output ensureDelete.
	input writeStreamDo: [ :stream |
			aCollection do: [ :each |
					stream
						nextPut: $^;
						nextPutAll: each;
						tab;
						nextPut: Character lf ] ].
	self run: anAffixFile asFileReference on: input to: output.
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
SpellingHunspellProgram >> run: anAffixFile on: input to: output [

	LibC runCommand: ('LC_ALL=en_US.UTF-8 "{1}" -i UTF-8 -1 -a -d "{2}" < "{3}" > "{4}"' format: {
				 file pathString.
				 anAffixFile withoutExtension pathString.
				 input pathString.
				 output pathString })
]

{ #category : 'asking' }
SpellingHunspellProgram >> setFile: aFileReference [

	file := aFileReference.
	folder := FileLocator temp asFileReference / ('spelling-' , UUID new asString).
	folder ensureCreateDirectory
]
