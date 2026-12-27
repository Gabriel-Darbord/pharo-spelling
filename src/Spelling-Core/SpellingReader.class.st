"
I am what the readers of the two dictionary files share: I go through the lines of a file, I count them, and I keep a `SpellingProblem` for each wrong one.
"
Class {
	#name : 'SpellingReader',
	#superclass : 'Object',
	#instVars : [
		'fileName',
		'lineNumber',
		'problems',
		'format',
		'rules'
	],
	#category : 'Spelling-Core-Reading',
	#package : 'Spelling-Core',
	#tag : 'Reading'
}

{ #category : 'private' }
SpellingReader >> fieldsOf: aString [

	^ aString substrings: String space , String tab
]

{ #category : 'accessing' }
SpellingReader >> format [

	^ format
]

{ #category : 'accessing' }
SpellingReader >> format: aFormat [

	format := aFormat
]

{ #category : 'private' }
SpellingReader >> handle: aSignal [

	| problem |
	problem := SpellingProblem fileName: fileName lineNumber: lineNumber explanation: aSignal messageText.
	aSignal isResumable ifFalse: [
			aSignal
				problem: problem;
				messageText: problem printString;
				pass ].
	problems add: problem.
	aSignal resume: nil
]

{ #category : 'initialization' }
SpellingReader >> initialize [

	super initialize.
	problems := OrderedCollection new.
	format := SpellingFormat new
]

{ #category : 'private' }
SpellingReader >> lineEndIn: aString [
	"Answer the character that ends the lines. A text written in Pharo has no line feeds."

	^ (aString includes: Character lf)
		  ifTrue: [ Character lf ]
		  ifFalse: [ Character cr ]
]

{ #category : 'private' }
SpellingReader >> linesOf: aByteArray do: aBlock [
	"Evaluate aBlock with each line, without its end. Its characters are the bytes of the file: only the texts in it follow the encoding of the file, the flags do not."

	| start end last bytes separator |
	bytes := aByteArray asString.
	separator := self lineEndIn: bytes.
	lineNumber := 0.
	start := (aByteArray beginsWith: #[ 239 187 191 ])
		         ifTrue: [ 4 ]
		         ifFalse: [ 1 ].
	[ start <= bytes size ] whileTrue: [
			end := bytes indexOf: separator startingAt: start.
			end = 0 ifTrue: [ end := bytes size + 1 ].
			last := end - 1.
			(last >= start and: [ (bytes at: last) = Character cr ]) ifTrue: [ last := last - 1 ].
			lineNumber := lineNumber + 1.
			aBlock value: (bytes copyFrom: start to: last).
			start := end + 1 ]
]

{ #category : 'accessing' }
SpellingReader >> problems [

	^ problems
]

{ #category : 'reading' }
SpellingReader >> read: aByteArray named: aString [
	"Read the content of the file of this name. A wrong line is kept as a problem, and the reading goes on."

	fileName := aString.
	[ self readLinesOf: aByteArray ]
		on: SpellingFormatWarning , SpellingFormatError
		do: [ :signal | self handle: signal ]
]

{ #category : 'private' }
SpellingReader >> readLinesOf: aByteArray [

	self subclassResponsibility
]

{ #category : 'private' }
SpellingReader >> textIn: aString after: anInteger [
	"Answer what follows this place of aString, which is empty when the place is past the end."

	^ aString allButFirst: (anInteger min: aString size)
]
