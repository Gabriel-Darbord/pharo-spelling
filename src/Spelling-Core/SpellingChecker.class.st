"
I answer whether a word is right. I convert the word, take off the dots at its end, try the forms that its letter case allows, and at last cut it at the break points.

- hyphenCompoundFinder: finds the compound words that are only right before a hyphen. It finds some only in Hungarian, see SpellingMovableCompoundPartFinder.
"
Class {
	#name : 'SpellingChecker',
	#superclass : 'Object',
	#instVars : [
		'rules',
		'words',
		'finder',
		'compoundFinder',
		'simpleSuggester',
		'hyphenCompoundFinder'
	],
	#category : 'Spelling-Core-Checking',
	#package : 'Spelling-Core',
	#tag : 'Checking'
}

{ #category : 'accessing' }
SpellingChecker class >> maximumDepth [
	"Answer how often a word can be cut into parts, and the parts again. A word with more break points is refused before."

	^ 10
]

{ #category : 'instance creation' }
SpellingChecker class >> rules: aRules words: aWordTable [

	^ self new
		  setRules: aRules words: aWordTable;
		  yourself
]

{ #category : 'private' }
SpellingChecker >> accepts: aString [
	"Answer whether aString is a right word."

	^ self accepts: aString depth: 0
]

{ #category : 'private' }
SpellingChecker >> accepts: aString before: aText depth: anInteger [
	"Answer whether aString is right before aText, where a word was cut. In Hungarian, it can also be a word that is written with a hyphen at its end."

	^ (self accepts: aString depth: anInteger) or: [
			  rules isHungarian and: [
				  aText = '-' and: [
					  (self askedWordFor: aString , aText) ifNil: [ false ] ifNotNil: [ :asked | (self verdictOn: asked) = true ] ] ] ]
]

{ #category : 'private' }
SpellingChecker >> accepts: aString cutAt: aBreakPoint depth: anInteger [

	| text index size |
	text := aBreakPoint text.
	size := text size.
	aString size > size ifFalse: [ ^ false ].
	aBreakPoint atStart ifTrue: [ ^ (aString beginsWith: text) and: [ self accepts: (aString allButFirst: size) depth: anInteger ] ].
	aBreakPoint atEnd ifTrue: [ ^ (aString endsWith: text) and: [ self accepts: (aString allButLast: size) depth: anInteger ] ].
	index := aString indexOfSubCollection: text.
	2 timesRepeat: [
			(index < 2 or: [ index + size > aString size ]) ifTrue: [ ^ false ].
			((self accepts: (aString allButFirst: index + size - 1) depth: anInteger) and: [
				 self accepts: (aString first: index - 1) before: text depth: anInteger ]) ifTrue: [ ^ true ].
			index := aString indexOfSubCollection: text startingAt: index + 1 ].
	^ false
]

{ #category : 'private' }
SpellingChecker >> accepts: aString depth: anInteger [
	"Answer whether aString, a word or a part of one, is right."

	| asked |
	asked := (self askedWordFor: aString) ifNil: [ ^ true ].
	(self isNumber: asked word) ifTrue: [ ^ true ].
	(self verdictOn: asked) ifNotNil: [ :verdict | ^ verdict ].
	^ self acceptsPartsOf: asked normalized depth: anInteger + 1
]

{ #category : 'private' }
SpellingChecker >> acceptsPartsOf: aString depth: anInteger [
	"Answer whether aString is right when it is cut at the break points. Conversions can make a part longer than the word it comes from, so the depth has a limit."

	anInteger > self class maximumDepth ifTrue: [ ^ false ].
	(self hasTooManyBreaks: aString) ifTrue: [ ^ false ].
	^ rules breakPoints anySatisfy: [ :each | self accepts: aString cutAt: each depth: anInteger ]
]

{ #category : 'private' }
SpellingChecker >> allowsCaseOf: anAskedWord withParts: parts [
	"Answer whether anAskedWord has the capital that the last part of a compound word can ask for."

	^ anAskedWord kind ~= #small or: [ (parts last entry hasFlag: rules compounds forceUppercaseFlag) not ]
]

{ #category : 'accessing' }
SpellingChecker >> askedWordFor: aString [
	"Answer aString after the input conversions, without the ignored characters and without the dots at its end. Answer nil when nothing is left."

	| converted form |
	converted := rules withoutIgnoredCharacters: (rules inputConversions convert: aString).
	form := self withoutLastDots: converted.
	form ifEmpty: [ ^ nil ].
	^ SpellingAskedWord word: form isDotted: form size < converted size rules: rules
]

{ #category : 'initialization' }
SpellingChecker >> compoundFinderBeforeHyphen: aBoolean [

	^ rules compounds allowCompounds
		  ifTrue: [ SpellingCompoundFinder rules: rules words: words isBeforeHyphen: aBoolean ]
		  ifFalse: [ SpellingNoCompoundFinder new ]
]

{ #category : 'private' }
SpellingChecker >> compoundOf: aString [
	"Answer the parts that aString is made of, or nil."

	^ (compoundFinder compoundOf: aString) ifNil: [
		  (aString size > 1 and: [ aString last = $- ]) ifTrue: [ hyphenCompoundFinder compoundOf: aString allButLast ] ]
]

{ #category : 'private' }
SpellingChecker >> hasForbiddenPart: aString [
	"Answer whether aString is forbidden, or a part of it between two break points."

	(self isForbiddenWord: aString) ifTrue: [ ^ true ].
	^ rules breakPoints anySatisfy: [ :each |
		  (each atStart or: [ each atEnd ]) not and: [ (aString splitOn: each text) anySatisfy: [ :part | self isForbiddenWord: part ] ] ]
]

{ #category : 'private' }
SpellingChecker >> hasTooManyBreaks: aString [
	"Hunspell gives up at ten break points in a word."

	| count |
	count := 0.
	rules breakPoints do: [ :each |
		(each atStart or: [ each atEnd ]) ifFalse: [ count := count + (aString allRangesOfSubstring: each text) size ] ].
	^ count >= 10
]

{ #category : 'testing' }
SpellingChecker >> isDigit: aCharacter [
	"The digits of Arabic and of Persian count, those of other scripts do not."

	| code |
	code := aCharacter asInteger.
	^ (code between: 48 and: 57) or: [ (code between: 16r660 and: 16r669) or: [ code between: 16r6F0 and: 16r6F9 ] ]
]

{ #category : 'private' }
SpellingChecker >> isForbidden: aString [
	"Answer whether the dictionary forbids aString. Only the first of its homonyms can do it."

	^ (words at: aString) isNotNil and: [ (words at: aString) hasFlag: rules forbiddenFlag ]
]

{ #category : 'private' }
SpellingChecker >> isForbiddenWord: aString [
	"Answer whether the dictionary forbids aString in one of its letter cases."

	^ (self askedWordFor: aString) ifNil: [ false ] ifNotNil: [ :asked | (self verdictOn: asked) = false ]
]

{ #category : 'private' }
SpellingChecker >> isMistake: aString parts: parts [
	"Answer whether aString, a compound of three words or more, is rather a simple word with one mistake of typing. Such long compounds are often made up by chance. A number such as `112-es` is not looked at."

	| list |
	parts size < 3 ifTrue: [ ^ false ].
	('-0123456789' includes: aString first) ifTrue: [ ^ false ].
	list := SpellingSuggestionList new.
	simpleSuggester copy suggestFor: aString into: list.
	^ list isNotEmpty
]

{ #category : 'testing' }
SpellingChecker >> isNumber: aString [
	"Answer whether aString is made of digits, with single dots, commas or hyphens between them."

	| afterDigit |
	afterDigit := false.
	aString do: [ :each |
			(self isDigit: each)
				ifTrue: [ afterDigit := true ]
				ifFalse: [
						(afterDigit and: [ '.,-' includes: each ]) ifFalse: [ ^ false ].
						afterDigit := false ] ].
	^ afterDigit
]

{ #category : 'checking' }
SpellingChecker >> rightFormOf: aString [
	"Answer the form in which aString is right, or nil when it is wrong. The program of Hunspell also takes a typographic apostrophe for the simple one, in every language. Here a forbidden word stays wrong."

	| apostrophe simple |
	(self accepts: aString) ifTrue: [ ^ aString ].
	apostrophe := Character value: 16r2019.
	(aString includes: apostrophe) ifFalse: [ ^ nil ].
	simple := aString copyReplaceAll: apostrophe asString with: ''''.
	^ ((self accepts: simple) and: [ (self hasForbiddenPart: aString) not ]) ifTrue: [ simple ]
]

{ #category : 'initialization' }
SpellingChecker >> setRules: aRules words: aWordTable [

	rules := aRules.
	words := aWordTable.
	finder := SpellingDerivationFinder rules: rules words: words.
	compoundFinder := self compoundFinderBeforeHyphen: false.
	hyphenCompoundFinder := rules isHungarian
		                        ifTrue: [ self compoundFinderBeforeHyphen: true ]
		                        ifFalse: [ SpellingNoCompoundFinder new ].
	simpleSuggester := SpellingTypingSuggester rules: rules judge: (SpellingWordJudge rules: rules words: words)
]

{ #category : 'private' }
SpellingChecker >> verdictOn: anAskedWord [
	"Answer true when anAskedWord is right, false when it is forbidden, and nil when nothing says so. Its parts are not looked at. A forbidden form decides, but not for a word such as `OpenOffice`: `openOffice` can still make it right. When the dictionary has the word in small letters and refuses its letter case, no other form is tried."

	| last |
	anAskedWord formsDo: [ :form |
			(self verdictOn: form for: anAskedWord ifRefused: [ (anAskedWord isInSmallLetters: form) ifTrue: [ ^ last ] ]) ifNotNil: [
					:verdict |
					(verdict or: [ anAskedWord isMixedCapitalized not ]) ifTrue: [ ^ verdict ].
					last := verdict ] ].
	^ last
]

{ #category : 'private' }
SpellingChecker >> verdictOn: aForm for: anAskedWord ifRefused: aBlock [
	"The first derivation decides. A word that nothing else explains can be a compound word. Evaluate aBlock when the dictionary has aForm, but not for the letter case of anAskedWord."

	| form |
	form := rules mirrored: aForm.
	(self isForbidden: form) ifTrue: [ ^ false ].
	finder derivationsOf: form do: [ :derivation |
			| entry |
			entry := derivation entry.
			(derivation isAffixed and: [ entry hasFlag: rules forbiddenFlag ]) ifTrue: [ ^ false ].
			(entry hasFlag: rules compounds onlyInsideFlag) ifTrue: [ ^ nil ].
			(rules refusesUseOf: entry) ifTrue: [ ^ false ].
			(anAskedWord allows: entry as: aForm) ifTrue: [ ^ true ].
			entry isForCapitals ifFalse: [
					aBlock value.
					^ nil ] ].
	(self compoundOf: form) ifNotNil: [ :parts |
			(rules refusesUseOf: parts first entry) ifTrue: [ ^ false ].
			(anAskedWord allows: parts first entry as: aForm) ifFalse: [
					aBlock value.
					^ nil ].
			((self allowsCaseOf: anAskedWord withParts: parts) and: [ (self isMistake: form parts: parts) not ]) ifTrue: [ ^ true ] ].
	^ nil
]

{ #category : 'private' }
SpellingChecker >> withoutLastDots: aString [

	| size |
	size := aString size.
	[ size > 0 and: [ (aString at: size) = $. ] ] whileTrue: [ size := size - 1 ].
	^ size = aString size
		  ifTrue: [ aString ]
		  ifFalse: [ aString first: size ]
]
