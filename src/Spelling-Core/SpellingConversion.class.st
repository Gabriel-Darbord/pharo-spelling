"
I am what one text of a SpellingConversionTable becomes: anywhere, at the start of the word, at its end, or when it is the whole word. Each may be nil.
"
Class {
	#name : 'SpellingConversion',
	#superclass : 'Object',
	#instVars : [
		'anywhere',
		'atStart',
		'atEnd',
		'whole'
	],
	#category : 'Spelling-Core-Model',
	#package : 'Spelling-Core',
	#tag : 'Model'
}

{ #category : 'accessing' }
SpellingConversion >> anywhere: aString [

	anywhere := aString
]

{ #category : 'accessing' }
SpellingConversion >> atEnd: aString [

	atEnd := aString
]

{ #category : 'accessing' }
SpellingConversion >> atStart: aString [

	atStart := aString
]

{ #category : 'accessing' }
SpellingConversion >> replacementAtStart: startBoolean atEnd: endBoolean [
	"Answer the most precise text for this place of the word, or nil. The end of a word counts more than its start."

	(startBoolean and: [ endBoolean and: [ whole isNotNil ] ]) ifTrue: [ ^ whole ].
	(endBoolean and: [ atEnd isNotNil ]) ifTrue: [ ^ atEnd ].
	(startBoolean and: [ atStart isNotNil ]) ifTrue: [ ^ atStart ].
	^ anywhere
]

{ #category : 'accessing' }
SpellingConversion >> whole: aString [

	whole := aString
]
