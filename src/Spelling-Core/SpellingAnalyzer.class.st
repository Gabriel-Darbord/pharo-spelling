"
I answer the analyses of a right word, see SpellingAnalysis. A wrong word has none, and neither has a word that is only right in parts, such as `well-known` when the dictionary holds `well` and `known`.

A word is explained as a compound word only when the dictionary has no other explanation.
"
Class {
	#name : 'SpellingAnalyzer',
	#superclass : 'Object',
	#instVars : [
		'rules',
		'checker',
		'finder',
		'compoundFinder',
		'notation'
	],
	#category : 'Spelling-Core-Analysing',
	#package : 'Spelling-Core',
	#tag : 'Analysing'
}

{ #category : 'instance creation' }
SpellingAnalyzer class >> rules: aRules words: aWordTable checker: aChecker notation: aFlagNotation [

	^ self new
		  setRules: aRules
		  words: aWordTable
		  checker: aChecker
		  notation: aFlagNotation;
		  yourself
]

{ #category : 'private' }
SpellingAnalyzer >> allows: anEntry for: anAskedWord as: aForm [

	^ (anEntry hasFlag: rules forbiddenFlag) not and: [ anAskedWord allows: anEntry as: aForm ]
]

{ #category : 'analysing' }
SpellingAnalyzer >> analysesOf: aString [
	"Answer how the dictionary explains aString. The best explanation is the first one. The word in another letter case can be a compound word when the one as it is written is not, or the other way round."

	| right asked |
	right := (checker rightFormOf: aString) ifNil: [ ^ #(  ) ].
	asked := (checker askedWordFor: right) ifNil: [ ^ #(  ) ].
	^ Array streamContents: [ :stream |
			  asked formsDo: [ :form |
					  | text analyses |
					  text := rules mirrored: form.
					  analyses := self analysesOfWord: text for: asked as: form.
					  stream nextPutAll: (analyses ifEmpty: [ self analysesOfCompound: text for: asked as: form ]) ] ]
]

{ #category : 'private' }
SpellingAnalyzer >> analysesOfCompound: aString for: anAskedWord as: aForm [

	^ (compoundFinder compoundsOf: aString)
		  select: [ :parts | self allows: parts first entry for: anAskedWord as: aForm ]
		  thenCollect: [ :parts | self analysisWithParts: parts ]
]

{ #category : 'private' }
SpellingAnalyzer >> analysesOfWord: aString for: anAskedWord as: aForm [

	^ Array streamContents: [ :stream |
			  finder derivationsOf: aString do: [ :derivation |
					  (self allows: derivation entry for: anAskedWord as: aForm) ifTrue: [ stream nextPut: (self analysisOf: derivation of: aString) ] ] ]
]

{ #category : 'analysing' }
SpellingAnalyzer >> analysisOf: aDerivation of: aString [
	"Answer the analysis of aString, a text of the dictionary, when it comes from aDerivation."

	^ self analysisWithParts: { (SpellingCompoundPart text: aString derivation: aDerivation) }
]

{ #category : 'private' }
SpellingAnalyzer >> analysisWithParts: aCollection [

	^ SpellingAnalysis parts: aCollection rules: rules notation: notation
]

{ #category : 'accessing' }
SpellingAnalyzer >> notation [

	^ notation
]

{ #category : 'initialization' }
SpellingAnalyzer >> setRules: aRules words: aWordTable checker: aChecker notation: aFlagNotation [

	rules := aRules.
	checker := aChecker.
	notation := aFlagNotation.
	finder := SpellingDerivationFinder rules: rules words: aWordTable.
	compoundFinder := rules compounds allowCompounds
		                  ifTrue: [ SpellingCompoundEnumerator rules: rules words: aWordTable ]
		                  ifFalse: [ SpellingNoCompoundFinder new ]
]
