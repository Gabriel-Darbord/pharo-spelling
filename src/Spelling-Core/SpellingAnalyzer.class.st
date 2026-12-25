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
	"Answer how the dictionary explains aString. The best explanation is the first one."

	| asked |
	(checker accepts: aString) ifFalse: [ ^ #(  ) ].
	asked := (checker askedWordFor: aString) ifNil: [ ^ #(  ) ].
	^ (self analysesOfWord: asked) ifEmpty: [ self analysesOfCompound: asked ]
]

{ #category : 'private' }
SpellingAnalyzer >> analysesOfCompound: anAskedWord [

	anAskedWord formsDo: [ :form |
			| compounds |
			compounds := compoundFinder compoundsOf: (rules mirrored: form).
			compounds := compounds select: [ :parts | self allows: parts first entry for: anAskedWord as: form ].
			compounds ifNotEmpty: [ ^ compounds collect: [ :parts | self analysisWithParts: parts ] as: Array ] ].
	^ #(  )
]

{ #category : 'private' }
SpellingAnalyzer >> analysesOfWord: anAskedWord [

	^ Array streamContents: [ :stream |
			  anAskedWord formsDo: [ :form |
					  | text |
					  text := rules mirrored: form.
					  finder derivationsOf: text do: [ :derivation |
						  (self allows: derivation entry for: anAskedWord as: form) ifTrue: [
							  stream nextPut: (self analysisOf: derivation of: text) ] ] ] ]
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
