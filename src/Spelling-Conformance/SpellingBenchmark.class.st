"
I measure how long a dictionary takes to load, how much memory it holds, and how many words it checks in a second.

```smalltalk
(SpellingBenchmark file: 'en_US.aff' words: #( 'word' 'wrod' )) report
```

Each time is the best of three runs, because other programs of the machine can only make a run slower. The numbers of the page `docs/speed.md` come from me.
"
Class {
	#name : 'SpellingBenchmark',
	#superclass : 'Object',
	#instVars : [
		'file',
		'words',
		'dictionary'
	],
	#category : 'Spelling-Conformance',
	#package : 'Spelling-Conformance'
}

{ #category : 'instance creation' }
SpellingBenchmark class >> file: anAffixFile words: aCollection [

	^ self new
		  setFile: anAffixFile asFileReference words: aCollection;
		  yourself
]

{ #category : 'measuring' }
SpellingBenchmark >> bestOf: aBlock [
	"Answer the shortest time of three runs, in milliseconds. The garbage of other work is collected first."

	^ ((1 to: 3) collect: [ :run |
			   Smalltalk garbageCollect.
			   aBlock timeToRun asMilliSeconds ]) min
]

{ #category : 'private' }
SpellingBenchmark >> isOfImage: anObject [

	^ anObject class isImmediateClass or: [
		  anObject isClass or: [ anObject isSymbol or: [ { nil. true. false } includes: anObject ] ] ]
]

{ #category : 'measuring' }
SpellingBenchmark >> loadingTime [

	^ self bestOf: [ dictionary := SpellingDictionary fromFile: file ]
]

{ #category : 'measuring' }
SpellingBenchmark >> memory [
	"Answer the bytes of all objects that only the dictionary needs. Classes and symbols belong to the image."

	| seen waiting total |
	seen := IdentitySet new.
	waiting := OrderedCollection with: dictionary.
	total := 0.
	[ waiting isEmpty ] whileFalse: [
			| object |
			object := waiting removeLast.
			((self isOfImage: object) or: [ seen includes: object ]) ifFalse: [
					seen add: object.
					total := total + object sizeInMemory.
					self partsOf: object do: [ :each | waiting add: each ] ] ].
	^ total
]

{ #category : 'private' }
SpellingBenchmark >> partsOf: anObject do: aBlock [

	anObject class isPointers ifFalse: [ ^ self ].
	1 to: anObject class instSize do: [ :index | aBlock value: (anObject instVarAt: index) ].
	1 to: anObject basicSize do: [ :index | aBlock value: (anObject basicAt: index) ]
]

{ #category : 'reporting' }
SpellingBenchmark >> report [

	^ '{1}: loaded in {2} ms, {3} kB, {4} words a second' format: {
			  file basename.
			  self loadingTime.
			  (self memory / 1000) rounded.
			  self speed }
]

{ #category : 'initialization' }
SpellingBenchmark >> setFile: aFileReference words: aCollection [

	file := aFileReference.
	words := aCollection
]

{ #category : 'measuring' }
SpellingBenchmark >> speed [
	"Answer how many words are checked in a second."

	| time |
	time := self bestOf: [ words do: [ :each | dictionary accepts: each ] ].
	^ (words size * 1000 / (time max: 1)) rounded
]
