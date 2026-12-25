"
I say how the dictionary explains a word: from which entry it comes, with which affixes, and what the optional fields of the files say about them. A word can have several analyses: `drinks` is a form of the verb and the plural of the noun.

```smalltalk
(aDictionary analysesOf: 'drinkables') first description
	""'st:drink po:verb ds:able is:plural'""
(aDictionary analysesOf: 'drinkables') first stem
	""'drinkable'""
```

The fields are those of the manual of Hunspell. `st:` is the stem, `po:` the part of speech, `ds:` a derivational suffix, `is:` an inflectional suffix, `ts:` a terminal suffix, `dp:`, `ip:` and `sp:` are prefixes, and `pa:` is a part of a compound word. An affix without any field has `fl:` with its flag.

- parts: the parts of a compound word, or the only part of another word;
- rules: the rules of the dictionary;
- notation: how the dictionary writes a flag.
"
Class {
	#name : 'SpellingAnalysis',
	#superclass : 'Object',
	#instVars : [
		'parts',
		'rules',
		'notation'
	],
	#category : 'Spelling-Core-Analysing',
	#package : 'Spelling-Core',
	#tag : 'Analysing'
}

{ #category : 'instance creation' }
SpellingAnalysis class >> parts: aCollection rules: aRules notation: aFlagNotation [

	^ self new
		  setParts: aCollection rules: aRules notation: aFlagNotation;
		  yourself
]

{ #category : 'accessing' }
SpellingAnalysis >> derivation [
	"Answer how the word comes from an entry. Of a compound word, only the last part counts."

	^ parts last derivation
]

{ #category : 'comparing' }
SpellingAnalysis >> derivationalFields [
	"Answer the fields of the derivational suffixes in my stem."

	^ self inflection select: [ :each | each beginsWith: 'ds:' ]
]

{ #category : 'accessing' }
SpellingAnalysis >> description [
	"Answer my fields with a space between them."

	^ String space join: self fields
]

{ #category : 'accessing' }
SpellingAnalysis >> entry [

	^ self derivation entry
]

{ #category : 'accessing' }
SpellingAnalysis >> fields [
	"Answer the optional fields of the entries and of the affixes, in the order of the word."

	self isCompound ifFalse: [ ^ self fieldsOf: self derivation ].
	^ parts flatCollect: [ :each | { ('pa:' , (self shown: each text)) } , (self partFieldsOf: each) ] as: Array
]

{ #category : 'private' }
SpellingAnalysis >> fieldsOf: aDerivation [

	| stemFields suffixFields |
	suffixFields := aDerivation suffixes flatCollect: [ :each | self fieldsOfAffix: each ].
	rules readsBackwards ifTrue: [ ^ self mirroredFieldsOf: aDerivation ].
	stemFields := self stemFieldsOf: aDerivation entry.
	aDerivation prefix ifNil: [ ^ stemFields , suffixFields ].
	aDerivation suffix ifNotNil: [ ^ (self fieldsOfAffix: aDerivation prefix) , stemFields , suffixFields ].
	^ (self fieldsOfLonePrefix: aDerivation prefix) , stemFields
	  , (aDerivation entry fields ifEmpty: [ { (self flagFieldOf: aDerivation prefix) } ] ifNotEmpty: [ #(  ) ])
]

{ #category : 'private' }
SpellingAnalysis >> fieldsOfAffix: anAffix [

	^ anAffix fieldsIn: notation
]

{ #category : 'private' }
SpellingAnalysis >> fieldsOfLonePrefix: aPrefix [
	"Of a prefix without fields and without a suffix after it, Hunspell shows the text."

	^ aPrefix fields ifEmpty: [ { aPrefix text } ]
]

{ #category : 'private' }
SpellingAnalysis >> flagFieldOf: anAffix [

	^ 'fl:' , (notation textOf: anAffix flag)
]

{ #category : 'comparing' }
SpellingAnalysis >> inflection [
	"Answer what makes the word another form than its stem: the fields of the affixes, and those of the entry that tell about a form. A surface prefix belongs to the stem. A terminal suffix (`ts:`) goes away when another suffix follows."

	| derivation prefixFields fields |
	derivation := self derivation.
	prefixFields := (derivation prefix isNil or: [ self surfacePrefix isNotEmpty ])
		                ifTrue: [ #(  ) ]
		                ifFalse: [ self fieldsOfAffix: derivation prefix ].
	fields := (derivation entry fields select: [ :each | #( 'ds:' 'is:' 'ts:' ) anySatisfy: [ :kind | each beginsWith: kind ] ])
	          , (derivation suffixes flatCollect: [ :each | self fieldsOfAffix: each ]).
	^ prefixFields , (fields withIndexSelect: [ :each :index | index = fields size or: [ (each beginsWith: 'ts:') not ] ])
]

{ #category : 'testing' }
SpellingAnalysis >> isCompound [

	^ parts size > 1
]

{ #category : 'private' }
SpellingAnalysis >> isDerivational: aCollection [

	^ aCollection anySatisfy: [ :each | each beginsWith: 'ds:' ]
]

{ #category : 'private' }
SpellingAnalysis >> mirroredFieldsOf: aDerivation [
	"In a mirror, the prefixes of the word are my suffixes. Without one, the stem follows its fields."

	| entry before after |
	entry := aDerivation entry.
	before := aDerivation suffixes reversed flatCollect: [ :each | self fieldsOfAffix: each ].
	after := aDerivation prefix ifNil: [ #(  ) ] ifNotNil: [ :prefix | self fieldsOfAffix: prefix ].
	^ before , (before isEmpty
		   ifTrue: [ entry fields , (self stemFieldIn: entry) ]
		   ifFalse: [ self stemFieldsOf: entry ]) , after
]

{ #category : 'private' }
SpellingAnalysis >> partFieldsOf: aPart [
	"Hunspell says nothing about a first part with affixes, nor about a last part without affixes and fields."

	| isLast derivation |
	isLast := aPart == parts last.
	derivation := aPart derivation.
	(derivation isAffixed and: [ isLast not ]) ifTrue: [ ^ #(  ) ].
	(isLast and: [ derivation isAffixed not and: [ derivation entry fields isEmpty ] ]) ifTrue: [ ^ #(  ) ].
	^ self fieldsOf: derivation
]

{ #category : 'accessing' }
SpellingAnalysis >> parts [
	"Answer the parts of a compound word, as a collection of SpellingCompoundPart. Another word is its only part."

	^ parts
]

{ #category : 'printing' }
SpellingAnalysis >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: self description;
		nextPut: $)
]

{ #category : 'initialization' }
SpellingAnalysis >> setParts: aCollection rules: aRules notation: aFlagNotation [

	parts := aCollection.
	rules := aRules.
	notation := aFlagNotation
]

{ #category : 'private' }
SpellingAnalysis >> shown: aString [
	"Answer aString, a text of the dictionary, as people write it."

	^ rules outputConversions convert: (rules mirrored: aString)
]

{ #category : 'accessing' }
SpellingAnalysis >> stem [
	"Answer the word without its inflectional suffixes and prefixes. A derivational suffix (`ds:`) and a surface prefix (`sp:`) stay. A compound word keeps its first parts. When the last part says nothing about itself, Hunspell takes a part before it for the last one, and so do I."

	| index |
	self isCompound ifFalse: [ ^ self stemOf: self derivation ].
	index := parts size.
	[ index > 1 and: [ (self partFieldsOf: (parts at: index)) isEmpty ] ] whileTrue: [ index := index - 1 ].
	^ (self textBefore: index) , (self stemOf: (parts at: index) derivation)
]

{ #category : 'private' }
SpellingAnalysis >> stemFieldIn: anEntry [
	"Answer the word of anEntry as its stem, unless it has a field `st:`."

	^ (anEntry fieldsNamed: 'st:') ifEmpty: [ { ('st:' , (self shown: anEntry word)) } ] ifNotEmpty: [ #(  ) ]
]

{ #category : 'private' }
SpellingAnalysis >> stemFieldsOf: anEntry [

	^ (self stemFieldIn: anEntry) , anEntry fields
]

{ #category : 'private' }
SpellingAnalysis >> stemOf: aDerivation [

	^ (self surfacePrefixOf: aDerivation) , (self stemWithoutPrefixOf: aDerivation)
]

{ #category : 'private' }
SpellingAnalysis >> stemWithoutPrefixOf: aDerivation [
	"The suffixes up to the last derivational one belong to the stem. The entry of a derived word, such as `ably st:able ds:ly`, is its own stem."

	| entry last |
	entry := aDerivation entry.
	last := aDerivation suffixes findLast: [ :each | self isDerivational: each fields ].
	last = 0 ifFalse: [
			^ self shown:
				  ((aDerivation suffixes first: last) inject: entry word into: [ :text :suffix | (suffix applyTo: text) ifNil: [ text ] ]) ].
	(self isDerivational: entry fields) ifTrue: [ ^ self shown: entry word ].
	^ (entry fieldsNamed: 'st:') ifEmpty: [ self shown: entry word ] ifNotEmpty: [ :stems | stems first ]
]

{ #category : 'comparing' }
SpellingAnalysis >> surfacePrefix [
	"Answer the prefix that belongs to the stem, by the field `sp:`."

	^ self surfacePrefixOf: self derivation
]

{ #category : 'private' }
SpellingAnalysis >> surfacePrefixOf: aDerivation [

	aDerivation prefix ifNil: [ ^ '' ].
	^ (aDerivation prefix fields detect: [ :each | each beginsWith: 'sp:' ] ifNone: [ ^ '' ]) allButFirst: 3
]

{ #category : 'private' }
SpellingAnalysis >> textBefore: anInteger [

	^ String streamContents: [ :stream | (parts first: anInteger - 1) do: [ :each | stream nextPutAll: (self shown: each text) ] ]
]

{ #category : 'accessing' }
SpellingAnalysis >> textBeforeLastPart [
	"Answer the first parts of a compound word, and nothing for another word."

	^ self textBefore: parts size
]

{ #category : 'accessing' }
SpellingAnalysis >> textOfLastPart [
	"Answer the last part of a compound word, and the whole text of another word."

	^ self shown: parts last text
]
