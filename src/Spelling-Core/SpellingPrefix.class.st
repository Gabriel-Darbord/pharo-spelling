"
I am a rule of PFX: I work on the start of a word.
"
Class {
	#name : 'SpellingPrefix',
	#superclass : 'SpellingAffix',
	#category : 'Spelling-Core-Model',
	#package : 'Spelling-Core',
	#tag : 'Model'
}

{ #category : 'testing' }
SpellingPrefix >> accepts: aWord [

	^ (condition matchesStartOf: aWord) and: [ aWord beginsWith: stripped ]
]

{ #category : 'private' }
SpellingPrefix >> addTo: aWord [

	^ text , (aWord allButFirst: stripped size)
]

{ #category : 'adding' }
SpellingPrefix >> addToRules: aRules [

	aRules addPrefix: self
]

{ #category : 'private' }
SpellingPrefix >> replaceMineIn: aWord [

	^ stripped isEmpty
		  ifTrue: [ aWord allButFirst: text size ]
		  ifFalse: [ stripped , (aWord allButFirst: text size) ]
]
