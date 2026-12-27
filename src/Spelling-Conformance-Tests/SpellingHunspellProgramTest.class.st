"
I check how the output of the program hunspell is read. The program itself is not needed.
"
Class {
	#name : 'SpellingHunspellProgramTest',
	#superclass : 'TestCase',
	#category : 'Spelling-Conformance-Tests',
	#package : 'Spelling-Conformance-Tests'
}

{ #category : 'tests' }
SpellingHunspellProgramTest >> testAnswers [

	| program output |
	program := SpellingHunspellProgram new.
	output := '*

& dgo 2 1: dog, ego

# xqz 1

' readStream.
	self assert: (program nextAnswerFor: 'dog' from: output) equals: true -> #(  ).
	self assert: (program nextAnswerFor: 'dgo' from: output) equals: false -> #( 'dog' 'ego' ).
	self assert: (program nextAnswerFor: 'xqz' from: output) equals: false -> #(  )
]

{ #category : 'tests' }
SpellingHunspellProgramTest >> testStems [

	| program output |
	program := SpellingHunspellProgram new.
	output := 'Bills bill
Bills Bill

xqz

dogs dog
' readStream.
	self assert: (program nextStemsOf: 'Bills' from: output) equals: #( 'bill' 'Bill' ).
	self assert: (program nextStemsOf: 'xqz' from: output) equals: #(  ).
	self assert: (program nextStemsOf: 'dogs' from: output) equals: #( 'dog' )
]
