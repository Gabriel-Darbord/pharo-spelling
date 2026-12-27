"
I check a comment or a string of Pharo code. The words of the image are right too, also as `Pharo's` and `UUIDs`, and names with a prefix, such as `RBSequence`, are left out.
"
Class {
	#name : 'SpellingPharoTextChecker',
	#superclass : 'SpellingTextChecker',
	#instVars : [
		'vocabulary',
		'nameCutter'
	],
	#category : 'Spelling-Pharo',
	#package : 'Spelling-Pharo'
}

{ #category : 'instance creation' }
SpellingPharoTextChecker class >> dictionary: aDictionary vocabulary: aVocabulary [

	^ (self dictionary: aDictionary)
		  vocabulary: aVocabulary;
		  yourself
]

{ #category : 'testing' }
SpellingPharoTextChecker >> accepts: aTextWord in: aString [

	^ (super accepts: aTextWord in: aString) or: [ self isKnown: aTextWord text ]
]

{ #category : 'testing' }
SpellingPharoTextChecker >> hasPrefix: aString [
	"Answer whether aString is a name such as `RBSequence`. `THe` is a mistake, so one capital is not enough."

	| parts |
	parts := nameCutter wordsIn: aString.
	^ parts size > 1 and: [ parts first text size > 1 and: [ parts second start = (parts first stop + 1) ] ]
]

{ #category : 'initialization' }
SpellingPharoTextChecker >> initialize [

	super initialize.
	nameCutter := SpellingNameCutter new
]

{ #category : 'testing' }
SpellingPharoTextChecker >> isKnown: aString [
	"Answer whether aString is a word of the image, also with an ending: `Pharo's`, `UUIDs`."

	(vocabulary includes: aString) ifTrue: [ ^ true ].
	(aString endsWith: '''s') ifTrue: [ ^ self isKnown: (aString allButLast: 2) ].
	^ (self isPluralOfCapitals: aString) and: [
		  (vocabulary includes: aString allButLast) or: [ dictionary accepts: aString allButLast ] ]
]

{ #category : 'testing' }
SpellingPharoTextChecker >> isNoWord: aString [

	^ (super isNoWord: aString) or: [ self hasPrefix: aString ]
]

{ #category : 'testing' }
SpellingPharoTextChecker >> isPluralOfCapitals: aString [

	^ aString size > 2 and: [ aString last = $s and: [ aString allButLast allSatisfy: [ :each | each isUppercase ] ] ]
]

{ #category : 'accessing' }
SpellingPharoTextChecker >> maskClass [

	^ SpellingPharoTextMask
]

{ #category : 'initialization' }
SpellingPharoTextChecker >> vocabulary: aVocabulary [

	vocabulary := aVocabulary
]
