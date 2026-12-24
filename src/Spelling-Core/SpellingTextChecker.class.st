"
I find the wrong words of a text.

```smalltalk
| mistake |
mistake := (aDictionary mistakesIn: 'The quick brwon fox') first.
mistake text. """"'brwon'""""
mistake start. """"11""""
mistake suggestions. """"#('brown')""""
```

Not every word that the dictionary refuses is a mistake. A word with a digit, such as `utf8`, and a word with a capital after a small letter, such as `fileName`, are names of something. I do not report them, and no fillers such as `xxxxx`.
"
Class {
	#name : 'SpellingTextChecker',
	#superclass : 'Object',
	#instVars : [
		'dictionary',
		'cutter'
	],
	#category : 'Spelling-Core-Texts',
	#package : 'Spelling-Core',
	#tag : 'Texts'
}

{ #category : 'instance creation' }
SpellingTextChecker class >> dictionary: aDictionary [

	^ self new
		  setDictionary: aDictionary;
		  yourself
]

{ #category : 'testing' }
SpellingTextChecker >> accepts: aTextWord in: aString [
	"An abbreviation is right only with its dot, which can also be the dot of the sentence."

	| text |
	text := aTextWord text.
	(dictionary accepts: text) ifTrue: [ ^ true ].
	^ (aString at: aTextWord stop + 1 ifAbsent: [ nil ]) = $. and: [ dictionary accepts: text , '.' ]
]

{ #category : 'testing' }
SpellingTextChecker >> isNoWord: aString [
	"Answer whether aString is a name or a filler: it has a digit, or a capital after a small letter, or only one letter again and again."

	| last |
	(aString size > 2 and: [ aString allSatisfy: [ :each | each = aString first ] ]) ifTrue: [ ^ true ].
	last := $ .
	aString do: [ :each |
			(each isDigit or: [ each isUppercase and: [ last isLowercase ] ]) ifTrue: [ ^ true ].
			last := each ].
	^ false
]

{ #category : 'accessing' }
SpellingTextChecker >> maskClass [

	^ SpellingTextMask
]

{ #category : 'checking' }
SpellingTextChecker >> mistakesIn: aString [
	"Answer the wrong words of aString in their order, as a collection of SpellingMistake."

	^ (cutter wordsIn: aString)
		  reject: [ :each | (self isNoWord: each text) or: [ self accepts: each in: aString ] ]
		  thenCollect: [ :each | SpellingMistake word: each dictionary: dictionary ]
]

{ #category : 'initialization' }
SpellingTextChecker >> setDictionary: aDictionary [

	dictionary := aDictionary.
	cutter := SpellingTextCutter rules: aDictionary rules mask: self maskClass
]
