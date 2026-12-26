"
I read an affix file (`.aff`) into `SpellingRules`, as the manual hunspell(5) describes it.

I go through the file twice. The first time I read the settings that change how the other lines are read, such as `FLAG`, so that their place in the file does not matter. The second time I read the other options. The class side holds the options and the message that reads each of them.

An option such as `REP` is a table: a first line with the number of lines, and then these lines. I keep how many are still to come for each table.
"
Class {
	#name : 'SpellingAffixFileReader',
	#superclass : 'SpellingReader',
	#instVars : [
		'tables',
		'settings',
		'options',
		'tableOptions'
	],
	#category : 'Spelling-Core-Reading',
	#package : 'Spelling-Core',
	#tag : 'Reading'
}

{ #category : 'accessing' }
SpellingAffixFileReader class >> aliasOptions [
	"Answer the tables that shorten other lines, and that must be known before them."

	^ #( 'AF' 'AM' )
]

{ #category : 'accessing' }
SpellingAffixFileReader class >> compoundOptions [

	^ #( 'COMPOUNDMIN' #( compounds numberIn: minimumLength: ) 'COMPOUNDWORDMAX' #( compounds numberIn: maximumWords: )
	     'COMPOUNDFLAG' #( compounds flagIn: anywhereFlag: ) 'COMPOUNDBEGIN' #( compounds flagIn: beginFlag: )
	     'COMPOUNDMIDDLE' #( compounds flagIn: middleFlag: ) 'COMPOUNDEND' #( compounds flagIn: endFlag: )
	     'ONLYINCOMPOUND' #( compounds flagIn: onlyInsideFlag: ) 'COMPOUNDPERMITFLAG' #( compounds flagIn: permitFlag: )
	     'COMPOUNDFORBIDFLAG' #( compounds flagIn: forbidFlag: ) 'COMPOUNDROOT' #( compounds flagIn: rootFlag: )
	     'FORCEUCASE' #( compounds flagIn: forceUppercaseFlag: ) 'COMPOUNDMORESUFFIXES' #( compounds switchIn: allowsMoreSuffixes: )
	     'CHECKCOMPOUNDDUP' #( compounds switchIn: refusesDuplicates: ) 'CHECKCOMPOUNDREP' #( compounds switchIn: refusesReplacements: )
	     'CHECKCOMPOUNDCASE' #( compounds switchIn: refusesUppercase: ) 'CHECKCOMPOUNDTRIPLE' #( compounds switchIn: refusesTriples: )
	     'SIMPLIFIEDTRIPLE' #( compounds switchIn: simplifiesTriples: ) 'SYLLABLENUM' #( compounds flagSetIn: syllableFlags: )
	     'COMPOUNDSYLLABLE' #( yourself syllablesIn: setSyllables: ) )
]

{ #category : 'accessing' }
SpellingAffixFileReader class >> options [
	"Answer the options that give one value: the object that keeps it, the message that reads it from the fields of the line, and the message that sets it."

	^ Dictionary newFromPairs: self ruleOptions , self compoundOptions , self suggestionOptions
]

{ #category : 'accessing' }
SpellingAffixFileReader class >> remarks [
	"Answer the words that dictionaries write for people, or for older programs. They mean nothing here."

	^ #( 'SET' 'NAME' 'HOME' 'VERSION' 'LEMMA_PRESENT' 'COMPOUNDFIRST' 'COMPOUNDLAST' 'ONLYROOT' 'GENERATE' 'HU_KOTOHANGZO'
	     'ACCENT' )
]

{ #category : 'accessing' }
SpellingAffixFileReader class >> ruleOptions [

	^ #( 'WORDCHARS' #( rules textIn: wordCharacters: ) 'CHECKSHARPS' #( rules switchIn: checksSharpS: )
	     'FORBIDWARN' #( rules switchIn: refusesWarned: ) 'CIRCUMFIX' #( rules flagIn: circumfixFlag: )
	     'FORBIDDENWORD' #( rules flagIn: forbiddenFlag: ) 'KEEPCASE' #( rules flagIn: keepCaseFlag: )
	     'NEEDAFFIX' #( rules flagIn: needAffixFlag: ) 'PSEUDOROOT' #( rules flagIn: needAffixFlag: )
	     'NOSUGGEST' #( rules flagIn: noSuggestFlag: ) 'SUBSTANDARD' #( rules flagIn: substandardFlag: )
	     'WARN' #( rules flagIn: warnFlag: ) )
]

{ #category : 'accessing' }
SpellingAffixFileReader class >> settings [
	"Answer the options that change how other lines are read, each with the message that reads its fields."

	^ Dictionary newFromPairs:
		  #( 'FLAG' #readNotation: 'LANG' #readLanguage: 'IGNORE' #readIgnored: 'COMPLEXPREFIXES' #readBackwards: 'FULLSTRIP'
		     #readFullStrip: )
]

{ #category : 'accessing' }
SpellingAffixFileReader class >> suggestionOptions [

	^ #( 'KEY' #( suggestions textIn: keyboard: ) 'TRY' #( suggestions textIn: triedCharacters: )
	     'MAXCPDSUGS' #( suggestions numberIn: maximumCompounds: ) 'MAXNGRAMSUGS' #( suggestions numberIn: maximumSimilarWords: )
	     'MAXDIFF' #( suggestions numberIn: maximumDifference: ) 'ONLYMAXDIFF' #( suggestions switchIn: onlyMaximumDifference: )
	     'NOSPLITSUGS' #( suggestions refusalIn: splitsWords: ) 'SUGSWITHDOTS' #( suggestions switchIn: keepsDots: ) )
]

{ #category : 'accessing' }
SpellingAffixFileReader class >> tableOptions [
	"Answer the options that are tables, each with the message that reads the fields of one of its lines."

	^ Dictionary newFromPairs:
		  #( 'REP' #addReplacement: 'MAP' #addRelatedTexts: 'PHONE' #addPhoneticRule: 'BREAK' #addBreakPoint: 'COMPOUNDRULE'
		     #addSequence: 'CHECKCOMPOUNDPATTERN' #addPattern: 'ICONV' #addInputConversion: 'OCONV'
		     #addOutputConversion: )
]

{ #category : 'affixes' }
SpellingAffixFileReader >> addAffix: anArray in: aTable [

	| affix index |
	index := anArray fourth indexOf: $/ ifAbsent: [ anArray fourth size + 1 ].
	affix := anArray first = 'PFX' = format readsBackwards
		         ifTrue: [ SpellingSuffix new ]
		         ifFalse: [ SpellingPrefix new ].
	affix
		flag: (format flagIn: anArray second);
		stripped: (self affixTextIn: anArray third);
		text: (self affixTextIn: (anArray fourth first: index - 1));
		continuations: (format flagsIn: (self textIn: anArray fourth after: index));
		condition: (self conditionIn: (anArray at: 5 ifAbsent: [ '.' ]));
		description: (format descriptionIn: (' ' join: (anArray allButFirst: (5 min: anArray size))));
		crossesOver: aTable crossesOver;
		strippingAll: rules strippingAll;
		addToRules: rules
]

{ #category : 'settings' }
SpellingAffixFileReader >> addAlias: anArray [

	anArray first = 'AF' ifTrue: [
		format flagAliases add: (SpellingFlagSet withAll: (format notation flagsIn: (anArray at: 2 ifAbsent: [ '' ]))). ^ self ].
	format descriptionAliases add: (format encoding decode: (' ' join: anArray allButFirst))
]

{ #category : 'tables' }
SpellingAffixFileReader >> addBreakPoint: anArray [

	(self textIn: anArray) ifNotNil: [ :text | rules breakPoints add: (SpellingBreakPoint from: text) ]
]

{ #category : 'tables' }
SpellingAffixFileReader >> addInputConversion: anArray [

	self pairIn: anArray do: [ :text :replacement | rules inputConversions add: text as: replacement ]
]

{ #category : 'tables' }
SpellingAffixFileReader >> addOutputConversion: anArray [

	self pairIn: anArray do: [ :text :replacement | rules outputConversions add: text as: replacement ]
]

{ #category : 'tables' }
SpellingAffixFileReader >> addPattern: anArray [

	| left right |
	anArray size < 3 ifTrue: [ ^ SpellingFormatWarning signal: 'CHECKCOMPOUNDPATTERN needs two texts.' ].
	left := self textAndFlagIn: anArray second.
	right := self textAndFlagIn: anArray third.
	self compounds patterns add: (SpellingBoundaryPattern new
			 onlyStems: left first = '0';
			 leftText: (self affixTextIn: left first);
			 leftFlag: left second;
			 rightText: (format textIn: right first);
			 rightFlag: right second;
			 replacement: ((anArray at: 4 ifAbsent: [ nil ]) ifNotNil: [ :text | format textIn: text ]);
			 yourself)
]

{ #category : 'tables' }
SpellingAffixFileReader >> addPhoneticRule: anArray [

	self pairIn: anArray do: [ :text :sound | self suggestions phonetics add: (SpellingPhoneticRule from: text to: sound) ]
]

{ #category : 'tables' }
SpellingAffixFileReader >> addRelatedTexts: anArray [
	"The texts are single characters, or groups between parentheses."

	| line start |
	line := (self textIn: anArray) ifNil: [ ^ self ].
	start := 1.
	self suggestions relatedTexts add: (Array streamContents: [ :texts |
				 [ start <= line size ] whileTrue: [
						 | text |
						 text := self relatedTextIn: line at: start.
						 texts nextPut: (text ifNil: [ (line at: start) asString ]).
						 start := start + (text ifNil: [ 1 ] ifNotNil: [ text size + 2 ]) ] ])
]

{ #category : 'tables' }
SpellingAffixFileReader >> addReplacement: anArray [

	self
		pairIn: anArray
		do: [ :text :replacement | self suggestions replacements add: (SpellingReplacement from: text to: replacement) ]
]

{ #category : 'tables' }
SpellingAffixFileReader >> addSequence: anArray [

	(self fieldIn: anArray) ifNotNil: [ :text | self compounds sequences add: (SpellingCompoundSequence from: text in: format notation) ]
]

{ #category : 'affixes' }
SpellingAffixFileReader >> affixTextIn: aString [

	^ aString = '0'
		  ifTrue: [ '' ]
		  ifFalse: [ format textIn: aString ]
]

{ #category : 'accessing' }
SpellingAffixFileReader >> compounds [

	^ rules compounds
]

{ #category : 'affixes' }
SpellingAffixFileReader >> conditionIn: aString [

	| condition |
	condition := SpellingCondition from: (format encoding decode: aString).
	^ format readsBackwards
		  ifTrue: [ condition reversed ]
		  ifFalse: [ condition ]
]

{ #category : 'private' }
SpellingAffixFileReader >> countLineOf: aTable with: aBlock [

	aTable remaining = 0 ifTrue: [ ^ SpellingFormatWarning signal: aTable name , ' has more lines than its first line says.' ].
	aTable remaining: aTable remaining - 1.
	aBlock value
]

{ #category : 'values' }
SpellingAffixFileReader >> fieldIn: anArray [
	"Answer the first value of a line as it stands in the file."

	^ anArray at: 2 ifAbsent: [
		  SpellingFormatWarning signal: anArray first , ' has no value.'.
		  nil ]
]

{ #category : 'values' }
SpellingAffixFileReader >> flagIn: anArray [

	^ (self fieldIn: anArray) ifNotNil: [ :text | format flagIn: text ]
]

{ #category : 'values' }
SpellingAffixFileReader >> flagSetIn: anArray [

	^ (self fieldIn: anArray) ifNotNil: [ :text | SpellingFlagSet withAll: (format notation flagsIn: text) ]
]

{ #category : 'initialization' }
SpellingAffixFileReader >> initialize [

	super initialize.
	rules := SpellingRules new.
	tables := OrderedDictionary new.
	settings := self class settings.
	options := self class options.
	tableOptions := self class tableOptions
]

{ #category : 'values' }
SpellingAffixFileReader >> numberIn: anArray [

	^ (self fieldIn: anArray) ifNotNil: [ :text |
			  (SpellingFormat numberIn: text) ifNil: [
					  SpellingFormatWarning signal: anArray first , ' needs a number.'.
					  nil ] ]
]

{ #category : 'private' }
SpellingAffixFileReader >> openTable: aString count: anArray at: anInteger [
	"Start the table of this name. The number of its lines is a field of its first line."

	| count |
	count := (SpellingFormat numberIn: (anArray at: anInteger ifAbsent: [ '' ])) ifNil: [
			         SpellingFormatWarning signal: aString , ' does not say how many lines it has.'.
			         SmallInteger maxVal ].
	^ tables at: aString put: (SpellingTable new
			   name: aString;
			   lineNumber: lineNumber;
			   remaining: count;
			   yourself)
]

{ #category : 'private' }
SpellingAffixFileReader >> optionIn: aString [
	"Answer the fields of a line, which are none for a comment and for a line that starts with a space."

	(aString isEmpty or: [ aString first = $# or: [ aString first isSeparator ] ]) ifTrue: [ ^ #(  ) ].
	^ self fieldsOf: aString
]

{ #category : 'tables' }
SpellingAffixFileReader >> pairIn: anArray do: aBlock [
	"Evaluate aBlock with the two texts of a line."

	anArray size < 3 ifTrue: [ ^ SpellingFormatWarning signal: anArray first , ' needs two texts.' ].
	aBlock value: (format encoding decode: anArray second) value: (format encoding decode: anArray third)
]

{ #category : 'private' }
SpellingAffixFileReader >> read: anArray with: anOption [
	"Set the value that is written in the fields of a line, as the option asks for."

	(self perform: anOption second with: anArray) ifNotNil: [ :value |
		(self perform: anOption first) perform: anOption third with: value ]
]

{ #category : 'affixes' }
SpellingAffixFileReader >> readAffixLine: anArray [

	| name |
	anArray size < 4 ifTrue: [ ^ SpellingFormatWarning signal: 'This line of ' , anArray first , ' is too short.' ].
	name := anArray first , ' ' , anArray second.
	tables at: name ifPresent: [ :table | ^ self countLineOf: table with: [ self addAffix: anArray in: table ] ].
	(self openTable: name count: anArray at: 4) crossesOver: anArray third = 'Y'
]

{ #category : 'settings' }
SpellingAffixFileReader >> readBackwards: anArray [

	format readsBackwards: true.
	rules readsBackwards: true
]

{ #category : 'private' }
SpellingAffixFileReader >> readEncodingIn: aByteArray [
	"The encoding must be known before any text is read."

	self linesOf: aByteArray do: [ :line |
		(line beginsWith: 'SET') ifTrue: [
			| fields |
			fields := self fieldsOf: line.
			(fields first = 'SET' and: [ fields size > 1 ]) ifTrue: [
				rules encodingName: fields second.
				^ format encoding: (SpellingEncoding named: fields second) ] ] ]
]

{ #category : 'private' }
SpellingAffixFileReader >> readFieldsOf: aCollection with: aBlock [
	"Evaluate aBlock with the fields of each line that is an option."

	aCollection doWithIndex: [ :fields :index |
		lineNumber := index.
		fields ifNotEmpty: [ aBlock value: fields ] ]
]

{ #category : 'settings' }
SpellingAffixFileReader >> readFullStrip: anArray [

	rules strippingAll: true
]

{ #category : 'settings' }
SpellingAffixFileReader >> readIgnored: anArray [

	(self textIn: anArray) ifNotNil: [ :characters |
			format ignoredCharacters: characters.
			rules ignoredCharacters: characters ]
]

{ #category : 'settings' }
SpellingAffixFileReader >> readLanguage: anArray [

	(self textIn: anArray) ifNotNil: [ :code |
			rules
				language: code;
				casing: (SpellingCasing forLanguage: code) ]
]

{ #category : 'private' }
SpellingAffixFileReader >> readLinesOf: aByteArray [

	| lines |
	self readEncodingIn: aByteArray.
	lines := OrderedCollection new.
	self linesOf: aByteArray do: [ :line | lines add: (self optionIn: line) ].
	self readFieldsOf: lines with: [ :fields | self readSetting: fields ].
	self readFieldsOf: lines with: [ :fields | self readOption: fields ].
	self reportShortTables
]

{ #category : 'settings' }
SpellingAffixFileReader >> readNotation: anArray [

	(self fieldIn: anArray) ifNotNil: [ :name | format notation: (SpellingFlagNotation named: name) ]
]

{ #category : 'private' }
SpellingAffixFileReader >> readOnce: anArray with: aBlock [

	(tables includesKey: anArray first) ifTrue: [
		^ SpellingFormatWarning signal: anArray first , ' is given twice. The first one counts.' ].
	tables at: anArray first put: nil.
	aBlock value
]

{ #category : 'private' }
SpellingAffixFileReader >> readOption: anArray [

	| keyword |
	keyword := anArray first.
	(#( 'SFX' 'PFX' ) includes: keyword) ifTrue: [ ^ self readAffixLine: anArray ].
	tableOptions at: keyword ifPresent: [ :selector |
		^ self readTableLine: anArray with: [ self perform: selector with: anArray ] ].
	options at: keyword ifPresent: [ :option | ^ self readOnce: anArray with: [ self read: anArray with: option ] ].
	((settings includesKey: keyword) or: [ self class aliasOptions , self class remarks includes: keyword ]) ifFalse: [
		SpellingFormatWarning signal: 'The option ' , keyword , ' is not known.' ]
]

{ #category : 'private' }
SpellingAffixFileReader >> readSetting: anArray [

	(self class aliasOptions includes: anArray first) ifTrue: [ ^ self readTableLine: anArray with: [ self addAlias: anArray ] ].
	settings at: anArray first ifPresent: [ :selector |
		self readOnce: anArray with: [ self perform: selector with: anArray ] ]
]

{ #category : 'private' }
SpellingAffixFileReader >> readTableLine: anArray with: aBlock [
	"The first line of a table gives the number of its lines. Evaluate aBlock for the others."

	tables at: anArray first ifPresent: [ :table | ^ self countLineOf: table with: aBlock ].
	self openTable: anArray first count: anArray at: 2.
	anArray first = 'BREAK' ifTrue: [ rules breakPoints: OrderedCollection new ]
]

{ #category : 'values' }
SpellingAffixFileReader >> refusalIn: anArray [

	^ false
]

{ #category : 'tables' }
SpellingAffixFileReader >> relatedTextIn: aString at: anInteger [
	"Answer the text of the group that starts at this place, or nil when none does. A parenthesis that does not close is a character like others."

	| end |
	(aString at: anInteger) = $( ifFalse: [ ^ nil ].
	end := aString indexOf: $) startingAt: anInteger.
	end = 0 ifTrue: [
			SpellingFormatWarning signal: 'A parenthesis in MAP does not close.'.
			^ nil ].
	end = (anInteger + 1) ifTrue: [ SpellingFormatWarning signal: 'A group in MAP is empty.' ].
	^ aString copyFrom: anInteger + 1 to: end - 1
]

{ #category : 'private' }
SpellingAffixFileReader >> reportShortTables [

	tables valuesDo: [ :table |
			(table isNotNil and: [ table remaining between: 1 and: SmallInteger maxVal // 2 ]) ifTrue: [
					lineNumber := table lineNumber.
					SpellingFormatWarning signal: table name , ' says that it has more lines than there are.' ] ]
]

{ #category : 'accessing' }
SpellingAffixFileReader >> rules [

	^ rules
]

{ #category : 'values' }
SpellingAffixFileReader >> setSyllables: anArray [

	self compounds
		maximumSyllables: (self numberIn: anArray);
		vowels: (format encoding decode: (anArray at: 3 ifAbsent: [ 'aeiouAEIOU' ]))
]

{ #category : 'accessing' }
SpellingAffixFileReader >> suggestions [

	^ rules suggestions
]

{ #category : 'values' }
SpellingAffixFileReader >> switchIn: anArray [

	^ true
]

{ #category : 'values' }
SpellingAffixFileReader >> syllablesIn: anArray [
	"Answer the line itself: the first value is a number, the second one the vowels."

	^ (self numberIn: anArray) ifNotNil: [ anArray ]
]

{ #category : 'tables' }
SpellingAffixFileReader >> textAndFlagIn: aString [
	"Answer the text before the slash and the flag after it, which is nil without a slash."

	| index |
	index := aString indexOf: $/.
	index = 0 ifTrue: [
			^ {
				  aString.
				  nil } ].
	^ {
		  (aString first: index - 1).
		  (format flagIn: (aString allButFirst: index)) }
]

{ #category : 'values' }
SpellingAffixFileReader >> textIn: anArray [

	^ (self fieldIn: anArray) ifNotNil: [ :field | format encoding decode: field ]
]
