"
I am something wrong in a dictionary file: the file, the line, and an explanation. I print as `en_US.aff:12: the explanation`.

`SpellingDictionary >> #problems` answers those of a dictionary. The rest of the dictionary works without the wrong line.
"
Class {
	#name : 'SpellingProblem',
	#superclass : 'Object',
	#instVars : [
		'fileName',
		'lineNumber',
		'explanation'
	],
	#category : 'Spelling-Core-Reading',
	#package : 'Spelling-Core',
	#tag : 'Reading'
}

{ #category : 'instance creation' }
SpellingProblem class >> fileName: aString lineNumber: anIntegerOrNil explanation: anotherString [

	^ self new
		  setFileName: aString lineNumber: anIntegerOrNil explanation: anotherString;
		  yourself
]

{ #category : 'accessing' }
SpellingProblem >> explanation [

	^ explanation
]

{ #category : 'accessing' }
SpellingProblem >> fileName [

	^ fileName
]

{ #category : 'accessing' }
SpellingProblem >> lineNumber [

	^ lineNumber
]

{ #category : 'printing' }
SpellingProblem >> printOn: aStream [

	aStream nextPutAll: fileName.
	lineNumber ifNotNil: [
			aStream
				nextPut: $:;
				print: lineNumber ].
	aStream
		nextPutAll: ': ';
		nextPutAll: explanation
]

{ #category : 'initialization' }
SpellingProblem >> setFileName: aString lineNumber: anIntegerOrNil explanation: anotherString [

	fileName := aString.
	lineNumber := anIntegerOrNil.
	explanation := anotherString
]
