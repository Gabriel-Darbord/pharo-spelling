"
I stand in for a SpellingCompoundFinder when the dictionary makes no compound words. I find none.
"
Class {
	#name : 'SpellingNoCompoundFinder',
	#superclass : 'Object',
	#category : 'Spelling-Core-Checking',
	#package : 'Spelling-Core',
	#tag : 'Checking'
}

{ #category : 'finding' }
SpellingNoCompoundFinder >> compoundOf: aString [

	^ nil
]

{ #category : 'finding' }
SpellingNoCompoundFinder >> compoundsOf: aString [

	^ #(  )
]
