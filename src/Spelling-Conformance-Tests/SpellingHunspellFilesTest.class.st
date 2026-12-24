"
I compare the library with the test files of Hunspell, and I name each line that differs with its reason.

The files are not in this repository. The script `scripts/fetch-hunspell-tests.sh` gets them. I look for them in the folder that the environment variable `HUNSPELL_TESTS` names, and then in `external/hunspell/tests`. Without the files, my tests are skipped.
"
Class {
	#name : 'SpellingHunspellFilesTest',
	#superclass : 'TestCase',
	#instVars : [
		'files'
	],
	#category : 'Spelling-Conformance-Tests',
	#package : 'Spelling-Conformance-Tests'
}

{ #category : 'running' }
SpellingHunspellFilesTest >> folder [

	^ (self folderName ifEmpty: [ 'external/hunspell/tests' ]) asFileReference
]

{ #category : 'running' }
SpellingHunspellFilesTest >> folderName [
	"Answer the name that the environment gives, or an empty string."

	^ OSEnvironment current at: 'HUNSPELL_TESTS' ifAbsent: [ '' ]
]

{ #category : 'running' }
SpellingHunspellFilesTest >> setUp [
	"A folder that somebody named and that does not exist is a mistake, so the tests fail then."

	super setUp.
	(self folderName isEmpty and: [ self folder exists not ]) ifTrue: [ self skip: 'The test files of Hunspell are not here.' ].
	self assert: self folder exists.
	files := SpellingHunspellFiles in: self folder
]

{ #category : 'tests' }
SpellingHunspellFilesTest >> testAnalyses [

	self assertEmpty: files analysisDifferences.
	self assert: files lineCount equals: 235
]

{ #category : 'tests' }
SpellingHunspellFilesTest >> testRoots [

	self assertEmpty: files rootDifferences.
	self assert: files lineCount equals: 1
]

{ #category : 'tests' }
SpellingHunspellFilesTest >> testSuggestions [
	"Two files differ, each in two lines.

	- timelimit: Hunspell stops after some time and suggests nothing. The manual names no such limit, and we find the word.
	- utf8_nonbmp: Hunspell takes a letter outside of the Basic Multilingual Plane for two letters. For us it is one, because the manual says that the lines of an affix file hold characters: `replacing each letter in turn with each character listed in TRY`."

	self
		assert: (files suggestionDifferences collect: [ :each | each copyUpTo: $: ] as: Array)
		equals: #( 'timelimit.sug' 'timelimit.sug' 'utf8_nonbmp.sug' 'utf8_nonbmp.sug' ).
	self assert: files lineCount equals: 174
]

{ #category : 'tests' }
SpellingHunspellFilesTest >> testWords [

	self assertEmpty: files wordDifferences.
	self assert: files lineCount equals: 1472
]
