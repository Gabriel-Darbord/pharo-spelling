"
I change the case of words in Turkish, Azeri and Crimean Tatar, where the capital of `i` is `İ`, and the small letter of `I` is `ı`.
"
Class {
	#name : 'SpellingTurkicCasing',
	#superclass : 'SpellingCasing',
	#category : 'Spelling-Core-Model',
	#package : 'Spelling-Core',
	#tag : 'Model'
}

{ #category : 'testing' }
SpellingTurkicCasing >> keepsFirstLetterOf: aString [

	^ false
]

{ #category : 'converting' }
SpellingTurkicCasing >> lowercaseOf: aCharacter [

	aCharacter = $I ifTrue: [ ^ Character value: 16r131 ].
	aCharacter asInteger = 16r130 ifTrue: [ ^ $i ].
	^ super lowercaseOf: aCharacter
]

{ #category : 'characters' }
SpellingTurkicCasing >> uppercaseOf: aCharacter [

	aCharacter = $i ifTrue: [ ^ Character value: 16r130 ].
	^ super uppercaseOf: aCharacter
]
