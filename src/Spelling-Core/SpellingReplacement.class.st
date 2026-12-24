"
I am one line of REP: a mistake people make and what they meant. `^` and `$` tie the mistake to the start or to the end of the word. An underscore in the replacement stands for a space.
"
Class {
	#name : 'SpellingReplacement',
	#superclass : 'Object',
	#instVars : [
		'text',
		'replacement',
		'atStart',
		'atEnd'
	],
	#category : 'Spelling-Core-Model',
	#package : 'Spelling-Core',
	#tag : 'Model'
}

{ #category : 'instance creation' }
SpellingReplacement class >> from: aString to: anotherString [
	"Answer the replacement written as in REP."

	| text atStart atEnd |
	text := aString.
	atStart := text beginsWith: '^'.
	atStart ifTrue: [ text := text allButFirst ].
	atEnd := text endsWith: '$'.
	atEnd ifTrue: [ text := text allButLast ].
	^ self new
		  text: (text copyReplaceAll: '_' with: ' ');
		  replacement: (anotherString copyReplaceAll: '_' with: ' ');
		  atStart: atStart;
		  atEnd: atEnd;
		  yourself
]

{ #category : 'testing' }
SpellingReplacement >> atEnd [

	^ atEnd
]

{ #category : 'accessing' }
SpellingReplacement >> atEnd: aBoolean [

	atEnd := aBoolean
]

{ #category : 'testing' }
SpellingReplacement >> atStart [

	^ atStart
]

{ #category : 'accessing' }
SpellingReplacement >> atStart: aBoolean [

	atStart := aBoolean
]

{ #category : 'accessing' }
SpellingReplacement >> replacement [

	^ replacement
]

{ #category : 'accessing' }
SpellingReplacement >> replacement: aString [

	replacement := aString
]

{ #category : 'accessing' }
SpellingReplacement >> text [

	^ text
]

{ #category : 'accessing' }
SpellingReplacement >> text: aString [

	text := aString
]
