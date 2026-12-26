"
I find the first part of a Hungarian compound word before a hyphen, as `forró` in `forróvíz-tartály`. Hungarian spelling calls this the moving rule: words that are written apart, `forró víz`, come together when another word follows. The Hungarian dictionary marks the words that can stand here with the flags `F`, `G` and `H`. These letters are in no option of the affix file: Hunspell knows them, and its test `hu` shows them. When a word has several entries, the first one decides.

A word with a suffix can stand here too, as `készenléti` in `készenlétihitel-megállapodás`, but only when the dictionary has no entry that is written like it. These details come from experiments with the program.
"
Class {
	#name : 'SpellingMovableCompoundPartFinder',
	#superclass : 'SpellingCompoundPartFinder',
	#instVars : [
		'ordinaryFinder'
	],
	#category : 'Spelling-Core-Checking',
	#package : 'Spelling-Core',
	#tag : 'Checking'
}

{ #category : 'private' }
SpellingMovableCompoundPartFinder >> allowsInside: anAffix [
	"Before a hyphen, a suffix needs no COMPOUNDPERMITFLAG."

	^ true
]

{ #category : 'testing' }
SpellingMovableCompoundPartFinder >> isMovable: anEntry [
	"A word with the flag of all places is a movable one too."

	(anEntry hasFlag: rules needAffixFlag) ifTrue: [ ^ false ].
	^ (anEntry hasFlag: rules compounds anywhereFlag) or: [ 'FGH' anySatisfy: [ :each | anEntry hasFlag: each asInteger ] ]
]

{ #category : 'private' }
SpellingMovableCompoundPartFinder >> refuses: aDerivation [

	^ self isUnusable: aDerivation entry
]

{ #category : 'private' }
SpellingMovableCompoundPartFinder >> searchPartOf: aString [
	"Only the first homonym counts as a movable word. When the dictionary does not have aString itself, a suffix needs no COMPOUNDPERMITFLAG after a word with the flag of all places."

	| entry |
	entry := words at: aString.
	entry ifNil: [ ^ (super searchPartOf: aString) ifNil: [ ordinaryFinder partOf: aString ] ifNotNil: [ :part | part beMovable ] ].
	(self isMovable: entry) ifFalse: [ ^ ordinaryFinder partOf: aString ].
	^ (self isUnusable: entry) ifFalse: [
			  (SpellingCompoundPart text: aString derivation: (SpellingDerivation entry: entry))
				  beMovable;
				  yourself ]
]

{ #category : 'initialization' }
SpellingMovableCompoundPartFinder >> setRoleFlag: aFlag isLast: aBoolean [

	super setRoleFlag: aFlag isLast: aBoolean.
	roleFlags := roleFlags copyWithout: aFlag.
	ordinaryFinder := (SpellingCompoundPartFinder rules: rules words: words)
		                  setRoleFlag: aFlag isLast: aBoolean;
		                  yourself
]
