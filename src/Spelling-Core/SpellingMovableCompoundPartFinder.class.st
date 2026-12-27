"
I find the first part of a Hungarian compound word that stands before a hyphen, as `forró` in `forróvíz-tartály`. Hungarian spelling calls this the moving rule: words that are written apart, `forró víz`, come together when another word follows. The dictionary can even forbid them without the hyphen, as it does with `hidegvíz`.

The Hungarian dictionary marks the words that can stand here with the flags `F`, `G` and `H`. These letters are in no option of the affix file: Hunspell knows them, and its test `hu` shows them. A word with the flag of all places can stand here too. When a word has several entries, the first one decides.

A word with a suffix can stand here too, as `készenléti` in `készenlétihitel-megállapodás`, but only when the dictionary has no entry that is written like it. A suffix with the flag `x` or `%` also makes such a word when a prefix or a second suffix is there. So `hariáfész-` is right, where the prefix makes `hari` from the name `Hari`. These details come from experiments with the program.
"
Class {
	#name : 'SpellingMovableCompoundPartFinder',
	#superclass : 'SpellingCompoundPartFinder',
	#category : 'Spelling-Core-Checking',
	#package : 'Spelling-Core',
	#tag : 'Checking'
}

{ #category : 'private' }
SpellingMovableCompoundPartFinder >> affixedDerivationOf: aString [
	"Without a word that has the flag of all places, the first derivation decides."

	(super affixedDerivationOf: aString) ifNotNil: [ :derivation | ^ derivation ].
	self affixedDerivationsOf: aString do: [ :each | ^ (self isMovableByAffixes: each) ifTrue: [ each ] ].
	^ nil
]

{ #category : 'private' }
SpellingMovableCompoundPartFinder >> allowsInside: anAffix [
	"Before a hyphen, a suffix needs no COMPOUNDPERMITFLAG."

	^ true
]

{ #category : 'private' }
SpellingMovableCompoundPartFinder >> isForTheEnd: aSuffix [
	"Before a hyphen, a suffix with the flag of the last part can stand at the first one."

	^ false
]

{ #category : 'testing' }
SpellingMovableCompoundPartFinder >> isMovable: anEntry [
	"A word with the flag of all places is a movable one too."

	(anEntry hasFlag: rules needAffixFlag) ifTrue: [ ^ false ].
	^ (anEntry hasFlag: rules compounds anywhereFlag) or: [ 'FGH' anySatisfy: [ :each | anEntry hasFlag: each asInteger ] ]
]

{ #category : 'testing' }
SpellingMovableCompoundPartFinder >> isMovableByAffixes: aDerivation [
	"Answer whether the first suffix has the flag `x` or `%` and stands beside another affix. Hunspell knows these two letters too, whatever the options of the affix file say."

	aDerivation suffix ifNil: [ ^ false ].
	(aDerivation prefix isNil and: [ aDerivation outerSuffix isNil ]) ifTrue: [ ^ false ].
	^ 'x%' anySatisfy: [ :each | aDerivation suffix continuations includes: each asInteger ]
]

{ #category : 'finding' }
SpellingMovableCompoundPartFinder >> longestStartOf: aString [
	"A movable word can have two suffixes."

	^ (super longestStartOf: aString) + longest
]

{ #category : 'private' }
SpellingMovableCompoundPartFinder >> refuses: aDerivation [
	"A word that moves only because of its affixes can even be a forbidden one."

	^ (self isUnusable: aDerivation entry) and: [
		  (roleFlags anySatisfy: [ :flag | aDerivation hasFlag: flag ]) or: [ (self isMovableByAffixes: aDerivation) not ] ]
]

{ #category : 'private' }
SpellingMovableCompoundPartFinder >> searchPartOf: aString [
	"Only the first homonym counts as a movable word. When the dictionary does not have aString itself, a suffix needs no COMPOUNDPERMITFLAG after a word with the flag of all places."

	| entry |
	entry := words at: aString.
	entry ifNil: [ ^ (super searchPartOf: aString) ifNotNil: [ :part | part beMovable ] ].
	((self isMovable: entry) and: [ (self isUnusable: entry) not ]) ifFalse: [ ^ nil ].
	^ (SpellingCompoundPart text: aString derivation: (SpellingDerivation entry: entry))
		  beMovable;
		  yourself
]

{ #category : 'initialization' }
SpellingMovableCompoundPartFinder >> setRoleFlag: aFlag isLast: aBoolean [

	super setRoleFlag: aFlag isLast: aBoolean.
	roleFlags := roleFlags copyWithout: aFlag
]
