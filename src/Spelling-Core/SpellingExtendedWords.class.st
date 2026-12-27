"
I am the words of a dictionary together with those that a person adds or forbids. For a word that is in both, only what the person says counts.

- dictionaryWords: the trie of the dictionary. It never changes.
- personalTable: the words of the person.
- personalWords: the trie of these words. It is made again after each change, which is fast because they are few.
"
Class {
	#name : 'SpellingExtendedWords',
	#superclass : 'Object',
	#instVars : [
		'rules',
		'dictionaryWords',
		'personalTable',
		'personalWords'
	],
	#category : 'Spelling-Core-Model',
	#package : 'Spelling-Core',
	#tag : 'Model'
}

{ #category : 'instance creation' }
SpellingExtendedWords class >> rules: aRules words: aWordTrie [

	^ self new
		  setRules: aRules words: aWordTrie;
		  yourself
]

{ #category : 'adding' }
SpellingExtendedWords >> add: aString flags: aCollection [
	"Add an entry for each set of flags. The word is right from now on, also when it was forbidden before."

	| entries |
	entries := OrderedCollection new.
	(self at: aString) ifNotNil: [ :first |
			first homonymsDo: [ :each |
				((each hasFlag: rules forbiddenFlag) or: [ each isForCapitals ]) ifFalse: [ entries add: (each withWord: aString) ] ] ].
	aCollection do: [ :flags | entries add: (SpellingEntry word: aString flags: flags) ].
	self remove: aString.
	entries removeDuplicates do: [ :each | personalTable add: each by: rules ]
]

{ #category : 'accessing' }
SpellingExtendedWords >> at: aString [
	"Answer the first entry of this word, or nil when there is none."

	^ (self personalWords at: aString) ifNil: [ dictionaryWords at: aString ]
]

{ #category : 'enumerating' }
SpellingExtendedWords >> do: aBlock [
	"Evaluate aBlock with every entry. Homonyms follow each other."

	dictionaryWords do: [ :each | (self personalWords at: each word) ifNil: [ aBlock value: each ] ].
	self personalWords do: aBlock
]

{ #category : 'adding' }
SpellingExtendedWords >> forbid: aString [

	rules forbiddenFlag ifNil: [ rules forbiddenFlag: SpellingFlagSet forbidden ].
	self remove: aString.
	personalTable add: (SpellingEntry word: aString flags: (SpellingFlagSet withAll: { rules forbiddenFlag }))
]

{ #category : 'initialization' }
SpellingExtendedWords >> initialize [

	super initialize.
	personalTable := SpellingWordTable new
]

{ #category : 'private' }
SpellingExtendedWords >> personalWords [

	^ personalWords ifNil: [ personalWords := SpellingWordTrie on: personalTable ]
]

{ #category : 'removing' }
SpellingExtendedWords >> remove: aString [
	"Take back what a person said about this word. The dictionary decides again. An entry that stands for its capitals goes away too."

	| casing capitalized |
	casing := rules casing.
	capitalized := casing capitalized: (casing lowercase: aString).
	(personalTable at: capitalized) ifNotNil: [ :entry | entry isForCapitals ifTrue: [ personalTable remove: capitalized ] ].
	personalTable remove: aString.
	personalWords := nil
]

{ #category : 'initialization' }
SpellingExtendedWords >> setRules: aRules words: aWordTrie [

	rules := aRules.
	dictionaryWords := aWordTrie
]

{ #category : 'accessing' }
SpellingExtendedWords >> size [

	| size |
	size := dictionaryWords size.
	personalTable firstEntries do: [ :each | (dictionaryWords at: each word) ifNil: [ size := size + 1 ] ].
	^ size
]

{ #category : 'accessing' }
SpellingExtendedWords >> startSizeOf: aString [
	"Answer how many letters at the start of aString are also the start of a word of mine."

	^ (dictionaryWords startSizeOf: aString) max: (self personalWords startSizeOf: aString)
]
