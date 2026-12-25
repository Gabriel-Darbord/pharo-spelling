"
I load Spelling.

- `Core` checks words and texts, suggests, and finds stems and forms. It depends on nothing outside of Pharo.
- `Pharo` adds the checker for Pharo code.
- `Spec` adds the window that shows what this checker found. It is the default.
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
				package: 'Spelling-Pharo' with: [ spec requires: #( 'Spelling-Core' ) ];
				package: 'Spelling-Pharo-Tests' with: [ spec requires: #( 'Spelling-Pharo' 'Spelling-Tests' ) ];
				package: 'Spelling-Spec' with: [ spec requires: #( 'Spelling-Pharo' ) ];
				package: 'Spelling-Spec-Tests' with: [ spec requires: #( 'Spelling-Spec' 'Spelling-Pharo-Tests' ) ];
				package: 'Spelling-Conformance' with: [ spec requires: #( 'Spelling-Core' ) ];
				package: 'Spelling-Conformance-Tests' with: [ spec requires: #( 'Spelling-Conformance' ) ].
			spec
				group: 'Core' with: #( 'Spelling-Core' );
				group: 'Pharo' with: #( 'Core' 'Spelling-Pharo' );
				group: 'Spec' with: #( 'Pharo' 'Spelling-Spec' );
				group: 'Conformance' with: #( 'Core' 'Spelling-Conformance' );
				group: 'Tests'
				with: #( 'Spec' 'Conformance' 'Spelling-Tests' 'Spelling-Pharo-Tests' 'Spelling-Spec-Tests' 'Spelling-Conformance-Tests' );
				group: 'default' with: #( 'Spec' );
				group: 'all' with: #( 'Spec' 'Conformance' 'Tests' ) ]
]
