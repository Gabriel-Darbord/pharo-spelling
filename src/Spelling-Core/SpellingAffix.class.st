"
I am one rule of an affix class, a line such as `SFX D y ied [^aeiou]y`: it removes `y` from a word that ends as the condition says, and adds `ied`.

- flag: the affix class I belong to;
- stripped: what is removed from the word;
- text: what is added to it;
- condition: the SpellingCondition the word meets before the change;
- continuations: the flags of the form I make, which allow a second affix or give it a property;
- crossesOver: whether I combine with an affix of the other side;
- description: my optional fields, such as `is:plural`;
- strippingAll: whether I may remove the whole word (FULLSTRIP).

My subclasses know the side of the word they work on. `stemOf:` undoes me: it answers the word I was added to, or nil.
"
Class {
	#name : 'SpellingAffix',
	#superclass : 'Object',
	#instVars : [
		'flag',
		'stripped',
		'text',
		'condition',
		'continuations',
		'crossesOver',
		'description',
		'strippingAll'
	],
	#category : 'Spelling-Core-Model',
	#package : 'Spelling-Core',
	#tag : 'Model'
}

{ #category : 'testing' }
SpellingAffix >> accepts: aWord [
	"Answer whether aWord fulfils my condition and ends or starts with what I remove."

	^ self subclassResponsibility
]

{ #category : 'private' }
SpellingAffix >> addTo: aWord [

	^ self subclassResponsibility
]

{ #category : 'adding' }
SpellingAffix >> addToRules: aRules [

	self subclassResponsibility
]

{ #category : 'testing' }
SpellingAffix >> allows: aFlag [
	"Answer whether the forms I make have this flag."

	^ continuations includes: aFlag
]

{ #category : 'applying' }
SpellingAffix >> applyTo: aWord [
	"Answer aWord with me added to it, or nil when aWord does not take me."

	(self accepts: aWord) ifFalse: [ ^ nil ].
	(aWord size = stripped size and: [ strippingAll not ]) ifTrue: [ ^ nil ].
	^ self addTo: aWord
]

{ #category : 'accessing' }
SpellingAffix >> condition [

	^ condition
]

{ #category : 'accessing' }
SpellingAffix >> condition: aCondition [

	condition := aCondition
]

{ #category : 'accessing' }
SpellingAffix >> continuations [

	^ continuations
]

{ #category : 'accessing' }
SpellingAffix >> continuations: aFlagSet [

	continuations := aFlagSet
]

{ #category : 'testing' }
SpellingAffix >> crossesOver [

	^ crossesOver
]

{ #category : 'accessing' }
SpellingAffix >> crossesOver: aBoolean [

	crossesOver := aBoolean
]

{ #category : 'accessing' }
SpellingAffix >> description [
	"Answer my optional fields as they are in the file, or nil."

	^ description
]

{ #category : 'accessing' }
SpellingAffix >> description: aStringOrNil [

	description := aStringOrNil
]

{ #category : 'accessing' }
SpellingAffix >> fields [
	"Answer my optional fields, such as `is:plural`, in the order of the file."

	^ description ifNil: [ #(  ) ] ifNotNil: [ description substrings: String space , String tab ]
]

{ #category : 'accessing' }
SpellingAffix >> fieldsIn: aFlagNotation [
	"Answer my optional fields. Without one, my flag stands for them, as `fl:X`."

	^ self fields ifEmpty: [ { ('fl:' , (aFlagNotation textOf: self flag)) } ]
]

{ #category : 'accessing' }
SpellingAffix >> flag [

	^ flag
]

{ #category : 'accessing' }
SpellingAffix >> flag: anInteger [

	flag := anInteger
]

{ #category : 'initialization' }
SpellingAffix >> initialize [

	super initialize.
	stripped := ''.
	text := ''.
	condition := SpellingCondition from: '.'.
	continuations := SpellingFlagSet empty.
	crossesOver := false.
	strippingAll := false
]

{ #category : 'printing' }
SpellingAffix >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: text;
		nextPut: $)
]

{ #category : 'private' }
SpellingAffix >> replaceMineIn: aWord [
	"Answer aWord with what I remove in place of what I add."

	^ self subclassResponsibility
]

{ #category : 'applying' }
SpellingAffix >> stemOf: aWord [
	"Answer the word that gives aWord when I am added to it, or nil when no word does. The text of aWord on my side is known to be mine."

	| stem |
	(aWord size = text size and: [ strippingAll not ]) ifTrue: [ ^ nil ].
	stem := self replaceMineIn: aWord.
	^ (self accepts: stem) ifTrue: [ stem ]
]

{ #category : 'accessing' }
SpellingAffix >> stripped [

	^ stripped
]

{ #category : 'accessing' }
SpellingAffix >> stripped: aString [

	stripped := aString
]

{ #category : 'testing' }
SpellingAffix >> strippingAll [

	^ strippingAll
]

{ #category : 'accessing' }
SpellingAffix >> strippingAll: aBoolean [

	strippingAll := aBoolean
]

{ #category : 'accessing' }
SpellingAffix >> text [

	^ text
]

{ #category : 'accessing' }
SpellingAffix >> text: aString [

	text := aString
]
