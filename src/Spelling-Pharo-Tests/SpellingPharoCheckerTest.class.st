Class {
	#name : 'SpellingPharoCheckerTest',
	#superclass : 'SpellingPharoTestCase',
	#category : 'Spelling-Pharo-Tests',
	#package : 'Spelling-Pharo-Tests'
}

{ #category : 'tests' }
SpellingPharoCheckerTest >> testClassAndPackage [

	| expected |
	checkedClass comment: 'I receve'.
	checkedClass class compile: 'mesage' classified: 'testing'.
	self compile: 'colur'.
	expected := #( #( 'receve' 'comment' ) #( 'Spelling' 'class name' ) #( 'Checked' 'class name' ) #( 'Class' 'class name' )
	               #( 'colur' 'method name' ) #( 'mesage' 'method name' ) ).
	self assert: (checker findingsInClass: checkedClass) areFindings: expected.
	self assert: (checker findingsInPackage: checkedClass package) areFindings: expected
]

{ #category : 'tests' }
SpellingPharoCheckerTest >> testInheritedName [
	"The class that gave the name first is the place to change it."

	self assertEmpty: (checker findingsInMethod: (self compile: 'initialize
	^ self'))
]

{ #category : 'tests' }
SpellingPharoCheckerTest >> testMethod [

	| method |
	method := self compile: 'receiveMesage: aTxet
	"I receve the message"
	| colur |
	colur := ''The mesage''.
	^ [ :txet | colur ]'.
	self
		assert: (checker findingsInMethod: method)
		areFindings:
			#( #( 'Mesage' 'method name' ) #( 'Txet' 'argument' ) #( 'txet' 'argument' ) #( 'colur' 'variable' ) #( 'receve' 'comment' )
			   #( 'mesage' 'string' ) )
]

{ #category : 'tests' }
SpellingPharoCheckerTest >> testNameParts [
	"The letter case of a name does not count. Two letters and capitals are abbreviations."

	self assertEmpty: (checker findingsInMethod: (self compile: 'htmlLondonPharo: tx
	^ self XYZText: tx')).
	self assert: (checker acceptsPart: 'Html').
	self assert: (checker acceptsPart: 'XYZ').
	self deny: (checker acceptsPart: 'Xyz')
]

{ #category : 'tests' }
SpellingPharoCheckerTest >> testPlaceOfFinding [

	| finding |
	finding := (checker findingsInMethod: (self compile: 'text
	"see the mesage"')) first.
	self assert: finding location equals: 'SpellingCheckedClass>>#text'.
	self assert: finding line equals: '"see the mesage"'.
	self assert: finding suggestions asArray equals: #( 'message' )
]

{ #category : 'tests' }
SpellingPharoCheckerTest >> testStrings [
	"One word that starts with a small letter is a key, and so is a symbol."

	self
		assert: (checker findingsInMethod: (self compile: 'text
	^ { ''mesage''. ''Mesage''. #mesage. #( ''the mesage'' mesage ) }'))
		areFindings: #( #( 'Mesage' 'string' ) #( 'mesage' 'string' ) )
]
