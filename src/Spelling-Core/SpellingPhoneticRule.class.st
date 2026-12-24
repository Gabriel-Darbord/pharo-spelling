"
I am a line of `PHONE`: a text, and how it sounds.
"
Class {
	#name : 'SpellingPhoneticRule',
	#superclass : 'Object',
	#instVars : [
		'text',
		'replacement'
	],
	#category : 'Spelling-Core-Model',
	#package : 'Spelling-Core',
	#tag : 'Model'
}

{ #category : 'accessing' }
SpellingPhoneticRule >> replacement [

	^ replacement
]

{ #category : 'accessing' }
SpellingPhoneticRule >> replacement: anObject [

	replacement := anObject
]

{ #category : 'accessing' }
SpellingPhoneticRule >> text [

	^ text
]

{ #category : 'accessing' }
SpellingPhoneticRule >> text: anObject [

	text := anObject
]
