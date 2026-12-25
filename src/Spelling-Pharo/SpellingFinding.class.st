"
I am a wrong word in the code of the image. I know where it is and what can stand there.

```smalltalk
| finding |
finding := (checker findingsInCommentOf: MyClass) first.
finding word. ""'recieve'""
finding suggestions. ""#('receive' 'relieve')""
finding replaceWith: 'receive'
```

Only `replaceWith:` changes code, and nothing in this library sends it unless a person asks for it.
"
Class {
	#name : 'SpellingFinding',
	#superclass : 'Object',
	#instVars : [
		'mistake',
		'place'
	],
	#category : 'Spelling-Pharo',
	#package : 'Spelling-Pharo'
}

{ #category : 'instance creation' }
SpellingFinding class >> mistake: aMistake place: aPlace [
	"aPlace is a SpellingCodeText or a SpellingCodeName."

	^ self new
		  setMistake: aMistake place: aPlace;
		  yourself
]

{ #category : 'accessing' }
SpellingFinding >> behavior [

	^ place behavior
]

{ #category : 'browsing' }
SpellingFinding >> browse [
	"Open the class or the method in a browser."

	place browse
]

{ #category : 'testing' }
SpellingFinding >> canReplace [
	"A word inside a name cannot be replaced here."

	^ place canReplace
]

{ #category : 'accessing' }
SpellingFinding >> kind [
	"Answer where I am in words: `comment`, `string`, `class name`, `method name`, `argument` or `variable`."

	^ place kind
]

{ #category : 'accessing' }
SpellingFinding >> line [
	"Answer the line of text around me, or the whole name."

	^ place lineOf: mistake
]

{ #category : 'accessing' }
SpellingFinding >> location [
	"Answer the name of the class, or of the class and the method."

	^ place location
]

{ #category : 'printing' }
SpellingFinding >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: self word;
		nextPutAll: ' in ';
		nextPutAll: self kind;
		nextPutAll: ' of ';
		nextPutAll: self location;
		nextPut: $)
]

{ #category : 'replacing' }
SpellingFinding >> replaceWith: aString [
	"Change the comment or the method in the image."

	place replace: mistake with: aString
]

{ #category : 'initialization' }
SpellingFinding >> setMistake: aMistake place: aPlace [

	mistake := aMistake.
	place := aPlace
]

{ #category : 'accessing' }
SpellingFinding >> suggestions [
	"Answer words that can stand here, the best one first."

	^ mistake suggestions
]

{ #category : 'accessing' }
SpellingFinding >> word [

	^ mistake text
]
