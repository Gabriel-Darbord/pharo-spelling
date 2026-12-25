"
I find the first part of a Hungarian compound word before a hyphen, as `forró` in `forróvíz-tartály`. Hungarian spelling calls this the moving rule: words that are written apart, `forró víz`, come together when another word follows. The Hungarian dictionary marks the words that can stand here with the flags `F`, `G` and `H`. These letters are in no option of the affix file: Hunspell knows them, and its test `hu` shows them. A word with a suffix can stand here too, as `készenléti` in `készenlétihitel-megállapodás`.
"
Class {
	#name : 'SpellingMovableCompoundPartFinder',
	#superclass : 'SpellingCompoundPartFinder',
	#category : 'Spelling-Core-Checking',
	#package : 'Spelling-Core',
	#tag : 'Checking'
}

{ #category : 'private' }
SpellingMovableCompoundPartFinder >> allowsInside: anAffix [
	"Before a hyphen, a suffix needs no COMPOUNDPERMITFLAG."

	^ true
]

{ #category : 'private' }
SpellingMovableCompoundPartFinder >> canStandHere: anEntry [

	^ (self isMovable: anEntry) or: [ super canStandHere: anEntry ]
]

{ #category : 'private' }
SpellingMovableCompoundPartFinder >> isForbiddenInside: anEntry [

	^ (super isForbiddenInside: anEntry) and: [ (self isMovable: anEntry) not ]
]

{ #category : 'testing' }
SpellingMovableCompoundPartFinder >> isMovable: anEntry [

	^ 'FGH' anySatisfy: [ :each | anEntry hasFlag: each asInteger ]
]

{ #category : 'private' }
SpellingMovableCompoundPartFinder >> refuses: aDerivation [

	^ self isUnusable: aDerivation entry
]
