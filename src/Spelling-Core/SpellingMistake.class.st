"
I am a wrong word in a text. I look for suggestions only when somebody asks me, because this takes much longer than to check a word.
"
Class {
	#name : 'SpellingMistake',
	#superclass : 'SpellingTextWord',
	#instVars : [
		'dictionary'
	],
	#category : 'Spelling-Core-Texts',
	#package : 'Spelling-Core',
	#tag : 'Texts'
}

{ #category : 'instance creation' }
SpellingMistake class >> word: aTextWord dictionary: aDictionary [

	^ (self text: aTextWord text start: aTextWord start)
		  dictionary: aDictionary;
		  yourself
]

{ #category : 'initialization' }
SpellingMistake >> dictionary: aDictionary [

	dictionary := aDictionary
]

{ #category : 'accessing' }
SpellingMistake >> suggestions [

	^ dictionary suggestionsFor: text
]
