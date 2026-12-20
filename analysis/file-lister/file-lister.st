'.' asFileReference children do: [ :entry |
    | kind |
    kind := entry isDirectory
        ifTrue: [ '[dir] ' ]
        ifFalse: [ '[file]' ].
    Transcript show: kind, ' ', entry basename; cr
]
