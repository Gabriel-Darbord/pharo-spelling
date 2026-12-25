"
I am a word and its place in a text: the characters from `start` to `stop`.
"
Class {
	#name : 'SpellingTextWord',
	#superclass : 'Object',
	#instVars : [
		'text',
		'start'
	],
	#category : 'Spelling-Core-Texts',
	#package : 'Spelling-Core',
	#tag : 'Texts'
}

{ #category : 'instance creation' }
SpellingTextWord class >> text: aString start: anInteger [

	^ self new
		  setText: aString start: anInteger;
		  yourself
]

{ #category : 'printing' }
SpellingTextWord >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: text;
		nextPutAll: ' at ';
		print: start;
		nextPut: $)
]

{ #category : 'initialization' }
SpellingTextWord >> setText: aString start: anInteger [

	text := aString.
	start := anInteger
]

{ #category : 'accessing' }
SpellingTextWord >> start [
	"Answer the place of my first character."

	^ start
]

{ #category : 'accessing' }
SpellingTextWord >> stop [
	"Answer the place of my last character."

	^ start + text size - 1
]

{ #category : 'accessing' }
SpellingTextWord >> text [

	^ text
]
