"
I compare the answers of a dictionary with those of the program hunspell for the same words, and I count how often they agree.

	| words answers |
	words := #( 'dog' 'dgo' ).
	answers := (SpellingHunspellProgram file: '/usr/bin/hunspell') answersFor: words with: 'en_US.aff'.
	(SpellingComparison with: (SpellingDictionary fromFile: 'en_US.aff'))
		compareAll: words with: answers;
		report

Slots:
- asked, wrong: how many words I compared, and how many of them both refuse.
- sameFirst, sameFive, sameAll: for how many of the refused words the first suggestion, the first five or all of them are the same, in the same order.
- verdicts: the words that only one of the two accepts.
- differences: for each refused word with other suggestions, an association from the word to a pair: the suggestions of the program and those of the dictionary.
"
Class {
	#name : 'SpellingComparison',
	#superclass : 'Object',
	#instVars : [
		'dictionary',
		'asked',
		'wrong',
		'sameFirst',
		'sameFive',
		'sameAll',
		'verdicts',
		'differences'
	],
	#category : 'Spelling-Conformance',
	#package : 'Spelling-Conformance'
}

{ #category : 'instance creation' }
SpellingComparison class >> with: aSpellingDictionary [

	^ self new
		  setDictionary: aSpellingDictionary;
		  yourself
]

{ #category : 'comparing' }
SpellingComparison >> compare: aWord with: anAnswer [
	"anAnswer is a pair, as SpellingHunspellProgram answers it: whether aWord is right, and its suggestions."

	asked := asked + 1.
	(dictionary accepts: aWord) = anAnswer key ifFalse: [
		verdicts add: aWord.
		^ self ].
	anAnswer key ifFalse: [ self compareSuggestionsFor: aWord with: (self withoutDots: anAnswer value after: aWord) ]
]

{ #category : 'comparing' }
SpellingComparison >> compareAll: words with: answers [

	words with: answers do: [ :word :answer | self compare: word with: answer ]
]

{ #category : 'comparing' }
SpellingComparison >> compareSuggestionsFor: aWord with: aCollection [

	| suggestions |
	wrong := wrong + 1.
	suggestions := dictionary suggestionsFor: aWord.
	(self is: suggestions like: aCollection upTo: 1) ifTrue: [ sameFirst := sameFirst + 1 ].
	(self is: suggestions like: aCollection upTo: 5) ifTrue: [ sameFive := sameFive + 1 ].
	(self is: suggestions like: aCollection upTo: SpellingSuggestionList maximumSize)
		ifTrue: [ sameAll := sameAll + 1 ]
		ifFalse: [
				differences add: aWord -> {
						aCollection.
						suggestions } ]
]

{ #category : 'accessing' }
SpellingComparison >> differences [

	^ differences
]

{ #category : 'initialization' }
SpellingComparison >> initialize [

	super initialize.
	asked := wrong := sameFirst := sameFive := sameAll := 0.
	verdicts := OrderedCollection new.
	differences := OrderedCollection new
]

{ #category : 'comparing' }
SpellingComparison >> is: aCollection like: anotherCollection upTo: aSize [

	^ (aCollection first: (aCollection size min: aSize)) asArray
	  = (anotherCollection first: (anotherCollection size min: aSize)) asArray
]

{ #category : 'reporting' }
SpellingComparison >> kindOf: theirs against: ours [

	| onlyTheirs onlyOurs |
	onlyTheirs := theirs asSet difference: ours.
	onlyOurs := ours asSet difference: theirs.
	(onlyTheirs isEmpty and: [ onlyOurs isEmpty ]) ifTrue: [ ^ 'the same words in another order' ].
	onlyTheirs ifEmpty: [ ^ 'words that only the library suggests' ].
	onlyOurs ifEmpty: [ ^ 'words that only the program suggests' ].
	^ 'other words on both sides'
]

{ #category : 'reporting' }
SpellingComparison >> kinds [
	"Answer how many differences there are of each kind."

	^ differences collect: [ :each | self kindOf: each value first against: each value second ] as: Bag
]

{ #category : 'reporting' }
SpellingComparison >> report [

	^ String streamContents: [ :stream | self reportOn: stream ]
]

{ #category : 'reporting' }
SpellingComparison >> reportOn: aStream [

	aStream
		print: asked;
		<< ' words, ';
		print: verdicts size;
		<< ' with another verdict';
		cr;
		print: wrong;
		<< ' refused by both: same first suggestion ';
		print: sameFirst;
		<< ', same first five ';
		print: sameFive;
		<< ', all the same ';
		print: sameAll;
		cr.
	self kinds asSet asSortedCollection do: [ :kind |
			aStream
				print: (self kinds occurrencesOf: kind);
				space;
				<< kind;
				cr ]
]

{ #category : 'initialization' }
SpellingComparison >> setDictionary: aSpellingDictionary [

	dictionary := aSpellingDictionary
]

{ #category : 'accessing' }
SpellingComparison >> verdicts [

	^ verdicts
]

{ #category : 'comparing' }
SpellingComparison >> withoutDots: aCollection after: aWord [
	"The command line of the program writes the last dot of a word after each suggestion. Its library does not."

	(aWord endsWith: '.') ifFalse: [ ^ aCollection ].
	^ aCollection collect: [ :each | (each endsWith: '.') ifTrue: [ each allButLast ] ifFalse: [ each ] ]
]
