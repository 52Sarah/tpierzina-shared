# regex info

https://regexr.com/

## classes
```
[[:alpha:]]   "abcDEF", not "abc DEF"
[[:alnum:]]   "abcDEF123", not "abc DEF"
[[:digit:]]   \d  [0-9]   "123", not "123.456" or "-123"
[[:blank:]]   " ", \t and \n only, not \r or \0
[[:space:]]   \s  whitespace, " ", \t, \n, \r
[[:lower:]]
[[:upper:]]
[[:punct:]]   punctuation and symbols
[[:cntrl:]]   control characters, including \0
[[:graph:]]   visible characters (all but control characters and space)
[[:print:]]   visible characters and spaces (all but control characters)
[[:word:]]    \w  [A-Za-z0-9_]  (posix not on macos)
```

## flags
- i   ignore case
- g   global search: match all instances
- m   multiline: ^ and $ will match start/end of lines, not the whole string
- u   unicode
- y   sticky: search from lastIndex, ignore g flag
- s   dotall: . will match any character, including newline


