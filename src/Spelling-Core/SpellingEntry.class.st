"
I am one line of a dictionary: a word, its flags and its description, the optional fields such as `po:noun st:foot`.

Words written the same way are homonyms. The table of words keeps the first one, and each knows the next one, in the order of the file.
"
Class {
	#name : 'SpellingEntry',
	#superclass : 'Object',
	#instVars : [
		'word',
		'flags',
		'description',
		'next'
	],
	#category : 'Spelling-Core-Model',
	#package : 'Spelling-Core',
	#tag : 'Model'
}

{ #category : 'instance creation' }
SpellingEntry class >> word: aString flags: aFlagSet [

	^ self word: aString flags: aFlagSet description: nil
]

{ #category : 'instance creation' }
SpellingEntry class >> word: aString flags: aFlagSet description: aStringOrNil [

	^ self new
		  setWord: aString flags: aFlagSet description: aStringOrNil;
		  yourself
]

{ #category : 'comparing' }
SpellingEntry >> = anObject [

	^ self class = anObject class and: [
		  word = anObject word and: [ flags = anObject flags and: [ description = anObject description ] ] ]
]

{ #category : 'accessing' }
SpellingEntry >> description [
	"Answer my optional fields as they are in the file, or nil."

	^ description
]

{ #category : 'accessing' }
SpellingEntry >> fields [
	"Answer my optional fields, such as `po:noun`, in the order of the file."

	^ description ifNil: [ #(  ) ] ifNotNil: [ description substrings: String space , String tab ]
]

{ #category : 'accessing' }
SpellingEntry >> fieldsNamed: aString [
	"Answer the values of my optional fields of this kind, such as `st:`."

	^ self fields select: [ :each | each beginsWith: aString ] thenCollect: [ :each | each allButFirst: aString size ]
]

{ #category : 'accessing' }
SpellingEntry >> flags [

	^ flags
]

{ #category : 'testing' }
SpellingEntry >> hasFlag: aFlag [

	^ flags includes: aFlag
]

{ #category : 'comparing' }
SpellingEntry >> hash [

	^ (word hash bitXor: flags hash) bitXor: description hash
]

{ #category : 'enumerating' }
SpellingEntry >> homonymsDo: aBlock [
	"Evaluate aBlock with me and the homonyms that follow me."

	| entry |
	entry := self.
	[ entry isNil ] whileFalse: [
			aBlock value: entry.
			entry := entry next ]
]

{ #category : 'testing' }
SpellingEntry >> isForCapitals [
	"Answer whether I stand only for words in capitals."

	^ flags includes: SpellingFlagSet forCapitals
]

{ #category : 'accessing' }
SpellingEntry >> next [
	"Answer the next homonym, or nil."

	^ next
]

{ #category : 'accessing' }
SpellingEntry >> next: anEntry [

	next := anEntry
]

{ #category : 'printing' }
SpellingEntry >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: word;
		nextPut: $)
]

{ #category : 'accessing' }
SpellingEntry >> pronunciations [
	"Answer the `ph:` fields: how the word sounds, or how it is often written wrong."

	^ (self fieldsNamed: 'ph:') reject: [ :each | each isEmpty ]
]

{ #category : 'initialization' }
SpellingEntry >> setWord: aString flags: aFlagSet description: aStringOrNil [

	word := aString.
	flags := aFlagSet.
	description := aStringOrNil
]

{ #category : 'copying' }
SpellingEntry >> withWord: aString [
	"Answer an entry like me for another word, without a homonym."

	^ self class word: aString flags: flags description: description
]

{ #category : 'accessing' }
SpellingEntry >> word [

	^ word
]
