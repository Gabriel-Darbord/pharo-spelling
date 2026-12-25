Class {
	#name : 'SpellingPersonalWordsTest',
	#superclass : 'SpellingTestCase',
	#instVars : [
		'dictionary'
	],
	#category : 'Spelling-Tests-Texts',
	#package : 'Spelling-Tests',
	#tag : 'Texts'
}

{ #category : 'running' }
SpellingPersonalWordsTest >> setUp [

	super setUp.
	dictionary := self dictionaryWithRules: #( 'TRY esr' 'SFX S Y 1' 'SFX S 0 s .' ) words: #( 'dog/S' 'house/S' )
]

{ #category : 'tests' }
SpellingPersonalWordsTest >> testAdd [

	dictionary add: 'Pharo'.
	self assert: dictionary accepts: #( 'Pharo' 'PHARO' ) refuses: #( 'pharo' 'Pharos' )
]

{ #category : 'tests' }
SpellingPersonalWordsTest >> testAddLike [
	"The new word takes the affixes of its model."

	dictionary add: 'image' like: 'dog'.
	self assert: dictionary accepts: #( 'image' 'images' ) refuses: #( 'imagess' )
]

{ #category : 'tests' }
SpellingPersonalWordsTest >> testAddedWordIsSuggested [

	self assert: dictionary for: 'imgae' suggests: #(  ).
	dictionary add: 'image'.
	self assert: dictionary for: 'imgae' suggests: #( 'image' )
]

{ #category : 'tests' }
SpellingPersonalWordsTest >> testChangesAreWritten [

	| file other |
	file := FileSystem memory / 'words.txt'.
	dictionary usePersonalFile: file.
	dictionary
		add: 'Pharo';
		add: 'wrong';
		remove: 'wrong'.
	other := self dictionaryWithRules: #(  ) words: #( 'dog' ).
	other usePersonalFile: file.
	self assert: other accepts: #( 'Pharo' ) refuses: #( 'wrong' )
]

{ #category : 'tests' }
SpellingPersonalWordsTest >> testFile [
	"The format is the one of the personal dictionary of Hunspell."

	| file |
	file := FileSystem memory / 'words.txt'.
	file writeStreamDo: [ :stream |
			stream
				nextPutAll: 'Pharo';
				lf;
				nextPutAll: 'image/dog';
				lf;
				nextPutAll: '*house';
				lf ].
	dictionary usePersonalFile: file.
	self assert: dictionary accepts: #( 'Pharo' 'images' 'dog' ) refuses: #( 'house' )
]

{ #category : 'tests' }
SpellingPersonalWordsTest >> testForbid [

	dictionary forbid: 'house'.
	self assert: dictionary accepts: #( 'dog' ) refuses: #( 'house' 'House' )
]

{ #category : 'tests' }
SpellingPersonalWordsTest >> testRemove [

	dictionary add: 'Pharo'.
	dictionary remove: 'Pharo'.
	self assert: dictionary accepts: #( 'dogs' ) refuses: #( 'Pharo' 'PHARO' )
]
