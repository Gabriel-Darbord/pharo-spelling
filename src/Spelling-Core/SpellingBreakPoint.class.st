"
I am one line of BREAK: a text at which a word may be cut, so that its two sides are checked alone. With `^` or `$` I am instead a text to remove from the start or from the end of a word.
"
Class {
	#name : 'SpellingBreakPoint',
	#superclass : 'Object',
	#instVars : [
		'text',
		'atStart',
		'atEnd'
	],
	#category : 'Spelling-Core-Model',
	#package : 'Spelling-Core',
	#tag : 'Model'
}

{ #category : 'instance creation' }
SpellingBreakPoint class >> from: aString [
	"Answer the break point written as in BREAK. A mark that stands alone is a text like others."

	| text atStart atEnd |
	text := aString.
	atStart := text size > 1 and: [ text beginsWith: '^' ].
	atStart ifTrue: [ text := text allButFirst ].
	atEnd := text size > 1 and: [ text endsWith: '$' ].
	atEnd ifTrue: [ text := text allButLast ].
	^ self new
		  text: text;
		  atStart: atStart;
		  atEnd: atEnd;
		  yourself
]

{ #category : 'testing' }
SpellingBreakPoint >> atEnd [

	^ atEnd
]

{ #category : 'accessing' }
SpellingBreakPoint >> atEnd: aBoolean [

	atEnd := aBoolean
]

{ #category : 'testing' }
SpellingBreakPoint >> atStart [

	^ atStart
]

{ #category : 'accessing' }
SpellingBreakPoint >> atStart: aBoolean [

	atStart := aBoolean
]

{ #category : 'accessing' }
SpellingBreakPoint >> text [

	^ text
]

{ #category : 'accessing' }
SpellingBreakPoint >> text: aString [

	text := aString
]
