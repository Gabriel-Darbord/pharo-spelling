"
I change the case of words, and tell how a word is written: small, Capitalised, CAPITALS or miXed.

I know the letters of Unicode. SpellingTurkicCasing knows the dotless i.

	SpellingCasing new capitalized: 'élan' ""'Élan'""
"
Class {
	#name : 'SpellingCasing',
	#superclass : 'Object',
	#category : 'Spelling-Core-Model',
	#package : 'Spelling-Core',
	#tag : 'Model'
}

{ #category : 'instance creation' }
SpellingCasing class >> forLanguage: aString [
	"Answer the casing of a language code such as `tr_TR`."

	| code |
	code := (aString substrings: '_-') ifEmpty: [ '' ] ifNotEmpty: [ :parts | parts first ].
	^ (#( 'tr' 'az' 'crh' ) includes: code)
		  ifTrue: [ SpellingTurkicCasing new ]
		  ifFalse: [ self new ]
]

{ #category : 'converting' }
SpellingCasing >> capitalized: aString [
	"Answer aString with a capital first letter, the others as they are."

	aString ifEmpty: [ ^ aString ].
	^ aString copy
		  at: 1 put: (self uppercaseOf: aString first);
		  yourself
]

{ #category : 'private' }
SpellingCasing >> convert: aString with: aBlock [

	^ aString collect: aBlock
]

{ #category : 'testing' }
SpellingCasing >> isUppercase: aCharacter [

	^ (self lowercaseOf: aCharacter) ~= aCharacter
]

{ #category : 'testing' }
SpellingCasing >> kindOf: aString [
	"Answer how aString is written: #small, #capitalized, #capitals, #mixed, or #mixedCapitalized when it starts with a capital and holds others. Characters that have no case are small in a word without capitals, and capitals in the other words."

	| capitals neutrals |
	capitals := neutrals := 0.
	aString do: [ :each |
			(self isUppercase: each)
				ifTrue: [ capitals := capitals + 1 ]
				ifFalse: [ (self uppercaseOf: each) = each ifTrue: [ neutrals := neutrals + 1 ] ] ].
	capitals = 0 ifTrue: [ ^ #small ].
	(self isUppercase: aString first) ifTrue: [
			capitals = 1 ifTrue: [ ^ #capitalized ].
			^ capitals + neutrals = aString size
				  ifTrue: [ #capitals ]
				  ifFalse: [ #mixedCapitalized ] ].
	^ capitals + neutrals = aString size
		  ifTrue: [ #capitals ]
		  ifFalse: [ #mixed ]
]

{ #category : 'converting' }
SpellingCasing >> lowercase: aString [

	^ self convert: aString with: [ :each | self lowercaseOf: each ]
]

{ #category : 'characters' }
SpellingCasing >> lowercaseOf: aCharacter [

	^ aCharacter asLowercase
]

{ #category : 'converting' }
SpellingCasing >> uncapitalized: aString [

	aString ifEmpty: [ ^ aString ].
	^ aString copy
		  at: 1 put: (self lowercaseOf: aString first);
		  yourself
]

{ #category : 'converting' }
SpellingCasing >> uppercase: aString [

	^ self convert: aString with: [ :each | self uppercaseOf: each ]
]

{ #category : 'characters' }
SpellingCasing >> uppercaseOf: aCharacter [
	"Answer the capital of aCharacter. The sharp s has none here: see CHECKSHARPS. Pharo answers a unit sign for the omega, and nothing for the dotless i."

	| code |
	code := aCharacter asInteger.
	code < 128 ifTrue: [ ^ aCharacter asUppercase ].
	code = 16rDF ifTrue: [ ^ aCharacter ].
	code = 16r131 ifTrue: [ ^ $I ].
	code = 16r3C9 ifTrue: [ ^ Character value: 16r3A9 ].
	^ aCharacter asUppercase
]
