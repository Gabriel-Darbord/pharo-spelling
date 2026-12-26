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
SpellingReplacement class >> for: aWord pronounced: aString [
	"Answer the replacement of a `ph:` field. It writes aWord, or, with `wrong->right`, what follows the arrow. In `prity*` for `pretty`, both lose their last letter, so that `pritier` is corrected too."

	| arrow |
	arrow := aString findString: '->'.
	arrow > 1 ifTrue: [ ^ self replace: (aString first: arrow - 1) by: (aString allButFirst: arrow + 1) ].
	^ (aString size > 2 and: [ aString last = $* and: [ aWord size > 1 ] ])
		  ifTrue: [ self replace: (aString allButLast: 2) by: aWord allButLast ]
		  ifFalse: [ self replace: aString by: aWord ]
]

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

{ #category : 'instance creation' }
SpellingReplacement class >> replace: aString by: anotherString [

	^ self new
		  text: aString;
		  replacement: anotherString;
		  atStart: false;
		  atEnd: false;
		  yourself
]

{ #category : 'enumerating' }
SpellingReplacement >> alternativesFor: aString do: aBlock [
	"Evaluate aBlock with aString after one replacement, for each place where my text stands."

	self placesIn: aString do: [ :index |
			aBlock value: (String streamContents: [ :stream |
						 stream
							 next: index - 1 putAll: aString startingAt: 1;
							 nextPutAll: replacement;
							 next: aString size - index - text size + 1 putAll: aString startingAt: index + text size ]) ]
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

{ #category : 'testing' }
SpellingReplacement >> isAnchored [
	"Answer whether the mistake is only one at the start or at the end of a word."

	^ atStart or: [ atEnd ]
]

{ #category : 'enumerating' }
SpellingReplacement >> placesIn: aString do: aBlock [
	"Evaluate aBlock with each index where my text stands in aString. Places can overlap."

	| index |
	atStart ifTrue: [
			((aString beginsWith: text) and: [ atEnd not or: [ aString size = text size ] ]) ifTrue: [ aBlock value: 1 ].
			^ self ].
	atEnd ifTrue: [
			(aString endsWith: text) ifTrue: [ aBlock value: aString size - text size + 1 ].
			^ self ].
	index := 0.
	[ (index := aString findString: text startingAt: index + 1) > 0 ] whileTrue: [ aBlock value: index ]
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
