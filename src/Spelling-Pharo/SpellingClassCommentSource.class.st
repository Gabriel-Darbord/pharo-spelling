"
I am the comment of a class.
"
Class {
	#name : 'SpellingClassCommentSource',
	#superclass : 'SpellingCodeSource',
	#category : 'Spelling-Pharo',
	#package : 'Spelling-Pharo'
}

{ #category : 'instance creation' }
SpellingClassCommentSource class >> on: aClass [

	^ self new
		  setBehavior: aClass;
		  yourself
]

{ #category : 'browsing' }
SpellingClassCommentSource >> browse [

	behavior browse
]

{ #category : 'accessing' }
SpellingClassCommentSource >> contents [

	^ behavior comment
]

{ #category : 'accessing' }
SpellingClassCommentSource >> location [

	^ behavior name
]

{ #category : 'replacing' }
SpellingClassCommentSource >> write: aString [

	behavior comment: aString
]
