"
I keep a personal word list in a file. It has the format of the personal dictionaries of Hunspell, with one word in a line:

```
Pharo
blog/dog
*wether
```

`blog/dog` adds `blog` and gives it the same affixes as `dog`, so `blogs` is right too. `*wether` forbids a word. The file is in UTF-8.

```smalltalk
aDictionary usePersonalFile: 'words.txt'.
aDictionary add: 'Pharo'. """"The file is written now.""""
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

	self keep: aString for: aString
]

{ #category : 'adding' }
SpellingPersonalFile >> add: aString like: aModel [

	self keep: aString , '/' , aModel for: aString
]

{ #category : 'reading' }
SpellingPersonalFile >> add: aLine to: aWordKeeper [

	| index |
	(aLine beginsWith: '*') ifTrue: [ ^ aWordKeeper forbid: aLine allButFirst ].
	index := aLine indexOf: $/ startingAt: 2.
	index = 0 ifTrue: [ ^ aWordKeeper add: aLine ].
	aWordKeeper add: (aLine first: index - 1) like: (aLine allButFirst: index)
]

{ #category : 'reading' }
SpellingPersonalFile >> addTo: aWordKeeper [
	"Tell aWordKeeper all that is in the file. It understands `add:`, `add:like:` and `forbid:`, as a dictionary does."

	lines do: [ :line | self add: line to: aWordKeeper ]
]

{ #category : 'adding' }
SpellingPersonalFile >> forbid: aString [

	self keep: '*' , aString for: aString
]

{ #category : 'private' }
SpellingPersonalFile >> keep: aLine for: aString [
	"The new line takes the place of what the file says about this word."

	lines := (lines reject: [ :each | (self wordIn: each) = aString ]) copyWith: aLine.
	self write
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

{ #category : 'private' }
SpellingPersonalFile >> wordIn: aLine [

	| line index |
	line := (aLine beginsWith: '*')
		        ifTrue: [ aLine allButFirst ]
		        ifFalse: [ aLine ].
	index := line indexOf: $/ startingAt: 2.
	^ index = 0
		  ifTrue: [ line ]
		  ifFalse: [ line first: index - 1 ]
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
