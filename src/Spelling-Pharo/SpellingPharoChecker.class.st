"
I find the wrong words in the code of the image: in comments, in strings, and inside the names of classes, methods and variables.

```smalltalk
| checker |
checker := SpellingPharoChecker dictionary: (SpellingDictionary fromFile: 'en_US.aff').
checker findingsInClass: MyClass.
checker findingsInPackage: MyClass package
```

I answer a list of SpellingFinding, and I never change code.

What I leave out:

- Parts of a name with one or two letters, and parts in capitals, which are abbreviations. The letter case of a name does not count: `html` is right because `HTML` is.
- The name of a method that a superclass has too. It is reported there.
- A string of one word that starts with a small letter. It is a key or other data.
"
Class {
	#name : 'SpellingPharoChecker',
	#superclass : 'Object',
	#instVars : [
		'dictionary',
		'vocabulary',
		'textChecker',
		'nameCutter'
	],
	#category : 'Spelling-Pharo',
	#package : 'Spelling-Pharo'
}

{ #category : 'instance creation' }
SpellingPharoChecker class >> dictionary: aDictionary [

	^ self dictionary: aDictionary vocabulary: SpellingImageVocabulary new
]

{ #category : 'instance creation' }
SpellingPharoChecker class >> dictionary: aDictionary vocabulary: aVocabulary [

	^ self new
		  setDictionary: aDictionary vocabulary: aVocabulary;
		  yourself
]

{ #category : 'testing' }
SpellingPharoChecker >> acceptsPart: aString [
	"Answer whether aString is right as a part of a name. The letter case of a name says nothing about the word, but a part in capitals is an abbreviation."

	(aString size <= 2 or: [ aString allSatisfy: [ :each | each isUppercase ] ]) ifTrue: [ ^ true ].
	(vocabulary includesPart: aString) ifTrue: [ ^ true ].
	^ {
		  aString asLowercase.
		  aString asLowercase capitalized.
		  aString asUppercase } anySatisfy: [ :each | dictionary accepts: each ]
]

{ #category : 'accessing' }
SpellingPharoChecker >> dictionary [

	^ dictionary
]

{ #category : 'checking' }
SpellingPharoChecker >> findingsInClass: aClass [
	"Check all of a class or trait: its comment, its names, and the methods of both sides."

	^ Array streamContents: [ :stream |
			  stream
				  nextPutAll: (self findingsInCommentOf: aClass);
				  nextPutAll: (self findingsInNamesOf: aClass).
			  {
				  aClass.
				  aClass class } do: [ :side |
					  (side localMethods sorted: [ :one :other | one selector <= other selector ]) do: [ :each |
						  stream nextPutAll: (self findingsInMethod: each) ] ] ]
]

{ #category : 'checking' }
SpellingPharoChecker >> findingsInCommentOf: aClass [
	"A class without a comment answers a text that asks for one. It is not checked."

	aClass hasComment ifFalse: [ ^ #(  ) ].
	^ self findingsInText: (SpellingCodeText commentOf: aClass)
]

{ #category : 'checking' }
SpellingPharoChecker >> findingsInMethod: aMethod [
	"Check the comments, the strings and the names of a method."

	| source ast |
	source := SpellingMethodSource on: aMethod.
	ast := aMethod ast.
	^ Array streamContents: [ :stream |
			  (self inheritsName: aMethod) ifFalse: [
				  stream nextPutAll: (self findingsInName: aMethod selector kind: 'method name' source: source) ].
			  ast allArgumentVariables do: [ :each | stream nextPutAll: (self findingsInName: each kind: 'argument' source: source) ].
			  ast allTemporaryVariables do: [ :each | stream nextPutAll: (self findingsInName: each kind: 'variable' source: source) ].
			  (self textsOf: ast in: source) do: [ :each | stream nextPutAll: (self findingsInText: each) ] ]
]

{ #category : 'private' }
SpellingPharoChecker >> findingsInName: aString kind: anotherString source: aSource [

	^ (nameCutter wordsIn: aString) reject: [ :each | self acceptsPart: each text ] thenCollect: [ :each |
			  SpellingFinding
				  mistake: (SpellingMistake word: each dictionary: dictionary)
				  place: (SpellingCodeName name: aString kind: anotherString source: aSource) ]
]

{ #category : 'checking' }
SpellingPharoChecker >> findingsInNamesOf: aClass [
	"Check the names of the class and of its variables. The names of its methods belong to findingsInMethod:."

	| source |
	source := SpellingClassCommentSource on: aClass.
	^ Array streamContents: [ :stream |
			  stream nextPutAll: (self findingsInName: aClass name kind: 'class name' source: source).
			  aClass slotNames , aClass classVarNames , aClass class slotNames do: [ :each |
				  stream nextPutAll: (self findingsInName: each kind: 'variable' source: source) ] ]
]

{ #category : 'checking' }
SpellingPharoChecker >> findingsInPackage: aPackage [
	"Check the classes of the package. Methods that it adds to classes of other packages are checked too."

	^ Array streamContents: [ :stream |
			  (aPackage definedClasses asArray sorted: [ :one :other | one name <= other name ]) do: [ :each |
				  stream nextPutAll: (self findingsInClass: each) ].
			  aPackage extensionMethods do: [ :each | stream nextPutAll: (self findingsInMethod: each) ] ]
]

{ #category : 'private' }
SpellingPharoChecker >> findingsInText: aCodeText [

	^ (textChecker mistakesIn: aCodeText text) collect: [ :each | SpellingFinding mistake: each place: aCodeText ]
]

{ #category : 'testing' }
SpellingPharoChecker >> inheritsName: aMethod [
	"Answer whether a superclass has a method of this name. The name is reported there only."

	^ aMethod methodClass superclass isNotNil and: [ (aMethod methodClass superclass lookupSelector: aMethod selector) isNotNil ]
]

{ #category : 'testing' }
SpellingPharoChecker >> isText: anObject [
	"Answer whether the value of a literal is a string for persons. One word that starts with a small letter is a key or other data."

	^ anObject isString and: [
			  anObject isSymbol not and: [
				  anObject isNotEmpty and: [ anObject first isUppercase or: [ anObject anySatisfy: [ :each | each isSeparator ] ] ] ] ]
]

{ #category : 'initialization' }
SpellingPharoChecker >> setDictionary: aDictionary vocabulary: aVocabulary [

	dictionary := aDictionary.
	vocabulary := aVocabulary.
	textChecker := SpellingPharoTextChecker dictionary: aDictionary vocabulary: aVocabulary.
	nameCutter := SpellingNameCutter new
]

{ #category : 'private' }
SpellingPharoChecker >> textsOf: aMethodNode in: aSource [
	"Answer the comments and the strings of the method in their order."

	| texts |
	texts := aMethodNode allComments
		         collect: [ :each | each start -> (SpellingCodeText comment: each in: aSource) ]
		         as: OrderedCollection.
	aMethodNode allChildren
		select: [ :each | each isLiteralNode and: [ self isText: each value ] ]
		thenDo: [ :each | texts add: each start -> (SpellingCodeText string: each in: aSource) ].
	^ (texts sort: [ :one :other | one key <= other key ]) collect: [ :each | each value ]
]
