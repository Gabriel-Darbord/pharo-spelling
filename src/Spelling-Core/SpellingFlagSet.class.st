"
I am the set of flags of a dictionary word, or the continuation classes of an affix.

A flag is an integer, whatever its notation in the files: see SpellingFlagReader. Many words share the same flags, so the readers keep one instance of me for all of them. I never change.

	(SpellingFlagSet withAll: #( 66 65 )) includes: 65 ""true""
"
Class {
	#name : 'SpellingFlagSet',
	#superclass : 'Object',
	#instVars : [
		'flags'
	],
	#category : 'Spelling-Core-Model',
	#package : 'Spelling-Core',
	#tag : 'Model'
}

{ #category : 'instance creation' }
SpellingFlagSet class >> empty [

	^ self withAll: #(  )
]

{ #category : 'accessing' }
SpellingFlagSet class >> forCapitals [
	"Answer the flag of the entries that stand only for words in capitals. No dictionary can write it."

	^ -1
]

{ #category : 'accessing' }
SpellingFlagSet class >> forbidden [
	"Answer the flag of a word that a person forbids, for a dictionary without FORBIDDENWORD. No dictionary can write it."

	^ -2
]

{ #category : 'instance creation' }
SpellingFlagSet class >> withAll: aCollection [

	^ self basicNew initializeWithAll: aCollection
]

{ #category : 'adding' }
SpellingFlagSet >> copyWith: aFlag [

	^ self class withAll: (flags copyWith: aFlag)
]

{ #category : 'accessing' }
SpellingFlagSet >> flags [

	^ flags
]

{ #category : 'testing' }
SpellingFlagSet >> includes: aFlag [
	"Answer whether I hold aFlag. The flag of an option the dictionary does not set is nil, which I never hold."

	1 to: flags size do: [ :index | (flags at: index) == aFlag ifTrue: [ ^ true ] ].
	^ false
]

{ #category : 'initialization' }
SpellingFlagSet >> initializeWithAll: aCollection [

	flags := aCollection asSet asArray sort
]

{ #category : 'testing' }
SpellingFlagSet >> isEmpty [

	^ flags isEmpty
]

{ #category : 'printing' }
SpellingFlagSet >> printOn: aStream [

	super printOn: aStream.
	flags printElementsOn: aStream
]
