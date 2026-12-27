"
I check how word files are read, and what is said about wrong lines.
"
Class {
	#name : 'SpellingWordFileReaderTest',
	#superclass : 'SpellingTestCase',
	#category : 'Spelling-Tests-Core',
	#package : 'Spelling-Tests',
	#tag : 'Core'
}

{ #category : 'running' }
SpellingWordFileReaderTest >> read: aString [

	^ self read: aString format: SpellingFormat new
]

{ #category : 'running' }
SpellingWordFileReaderTest >> read: aString format: aFormat [

	aFormat encoding: SpellingUtf8Encoding new.
	^ SpellingWordFileReader new
		  format: aFormat;
		  rules: SpellingRules new;
		  read: aString utf8Encoded named: 'test.dic';
		  yourself
]

{ #category : 'tests' }
SpellingWordFileReaderTest >> testAliases [

	| format reader |
	format := SpellingFormat new.
	format flagAliases add: (SpellingFlagSet withAll: { $A asInteger }).
	reader := self
		          read: '2
dog/1
cat/7'
		          format: format.
	self assert: (reader words at: 'dog') flags flags equals: { $A asInteger }.
	self assertEmpty: (reader words at: 'cat') flags.
	self assert: reader problems first printString equals: 'test.dic:3: There is no alias 7.'
]

{ #category : 'tests' }
SpellingWordFileReaderTest >> testDescriptionAfterSpace [

	self
		assert: ((self read: '1
drink po:verb') words at: 'drink') description
		equals: 'po:verb'
]

{ #category : 'tests' }
SpellingWordFileReaderTest >> testDescriptionAfterTab [

	| entry |
	entry := (self read: '1
drink/X	po:verb st:drink') words at: 'drink'.
	self assert: entry description equals: 'po:verb st:drink'.
	self assert: (entry fieldsNamed: 'st:') asArray equals: #( 'drink' )
]

{ #category : 'tests' }
SpellingWordFileReaderTest >> testEmptyFile [

	self assert: (self read: '') problems size equals: 1
]

{ #category : 'tests' }
SpellingWordFileReaderTest >> testEndsOfLines [

	self assert: ((self read: '1' , String crlf , 'dog/A' , String crlf) words at: 'dog') flags flags equals: { $A asInteger }
]

{ #category : 'tests' }
SpellingWordFileReaderTest >> testHomonymsKeepTheirOrder [

	| found |
	found := OrderedCollection new.
	((self read: '2
work/A
work/B') words at: 'work') homonymsDo: [ :each | found add: each flags flags first asCharacter ].
	self assert: found asArray equals: #( $A $B )
]

{ #category : 'tests' }
SpellingWordFileReaderTest >> testIgnoredCharacters [

	| format |
	format := SpellingFormat new.
	format ignoredCharacters: '-'.
	self assert: ((self
			  read: '1
co-op'
			  format: format) words at: 'coop') isNotNil
]

{ #category : 'tests' }
SpellingWordFileReaderTest >> testMissingCount [

	| reader |
	reader := self read: 'dog
cat'.
	self assert: reader words size equals: 2.
	self assert: reader problems size equals: 1
]

{ #category : 'tests' }
SpellingWordFileReaderTest >> testSlashInWord [

	| words |
	words := (self read: '3
km\/h/A
/foo
/bar/B') words.
	self assert: (words at: 'km/h') flags flags equals: { $A asInteger }.
	self assertEmpty: (words at: '/foo') flags.
	self assert: (words at: '/bar') flags flags equals: { $B asInteger }
]

{ #category : 'tests' }
SpellingWordFileReaderTest >> testWordWithSpace [

	self assert: ((self read: '1
a lot') words at: 'a lot') isNotNil
]

{ #category : 'tests' }
SpellingWordFileReaderTest >> testWordsAndFlags [

	| words |
	words := (self read: (self text: '2
m\u00e9sange/AB
chat')) words.
	self assert: words size equals: 2.
	self assert: (words at: (self text: 'm\u00e9sange')) flags flags equals: {
			$A asInteger.
			$B asInteger }.
	self assertEmpty: (words at: 'chat') flags.
	self assert: (words at: 'chien') isNil
]
