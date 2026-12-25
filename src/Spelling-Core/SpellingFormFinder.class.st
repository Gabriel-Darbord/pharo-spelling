"
I make the forms of an entry: its word with every affix that its flags allow, and with a second suffix where the first one allows it.

I try each affix of a flag, and then ask a SpellingDerivationFinder whether the form comes from the entry in this way. So the forms I make are just those that the dictionary accepts.

- prefixes, suffixes: the affixes by their flag.
"
Class {
	#name : 'SpellingFormFinder',
	#superclass : 'Object',
	#instVars : [
		'finder',
		'prefixes',
		'suffixes'
	],
	#category : 'Spelling-Core-Analysing',
	#package : 'Spelling-Core',
	#tag : 'Analysing'
}

{ #category : 'instance creation' }
SpellingFormFinder class >> rules: aRules words: aWordTable [

	^ self new
		  setRules: aRules words: aWordTable;
		  yourself
]

{ #category : 'initialization' }
SpellingFormFinder >> byFlag: anAffixTree [

	| affixes |
	affixes := Dictionary new.
	anAffixTree do: [ :each | (affixes at: each flag ifAbsentPut: [ OrderedCollection new ]) add: each ].
	^ affixes
]

{ #category : 'private' }
SpellingFormFinder >> form: aString of: anEntry prefix: aPrefix suffixes: aCollection do: aBlock [

	| derivation |
	derivation := SpellingDerivation
		              entry: anEntry
		              prefix: aPrefix
		              suffix: (aCollection at: 1 ifAbsent: [ nil ])
		              outerSuffix: (aCollection at: 2 ifAbsent: [ nil ]).
	(finder allowsDerivation: derivation) ifTrue: [ aBlock value: aString value: derivation ]
]

{ #category : 'finding' }
SpellingFormFinder >> formsOf: anEntry do: aBlock [
	"Evaluate aBlock with the text of each form of anEntry, as the dictionary keeps it, and with its derivation."

	self
		formsOf: anEntry
		suffixes: #(  )
		text: anEntry word
		do: aBlock.
	self
		in: suffixes
		askedBy: anEntry flags
		to: anEntry word
		do: [ :suffix :text |
				self
					formsOf: anEntry
					suffixes: { suffix }
					text: text
					do: aBlock.
				self
					in: suffixes
					askedBy: suffix continuations
					to: text
					do: [ :outer :longer |
							self
								formsOf: anEntry
								suffixes: {
										suffix.
										outer }
								text: longer
								do: aBlock ] ]
]

{ #category : 'private' }
SpellingFormFinder >> formsOf: anEntry suffixes: aCollection text: aString do: aBlock [
	"Evaluate aBlock with this form when it is one, and with it after each prefix. The entry or a suffix can ask for the prefix, and a prefix can ask for a suffix."

	| askers |
	self
		form: aString
		of: anEntry
		prefix: nil
		suffixes: aCollection
		do: aBlock.
	askers := { anEntry flags } , (aCollection collect: [ :each | each continuations ]).
	(askers flatCollect: [ :each | each flags ] as: Set) do: [ :flag |
			self
				in: prefixes
				withFlag: flag
				to: aString
				do: [ :prefix :text |
						self
							form: text
							of: anEntry
							prefix: prefix
							suffixes: aCollection
							do: aBlock.
						aCollection ifEmpty: [ self formsOf: anEntry suffixesAskedBy: prefix do: aBlock ] ] ]
]

{ #category : 'private' }
SpellingFormFinder >> formsOf: anEntry suffixesAskedBy: aPrefix do: aBlock [
	"Evaluate aBlock with the forms that have aPrefix and a suffix for which only aPrefix asks."

	self
		in: suffixes
		askedBy: aPrefix continuations
		to: anEntry word
		do: [ :suffix :text |
				(anEntry hasFlag: suffix flag) ifFalse: [
						(aPrefix applyTo: text) ifNotNil: [ :form |
								self
									form: form
									of: anEntry
									prefix: aPrefix
									suffixes: { suffix }
									do: aBlock ] ] ]
]

{ #category : 'private' }
SpellingFormFinder >> in: affixes askedBy: aFlagSet to: aString do: aBlock [

	aFlagSet flags do: [ :flag |
			self
				in: affixes
				withFlag: flag
				to: aString
				do: aBlock ]
]

{ #category : 'private' }
SpellingFormFinder >> in: affixes withFlag: aFlag to: aString do: aBlock [
	"Evaluate aBlock with each affix of aFlag that aString takes, and with the text it makes."

	(affixes at: aFlag ifAbsent: [ ^ self ]) do: [ :affix |
		(affix applyTo: aString) ifNotNil: [ :text | aBlock value: affix value: text ] ]
]

{ #category : 'initialization' }
SpellingFormFinder >> only: aCondition of: affixes [

	^ (affixes collect: [ :each | each select: aCondition ]) select: [ :each | each isNotEmpty ]
]

{ #category : 'initialization' }
SpellingFormFinder >> postCopyWithAffixes: aCondition [

	prefixes := self only: aCondition of: prefixes.
	suffixes := self only: aCondition of: suffixes
]

{ #category : 'copying' }
SpellingFormFinder >> selectAffixes: aCondition [
	"Answer a finder that makes forms with only the affixes for which aCondition answers true. A word can have millions of forms, so this is much faster than to make all and to choose then."

	^ self copy
		  postCopyWithAffixes: aCondition;
		  yourself
]

{ #category : 'initialization' }
SpellingFormFinder >> setRules: aRules words: aWordTable [

	finder := SpellingDerivationFinder rules: aRules words: aWordTable.
	prefixes := self byFlag: aRules prefixes.
	suffixes := self byFlag: aRules suffixes
]
