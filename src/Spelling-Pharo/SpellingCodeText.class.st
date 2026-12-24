"
I am a comment or a string to check, a part of a SpellingCodeSource.

- kind: what I am, in words: `comment` or `string`.
- delimiter: the quote around me, or nil for the comment of a class. Inside of me, two of them stand for one.
- start: the place of my first character in the source.
- text: what I say, with single quotes.
"
Class {
	#name : 'SpellingCodeText',
	#superclass : 'Object',
	#instVars : [
		'source',
		'kind',
		'delimiter',
		'start',
		'text'
	],
	#category : 'Spelling-Pharo',
	#package : 'Spelling-Pharo'
}

{ #category : 'instance creation' }
SpellingCodeText class >> comment: aCommentNode in: aSource [

	^ self new
		  setSource: aSource
		  kind: 'comment'
		  delimiter: $"
		  start: aCommentNode start + 1
		  text: aCommentNode contents;
		  yourself
]

{ #category : 'instance creation' }
SpellingCodeText class >> commentOf: aClass [

	| source |
	source := SpellingClassCommentSource on: aClass.
	^ self new
		  setSource: source
		  kind: 'comment'
		  delimiter: nil
		  start: 1
		  text: source contents;
		  yourself
]

{ #category : 'instance creation' }
SpellingCodeText class >> string: aLiteralNode in: aSource [

	^ self new
		  setSource: aSource
		  kind: 'string'
		  delimiter: $'
		  start: aLiteralNode start + 1
		  text: aLiteralNode value;
		  yourself
]

{ #category : 'accessing' }
SpellingCodeText >> behavior [

	^ source behavior
]

{ #category : 'browsing' }
SpellingCodeText >> browse [

	source browse
]

{ #category : 'testing' }
SpellingCodeText >> canReplace [

	^ true
]

{ #category : 'accessing' }
SpellingCodeText >> kind [

	^ kind
]

{ #category : 'accessing' }
SpellingCodeText >> lineOf: aTextWord [
	"Answer the line of the source around aTextWord."

	^ source lineOf: (self sourcePlaceOf: aTextWord start)
]

{ #category : 'accessing' }
SpellingCodeText >> location [

	^ source location
]

{ #category : 'private' }
SpellingCodeText >> quoted: aString [
	"Answer aString as it stands in the source, where my delimiter is doubled."

	delimiter ifNil: [ ^ aString ].
	^ String streamContents: [ :stream |
			  aString do: [ :each |
					  stream nextPut: each.
					  each = delimiter ifTrue: [ stream nextPut: each ] ] ]
]

{ #category : 'replacing' }
SpellingCodeText >> replace: aTextWord with: aString [

	source replace: (self quoted: aTextWord text) at: (self sourcePlaceOf: aTextWord start) with: (self quoted: aString)
]

{ #category : 'initialization' }
SpellingCodeText >> setSource: aSource kind: aString delimiter: aCharacter start: anInteger text: anotherString [

	source := aSource.
	kind := aString.
	delimiter := aCharacter.
	start := anInteger.
	text := anotherString
]

{ #category : 'private' }
SpellingCodeText >> sourcePlaceOf: anInteger [
	"Answer the place in the source of the character at anInteger in my text."

	^ start + (self quoted: (text copyFrom: 1 to: anInteger - 1)) size
]

{ #category : 'accessing' }
SpellingCodeText >> text [

	^ text
]
