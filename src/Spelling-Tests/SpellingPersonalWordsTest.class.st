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
SpellingPersonalWordsTest >> testForbidWithTypographicApostrophe [
	"The dictionary has only the simple apostrophe, and takes the other one for it. A forbidden word stays wrong all the same."

	dictionary := self dictionaryWithRules: #(  ) words: #( 'l''acqua' 'l''amico' ).
	self assert: dictionary accepts: #( 'l\u2019acqua' ) refuses: #(  ).
	dictionary forbid: (self text: 'l\u2019acqua').
	self
		assert: dictionary
		accepts: #( 'l''acqua' 'l\u2019amico' )
		refuses: #( 'l\u2019acqua' 'L\u2019acqua' 'L\u2019ACQUA' 'l\u2019acqua.' 'l\u2019amico-l\u2019acqua' )
]

{ #category : 'tests' }
SpellingPersonalWordsTest >> testRemove [

	dictionary add: 'Pharo'.
	dictionary remove: 'Pharo'.
	self assert: dictionary accepts: #( 'dogs' ) refuses: #( 'Pharo' 'PHARO' )
]

{ #category : 'tests' }
SpellingPersonalWordsTest >> testSignsOfTheFileInWords [
	"A star at the start and a slash are signs of the file. In a word they come back as they were, and so does a backslash."

	| file other words |
	file := FileSystem memory / 'words.txt'.
	words := #( '*star' 'and/orx' 'a\b' 'a\/b' '\*c' 'b\*c' 'a\\d' 'e\' '/f' ).
	dictionary usePersonalFile: file.
	words do: [ :each | dictionary add: each ].
	dictionary
		add: 'x/y' like: 'dog';
		add: 'z\' like: 'dog';
		forbid: '*no/w'.
	other := self dictionaryWithRules: #( 'SFX S Y 1' 'SFX S 0 s .' ) words: #( 'dog/S' 'star' '*no\/w' 'and' 'no' ).
	self assert: other accepts: #( '*no/w' ) refuses: #(  ).
	other usePersonalFile: file.
	self assert: other accepts: words , #( 'x/ys' 'z\s' 'star' 'and' 'no' ) refuses: #( '*no/w' 'x' 'b' ).
	self assert: (file contents lines includes: 'a\b')
]
