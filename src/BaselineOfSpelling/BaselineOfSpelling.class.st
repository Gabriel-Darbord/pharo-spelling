"
I load Spelling.

- `Core` checks words, suggests, and finds stems and forms. It depends on nothing outside of Pharo.
- `Conformance` compares the answers with those of Hunspell: with its test files, and with the program.
- `Tests` adds the tests.

```smalltalk
Metacello new
	baseline: 'Spelling';
	repository: 'github://Gabriel-Darbord/pharo-spelling:main/src';
	load
```
"
Class {
	#name : 'BaselineOfSpelling',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfSpelling',
	#package : 'BaselineOfSpelling'
}

{ #category : 'baselines' }
BaselineOfSpelling >> baseline: spec [

	<baseline>
	spec for: #common do: [
			spec
				package: 'Spelling-Core';
				package: 'Spelling-Tests' with: [ spec requires: #( 'Spelling-Core' ) ];
				package: 'Spelling-Conformance' with: [ spec requires: #( 'Spelling-Core' ) ];
				package: 'Spelling-Conformance-Tests' with: [ spec requires: #( 'Spelling-Conformance' ) ].
			spec
				group: 'Core' with: #( 'Spelling-Core' );
				group: 'Conformance' with: #( 'Core' 'Spelling-Conformance' );
				group: 'Tests' with: #( 'Core' 'Spelling-Tests' 'Conformance' 'Spelling-Conformance-Tests' );
				group: 'default' with: #( 'Core' );
				group: 'all' with: #( 'Core' 'Conformance' 'Tests' ) ]
]
