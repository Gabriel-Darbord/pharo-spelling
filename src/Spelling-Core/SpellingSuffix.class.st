"
I am a rule of SFX: I work on the end of a word.
"
Class {
	#name : 'SpellingSuffix',
	#superclass : 'SpellingAffix',
	#category : 'Spelling-Core-Model',
	#package : 'Spelling-Core',
	#tag : 'Model'
}

{ #category : 'testing' }
SpellingSuffix >> accepts: aWord [

	^ (condition matchesEndOf: aWord) and: [ aWord endsWith: stripped ]
]

{ #category : 'private' }
SpellingSuffix >> addTo: aWord [

	^ (aWord first: aWord size - stripped size) , text
]

{ #category : 'adding' }
SpellingSuffix >> addToRules: aRules [

	aRules addSuffix: self
]

{ #category : 'private' }
SpellingSuffix >> replaceMineIn: aWord [

	| kept |
	kept := aWord first: aWord size - text size.
	^ stripped isEmpty
		  ifTrue: [ kept ]
		  ifFalse: [ kept , stripped ]
]
