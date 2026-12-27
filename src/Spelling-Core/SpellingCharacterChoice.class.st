"
I am the brackets of a condition: `[aeiou]` accepts one of these characters, `[^aeiou]` any other one.
"
Class {
	#name : 'SpellingCharacterChoice',
	#superclass : 'Object',
	#instVars : [
		'characters',
		'negated'
	],
	#category : 'Spelling-Core-Model',
	#package : 'Spelling-Core',
	#tag : 'Model'
}

{ #category : 'instance creation' }
SpellingCharacterChoice class >> from: aString [
	"Answer the choice written between brackets."

	| negated |
	negated := aString beginsWith: '^'.
	^ self new
		  setCharacters: (negated
				   ifTrue: [ aString allButFirst ]
				   ifFalse: [ aString ])
		  negated: negated;
		  yourself
]

{ #category : 'instance creation' }
SpellingCharacterChoice class >> only: aCharacter [

	^ self new
		  setCharacters: aCharacter asString negated: false;
		  yourself
]

{ #category : 'testing' }
SpellingCharacterChoice >> accepts: aCharacter [

	^ (characters includes: aCharacter) ~= negated
]

{ #category : 'printing' }
SpellingCharacterChoice >> printOn: aStream [

	aStream nextPut: $[.
	negated ifTrue: [ aStream nextPut: $^ ].
	aStream
		nextPutAll: characters;
		nextPut: $]
]

{ #category : 'initialization' }
SpellingCharacterChoice >> setCharacters: aString negated: aBoolean [

	characters := aString.
	negated := aBoolean
]
