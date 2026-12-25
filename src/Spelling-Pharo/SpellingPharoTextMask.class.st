"
I also hide the code in the comments of Pharo: the blocks between `[[[` and `]]]`, and the lines that start with a space or a tab and have a sign of code in them.
"
Class {
	#name : 'SpellingPharoTextMask',
	#superclass : 'SpellingTextMask',
	#category : 'Spelling-Pharo',
	#package : 'Spelling-Pharo'
}

{ #category : 'testing' }
SpellingPharoTextMask >> hasCodeSign: aString [

	^ (#( ':=' '>>' '|' ';' '^' ) anySatisfy: [ :each | aString includesSubstring: each ]) or: [ aString trimRight endsWith: '.' ]
]

{ #category : 'hiding' }
SpellingPharoTextMask >> hideAll [

	self hideBracketBlocks.
	self hideCodeLines.
	super hideAll
]

{ #category : 'hiding' }
SpellingPharoTextMask >> hideBracketBlocks [
	"Hide the blocks of Microdown."

	| start stop |
	start := 1.
	[ (start := text indexOfSubCollection: '[[[' startingAt: start) = 0 ] whileFalse: [
			stop := text indexOfSubCollection: ']]]' startingAt: start.
			stop := stop = 0
				        ifTrue: [ text size ]
				        ifFalse: [ stop + 2 ].
			self hideFrom: start to: stop.
			start := stop ]
]

{ #category : 'hiding' }
SpellingPharoTextMask >> hideCodeLines [

	self linesDo: [ :start :stop |
			(start < stop and: [ (text at: start) isSeparator and: [ self hasCodeSign: (text copyFrom: start to: stop) ] ]) ifTrue: [
				self hideFrom: start to: stop ] ]
]
