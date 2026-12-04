# Google Sheets notes

## gray null/0
color: dark gray 1
```
=OR(A1="NULL", ""&A1="FALSE", ""&A1="0")
=OR(A1="NULL", ""&A1="FALSE", IFERROR(VALUE(A1)=0,FALSE))
=OR(B8="NULL", ""&B8="FALSE", ""&B8="0")
=OR(E3="NULL", ""&E3="FALSE", IFERROR(VALUE(E3)=0,FALSE))
```

## regex row highlighting
```
=IF(LEN(CONCATENATE($B$1:$1))=0, FALSE, ARRAYFORMULA(
  IF($A$1="AND",
    0<PRODUCT(IF($B$1:$1="", 1, IF(REGEXMATCH(""&$B8:8,""&$B$1:$1),1,0))),
    0<SUM(IF($B$1:$1="", 0, IF(REGEXMATCH(""&$B8:8,""&$B$1:$1),1,0)))
  )
))

=IF(LEN(CONCATENATE($B$1:$1))=0, FALSE, ARRAYFORMULA(
  IF($A$1="AND",
    0<PRODUCT(IF($B$1:$1="", 1, IF(REGEXMATCH(""&$B7:7,""&$B$1:$1),1,0))),
    0<SUM(IF($B$1:$1="", 0, IF(REGEXMATCH(""&$B7:7,""&$B$1:$1),1,0)))
  )
))
```

## alternating row highlighting
```
=ISEVEN(MATCH($C8, UNIQUE($C$8:$C), 0))
=ISEVEN(MATCH($C8&"|"&G8, UNIQUE($C8:$C&"|"&$G8:$G), 0))

=ISEVEN(MATCH($E4, UNIQUE($E$4:$E), 0))
```