"
I check how affix files are read, and what is said about wrong lines.
"
Class {
	#name : 'SpellingAffixFileReaderTest',
	#superclass : 'SpellingTestCase',
	#category : 'Spelling-Tests-Core',
	#package : 'Spelling-Tests',
	#tag : 'Core'
}

{ #category : 'running' }
SpellingAffixFileReaderTest >> problemsIn: aString [

	^ (self read: aString) problems asArray collect: [ :each | each printString ]
]

{ #category : 'running' }
SpellingAffixFileReaderTest >> read: aString [
	"Answer a reader that went through aString."

	^ SpellingAffixFileReader new
		  read: aString utf8Encoded named: 'test.aff';
		  yourself
]

{ #category : 'running' }
SpellingAffixFileReaderTest >> suffixesIn: aString [

	^ Array streamContents: [ :suffixes | (self read: aString) rules suffixes do: [ :each | suffixes nextPut: each ] ]
]

{ #category : 'tests - affixes' }
SpellingAffixFileReaderTest >> testAliases [

	| suffix |
	suffix := (self suffixesIn: 'AF 2
AF AB
AF C
AM 1
AM is:plural
SFX S Y 1
SFX S 0 s/2 . 1') first.
	self assert: suffix continuations flags equals: { $C asInteger }.
	self assert: suffix description equals: 'is:plural'
]

{ #category : 'tests - tables' }
SpellingAffixFileReaderTest >> testBoundaryPattern [

	| pattern |
	pattern := (self read: 'CHECKCOMPOUNDPATTERN 1
CHECKCOMPOUNDPATTERN 0/X u/Y z') rules compounds patterns first.
	self assert: pattern onlyStems.
	self assert: pattern leftText equals: ''.
	self assert: pattern leftFlag equals: $X asInteger.
	self assert: pattern rightText equals: 'u'.
	self assert: pattern rightFlag equals: $Y asInteger.
	self assert: pattern replacement equals: 'z'
]

{ #category : 'tests - tables' }
SpellingAffixFileReaderTest >> testBreakReplacesDefault [

	self assert: (self read: '') rules breakPoints size equals: 3.
	self assertEmpty: (self read: 'BREAK 0') rules breakPoints.
	self
		assert: ((self read: 'BREAK 1
BREAK ^-') rules breakPoints collect: #text as: Array)
		equals: #( '-' )
]

{ #category : 'tests - problems' }
SpellingAffixFileReaderTest >> testByteOrderMark [

	self assertEmpty: (self problemsIn: (self text: '\ufeffSET UTF-8'))
]

{ #category : 'tests - problems' }
SpellingAffixFileReaderTest >> testCommentsAreNoProblem [

	self assertEmpty: (self problemsIn: '# a comment

 indented text
	and this
NAME something')
]

{ #category : 'tests - affixes' }
SpellingAffixFileReaderTest >> testComplexPrefixesTurnEverythingRound [

	| suffix |
	suffix := (self suffixesIn: 'COMPLEXPREFIXES
PFX P Y 1
PFX P a tek ab') first.
	self assert: suffix text equals: 'ket'.
	self assert: (suffix applyTo: 'cba') equals: 'cbket'.
	self assert: (suffix applyTo: 'cca') isNil
]

{ #category : 'tests - options' }
SpellingAffixFileReaderTest >> testFlagOption [

	self assert: (self read: 'FORBIDDENWORD X') rules forbiddenFlag equals: $X asInteger.
	self assert: (self read: 'COMPOUNDFLAG X') rules compounds anywhereFlag equals: $X asInteger.
	self assert: (self read: 'PSEUDOROOT X') rules needAffixFlag equals: $X asInteger
]

{ #category : 'tests - affixes' }
SpellingAffixFileReaderTest >> testFlagsAreBytes [
	"A file in UTF-8 can hold flags that are no UTF-8."

	| reader bytes |
	bytes := (self text: 'SET UTF-8
SFX S Y 1
SFX S 0 \u00e9/') utf8Encoded , #[ 203 13 ].
	reader := SpellingAffixFileReader new.
	reader read: bytes named: 'test.aff'.
	self assertEmpty: reader problems.
	reader rules suffixes do: [ :each |
			self assert: each text equals: (self text: '\u00e9').
			self assert: each continuations flags equals: #( 203 ) ]
]

{ #category : 'tests - affixes' }
SpellingAffixFileReaderTest >> testIgnoredCharacters [

	self
		assert: (self suffixesIn: 'IGNORE -
SFX S Y 1
SFX S 0 -a-b .') first text
		equals: 'ab'
]

{ #category : 'tests - options' }
SpellingAffixFileReaderTest >> testLanguageChoosesCasing [

	self assert: ((self read: 'LANG tr_TR') rules casing lowercase: 'I') equals: (self text: '\u0131').
	self assert: ((self read: 'LANG de_DE') rules casing lowercase: 'I') equals: 'i'
]

{ #category : 'tests - problems' }
SpellingAffixFileReaderTest >> testMissingValue [

	self assert: (self problemsIn: 'COMPOUNDFLAG') equals: #( 'test.aff:1: COMPOUNDFLAG has no value.' )
]

{ #category : 'tests - options' }
SpellingAffixFileReaderTest >> testNumberOption [

	self assert: (self read: 'COMPOUNDMIN 2') rules compounds minimumLength equals: 2
]

{ #category : 'tests - problems' }
SpellingAffixFileReaderTest >> testNumberWithUnderscore [
	"Pharo reads an underscore as a part of a number. In a file of Hunspell the number ends before it."

	| reader |
	#( 'COMPOUNDMIN 2_' 'COMPOUNDMIN 2_0' ) do: [ :each |
			reader := self read: each.
			self assert: reader rules compounds minimumLength equals: 2.
			self assertEmpty: reader problems ].
	reader := self read: 'AF 1_
AF A
SFX S Y 1_
SFX S 0 s/1_ .'.
	self assertEmpty: reader problems.
	reader rules suffixes do: [ :each | self assert: each continuations flags equals: { $A asInteger } ].
	self assert: (self problemsIn: 'COMPOUNDMIN _2') equals: #( 'test.aff:1: COMPOUNDMIN needs a number.' )
]

{ #category : 'tests - problems' }
SpellingAffixFileReaderTest >> testOptionGivenTwice [

	| reader |
	reader := self read: 'COMPOUNDMIN 2
COMPOUNDMIN 4'.
	self assert: reader rules compounds minimumLength equals: 2.
	self assert: reader problems first lineNumber equals: 2
]

{ #category : 'tests - options' }
SpellingAffixFileReaderTest >> testPlaceOfSettingsDoesNotMatter [

	self
		assert: (self read: 'FORBIDDENWORD 12
FLAG num') rules forbiddenFlag
		equals: 12
]

{ #category : 'tests - tables' }
SpellingAffixFileReaderTest >> testRelatedTexts [

	self
		assert: (self read: (self text: 'SET UTF-8
MAP 1
MAP \u00df(ss)s')) rules suggestions relatedTexts first
		equals: {
				(self text: '\u00df').
				'ss'.
				's' }
]

{ #category : 'tests - tables' }
SpellingAffixFileReaderTest >> testReplacement [

	| replacement |
	replacement := (self read: 'REP 1
REP ^alot$ a_lot') rules suggestions replacements first.
	self assert: replacement text equals: 'alot'.
	self assert: replacement replacement equals: 'a lot'.
	self assert: replacement atStart.
	self assert: replacement atEnd
]

{ #category : 'tests - problems' }
SpellingAffixFileReaderTest >> testShortAffixLine [

	self
		assert: (self problemsIn: 'SFX A Y 1
SFX A 0') first
		equals: 'test.aff:2: This line of SFX is too short.'
]

{ #category : 'tests - affixes' }
SpellingAffixFileReaderTest >> testSuffix [

	| suffix |
	suffix := (self suffixesIn: 'SFX B Y 1
SFX B y ied/CD y is:past po:verb') first.
	self assert: suffix flag equals: $B asInteger.
	self assert: suffix stripped equals: 'y'.
	self assert: suffix text equals: 'ied'.
	self assert: (suffix continuations includes: $D asInteger).
	self assert: suffix description equals: 'is:past po:verb'.
	self assert: suffix crossesOver
]

{ #category : 'tests - options' }
SpellingAffixFileReaderTest >> testSwitchOption [

	self assert: (self read: 'CHECKSHARPS') rules checksSharpS.
	self deny: (self read: '') rules checksSharpS.
	self deny: (self read: 'NOSPLITSUGS') rules suggestions splitsWords
]

{ #category : 'tests - options' }
SpellingAffixFileReaderTest >> testSyllables [

	| compounds |
	compounds := (self read: 'COMPOUNDSYLLABLE 6 aeo
SYLLABLENUM kg') rules compounds.
	self assert: compounds maximumSyllables equals: 6.
	self assert: compounds vowels equals: 'aeo'.
	self assert: (compounds syllableFlags includes: $k asInteger)
]

{ #category : 'tests - problems' }
SpellingAffixFileReaderTest >> testTableWithTooFewLines [

	| reader |
	reader := self read: 'TRY a
SFX A Y 3
SFX A 0 s .'.
	self assert: (reader problems collect: #lineNumber as: Array) equals: #( 2 ).
	self denyEmpty: (self suffixesIn: 'SFX A Y 3
SFX A 0 s .')
]

{ #category : 'tests - problems' }
SpellingAffixFileReaderTest >> testTableWithTooManyLines [

	| reader |
	reader := self read: 'REP 1
REP a b
REP c d'.
	self assert: reader rules suggestions replacements size equals: 1.
	self assert: (reader problems collect: #lineNumber as: Array) equals: #( 3 )
]

{ #category : 'tests - problems' }
SpellingAffixFileReaderTest >> testTextInWrongEncoding [

	| reader |
	reader := SpellingAffixFileReader new.
	reader
		read: 'SET UTF-8
TRY ' utf8Encoded , #[ 233 13 ]
		named: 'test.aff'.
	self assert: reader rules suggestions triedCharacters equals: (self text: '\u00e9').
	self assert: reader problems first lineNumber equals: 2
]

{ #category : 'tests - options' }
SpellingAffixFileReaderTest >> testTextOption [

	self
		assert: (self read: (self text: 'SET UTF-8
TRY a\u00e9\u043e')) rules suggestions triedCharacters
		equals: (self text: 'a\u00e9\u043e')
]

{ #category : 'tests - problems' }
SpellingAffixFileReaderTest >> testUnknownEncodingStopsReading [

	self
		should: [
				self read: '# text
SET UTF-9' ]
		raise: SpellingFormatError
		whoseDescriptionIncludes: 'test.aff:2: The encoding UTF-9 is not known.'
		description: 'names the file and the line'
]

{ #category : 'tests - problems' }
SpellingAffixFileReaderTest >> testUnknownOption [

	self
		assert: (self problemsIn: '
COMPOUNDFLAGS X')
		equals: #( 'test.aff:2: The option COMPOUNDFLAGS is not known.' )
]

{ #category : 'tests - problems' }
SpellingAffixFileReaderTest >> testWrongNumber [

	self assert: (self problemsIn: 'COMPOUNDMIN two') equals: #( 'test.aff:1: COMPOUNDMIN needs a number.' )
]

{ #category : 'tests - problems' }
SpellingAffixFileReaderTest >> testWrongRelatedTexts [

	self
		assert: (self problemsIn: 'MAP 1
MAP a(')
		equals: #( 'test.aff:2: A parenthesis in MAP does not close.' ).
	self
		assert: (self problemsIn: 'MAP 1
MAP a()o')
		equals: #( 'test.aff:2: A group in MAP is empty.' )
]

{ #category : 'tests - affixes' }
SpellingAffixFileReaderTest >> testZeroStandsForNothing [

	| suffix |
	suffix := (self suffixesIn: 'SFX B N 1
SFX B 0 0/C') first.
	self assertEmpty: suffix stripped.
	self assertEmpty: suffix text.
	self deny: suffix crossesOver.
	self assert: (suffix continuations includes: $C asInteger)
]
