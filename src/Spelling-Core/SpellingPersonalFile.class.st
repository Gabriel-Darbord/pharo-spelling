"
I keep a personal word list in a file. It has the format of the personal dictionaries of Hunspell, with one word in a line:

```
Pharo
blog/dog
*wether
```

`blog/dog` adds `blog` and gives it the same affixes as `dog`, so `blogs` is right too. `*wether` forbids a word. The file is in UTF-8.

A word can have these signs too, such as `and/or`. I write a backslash before a star at its start and before a slash, as in `and\/or`. The program `hunspell` does not know this backslash.

```smalltalk
aDictionary usePersonalFile: 'words.txt'.
aDictionary add: 'Pharo'. ""The file is written now.""
```
"
Class {
	#name : 'SpellingPersonalFile',
	#superclass : 'Object',
	#instVars : [
		'file',
		'lines'
	],
	#category : 'Spelling-Core-Model',
	#package : 'Spelling-Core',
	#tag : 'Model'
}

{ #category : 'instance creation' }
SpellingPersonalFile class >> on: aFileReference [

	^ self new
		  setFile: aFileReference asFileReference;
		  yourself
]

{ #category : 'adding' }
SpellingPersonalFile >> add: aString [

	self keep: (self lineTextOf: aString) for: aString
]

{ #category : 'adding' }
SpellingPersonalFile >> add: aString like: aModel [

	self keep: (self lineTextOf: aString) , '/' , (self lineTextOf: aModel) for: aString
]

{ #category : 'reading' }
SpellingPersonalFile >> add: aLine to: aWordKeeper [

	| stream word |
	stream := aLine readStream.
	(stream peekFor: $*) ifTrue: [ ^ aWordKeeper forbid: (self textFrom: stream upToSlash: false) ].
	word := self textFrom: stream upToSlash: true.
	(stream peekFor: $/)
		ifTrue: [ aWordKeeper add: word like: (self textFrom: stream upToSlash: false) ]
		ifFalse: [ aWordKeeper add: word ]
]

{ #category : 'reading' }
SpellingPersonalFile >> addTo: aWordKeeper [
	"Tell aWordKeeper all that is in the file. It understands `add:`, `add:like:` and `forbid:`, as a dictionary does."

	lines do: [ :line | self add: line to: aWordKeeper ]
]

{ #category : 'adding' }
SpellingPersonalFile >> forbid: aString [

	self keep: '*' , (self lineTextOf: aString) for: aString
]

{ #category : 'private' }
SpellingPersonalFile >> keep: aLine for: aString [
	"The new line takes the place of what the file says about this word."

	lines := (lines reject: [ :each | (self wordIn: each) = aString ]) copyWith: aLine.
	self write
]

{ #category : 'private' }
SpellingPersonalFile >> lineTextOf: aString [
	"Answer aString as it stands in a line. A star at its start and a slash have a meaning in the file, so a backslash goes before them. It also goes before a backslash that would be read as such a sign."

	^ String streamContents: [ :line |
			  aString doWithIndex: [ :each :index |
					  ((each = $* and: [ index = 1 ]) or: [
						   each = $/ or: [ each = $\ and: [ '*/\' includes: (aString at: index + 1 ifAbsent: [ $\ ]) ] ] ]) ifTrue: [
						  line nextPut: $\ ].
					  line nextPut: each ] ]
]

{ #category : 'removing' }
SpellingPersonalFile >> remove: aString [

	lines := lines reject: [ :each | (self wordIn: each) = aString ].
	self write
]

{ #category : 'initialization' }
SpellingPersonalFile >> setFile: aFileReference [

	file := aFileReference.
	lines := file exists
		         ifTrue: [
		         (file readStreamDo: [ :stream | stream upToEnd lines collect: [ :each | each trimBoth ] ]) reject: [ :each |
			         each isEmpty ] ]
		         ifFalse: [ #(  ) ]
]

{ #category : 'reading' }
SpellingPersonalFile >> textFrom: aStream upToSlash: aBoolean [
	"Answer the text up to the end, or up to the next slash. A slash at the start of the line belongs to the word, and so does a sign with a backslash before it."

	^ String streamContents: [ :text |
			  [ aStream atEnd or: [ aBoolean and: [ aStream position > 0 and: [ aStream peek = $/ ] ] ] ] whileFalse: [
					  | character |
					  character := aStream next.
					  (character = $\ and: [ aStream atEnd not and: [ '*/\' includes: aStream peek ] ]) ifTrue: [ character := aStream next ].
					  text nextPut: character ] ]
]

{ #category : 'private' }
SpellingPersonalFile >> wordIn: aLine [

	| stream |
	stream := aLine readStream.
	^ self textFrom: stream upToSlash: (stream peekFor: $*) not
]

{ #category : 'private' }
SpellingPersonalFile >> write [

	file parent ensureCreateDirectory.
	file ensureDelete.
	file writeStreamDo: [ :stream |
			lines do: [ :each |
					stream
						nextPutAll: each;
						nextPut: Character lf ] ]
]
