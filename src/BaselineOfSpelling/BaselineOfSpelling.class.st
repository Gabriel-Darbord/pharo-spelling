"
I load Spelling.

- `Core` checks words, suggests, and finds stems and forms. It depends on nothing outside of Pharo.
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
			package: 'Spelling-Tests' with: [ spec requires: #( 'Spelling-Core' ) ].
		spec
			group: 'Core' with: #( 'Spelling-Core' );
			group: 'Tests' with: #( 'Spelling-Tests' );
			group: 'default' with: #( 'Core' );
			group: 'all' with: #( 'Core' 'Tests' ) ]
]
