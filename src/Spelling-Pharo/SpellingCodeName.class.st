"
I am the name of a class, a method or a variable. A name is not changed here: all code that uses it has to change with it, and the refactorings of Pharo do that.

- kind: what I name, in words, such as `method name`.
- source: the SpellingCodeSource I was read from.
"
Class {
	#name : 'SpellingCodeName',
	#superclass : 'Object',
	#instVars : [
		'name',
		'kind',
		'source'
	],
	#category : 'Spelling-Pharo',
	#package : 'Spelling-Pharo'
}

{ #category : 'instance creation' }
SpellingCodeName class >> name: aString kind: anotherString source: aSource [

	^ self new
		  setName: aString kind: anotherString source: aSource;
		  yourself
]

{ #category : 'accessing' }
SpellingCodeName >> behavior [

	^ source behavior
]

{ #category : 'browsing' }
SpellingCodeName >> browse [

	source browse
]

{ #category : 'testing' }
SpellingCodeName >> canReplace [

	^ false
]

{ #category : 'accessing' }
SpellingCodeName >> kind [

	^ kind
]

{ #category : 'accessing' }
SpellingCodeName >> lineOf: aTextWord [

	^ name asString
]

{ #category : 'accessing' }
SpellingCodeName >> location [

	^ source location
]

{ #category : 'replacing' }
SpellingCodeName >> replace: aTextWord with: aString [

	self error: 'Rename ' , name , ' with a refactoring, so that the code that uses it changes too.'
]

{ #category : 'initialization' }
SpellingCodeName >> setName: aString kind: anotherString source: aSource [

	name := aString.
	kind := anotherString.
	source := aSource
]

{ #category : 'accessing' }
SpellingCodeName >> text [

	^ name
]
