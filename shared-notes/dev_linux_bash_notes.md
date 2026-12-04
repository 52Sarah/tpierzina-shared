# Linux/Bash notes

## parameter expansion
https://www.gnu.org/software/bash/manual/html_node/Shell-Parameter-Expansion.html
```bash
# case
STR="hello WORLD"   # bash v4+
echo "${STR^}"      # Hello WORLD
echo "${STR^^}"     # HELLO WORLD
echo "${STR,}"      # hello WORLD
echo "${STR,,}"     # hello world
# ~, ~~ toggles case

# prefix, suffix: % removes match from end, # from beginning; %% and ## are greedy
FILE="example.tar.gz"
echo "${FILE%%.*}"    # example
echo "${FILE%.*}"     # example.tar
echo "${FILE#*.}"     # tar.gz
echo "${FILE##*.}"    # gz

# replacement
STR="on off on off"
echo "${STR/on/ON}"   # ON off on off
echo "${STR//on/ON}"  # ON off ON off
echo "${STR//off}"    # on  on
```
From the [Bash Hackers Wiki](http://wiki.bash-hackers.org/syntax/pe)


- - - -
## test or [[ ... ]] flag highlights
```text
  -d file       True if file exists and is a directory
  -e file       True if file exists (regardless of type)
  -f file       True if file exists and is a regular file
  -n string     True if the length of string is nonzero
  -r file       True if file exists and is readable
  -s file       True if file exists and has a size greater than zero
  -x file       True if file exists and is executable
  -z string     True if the length of string is zero
  -L file       True if file exists and is a symbolic link

  file1 -nt file2
  file1 -ot file2       file1 exists and is newer/older than file2

  string                string is not the null string
  s1 = s2, s1 != s2     strings s1 and s2
  s1 < s2, s1 > s2

  n1 -eq n2, b1 -ne n2  integers n1 and n2
  n1 -gt n2, n1 -ge n2     
  n1 -lt n2, n1 -le n2     

  ! expr                True if expr is false
  (( expr ))            True if expr is true
  e1 -a e2, e1 && e2    Logically "and" 2 expressions
  e1 -o e2, e1 || e2    Logically "or" 2 expressions
```

- - - -
## grep highlights
```bash
-E        extended expressions
-e,       pattern (optional for 1)
--regexp
-i        ignore case
-v        invert

-c        print only count of matching lines
-l        only print matching filenames
-m        max count of matches
-o        print only the matching part of each line
-q        no output, only status (0 if 1+ match found)
-s,       very quiet, suppress error messages
--no-messages

-n        print line number
-A, -B, -C    context lines after, before, and both
-a, --text    treat binary files as text
--exclude=glob
--include=glob
-I        skip binary files
-r        recursive but only follow symlinks on command line
-R        recursive, follow links

[[:alnum:]]
[[:alpha:]]
[[:blank:]]   space or tab only
[[:cntrl:]]   control characters
[[:digit:]]
[[:graph:]]   visible characters (all but control characters and space)
[[:lower:]]
[[:print:]]   visible characters and spaces (all but control characters)
[[:punct:]]   punctuation and symbols
[[:space:]]   all whitespace, including line breaks
[[:upper:]]
# [[:word:]]  letters, numbers, underscore  ## not on macOS
```

## sed highlights
from [The sed alphabet, by Aurelio Jargas](http://aurelio.net/articles/sed-abc.html)
```text
a    append        append some text after the [PATT]
c    change        replace the [PATT] by some text
d    delete        delete the [PATT]
i    insert        insert some text before the [PATT]
l    list          print [PATT] showing invisible characters
p    print         print [PATT] contents
q    quit          print [PATT] and quit sed
w    write         write [PATT] to a file
y    ?             translate characters

To force ls to preserve color codes even when piping (often to sed), make sure this is set:
CLICOLOR_FORCE=1
```

- - - -
## find highlights:
```bash
-name glob
-iname glob   case-insensitive
-path glob    like -name but match on full path
-ipath glob   case-insensitive
-type f|d|l   plain files, directories or links
-mtime 1      less than 1 day old, by modified date
-maxdepth     0 is ., 1 is files in . (./*), ...
-printf       not macOS/Darwin
-exec cmd {} \;
-direxec cmd {} \;
```

- - - -
## strftime highlights
```bash
# shortcuts
- %c      date and time, equivalent to '%a %b %d %H:%M:%S %Y' or 'Wed Jan 1 13:01:59 2021' (%+ minus timezone)
- %+      date and time, equivalent to '%a %b %d %H:%M:%S %Z %Y' or 'Wed Jan 1 13:01:59 CST 2021' (%c plus timezone)
- %x      date, equivalent to '%m/%d/%Y' or '01/01/2021'
- %F      date, equivalent to '%Y-%m-%d', '2021-01-01'
- %v      date, equivalent to '%e-%b-%Y', ' 1-JAN-2021'
- %D      date, equivalent to '%m/%d/%y', '01/01/21'
- %R      time, equivalent to '%H:%M', '13:01'
- %T      time, equivalent to '%H:%M:%S', '13:01:59'
- %X      time, equivalent to %T, '%H:%M:%S' or '13:01:59'
- %r      time, equivalent to '%I:%M:%S %p', '02:01:59 p.m.'

# dates
- %C      century as 99
- %Y/%G   year as 9999
- %y/%g   year as 99 (00-99)
- %B      full month name
- %b/%h   abbreviated month name (XXX)
- %m      month as 99 (01-12)
- %d      day of the month as 99 (01-31)
- %e      day of the month as [space] 9 (_1-31), ' 1' or '11'
- %j      day of the year as 999, (001-366)
- %A      full weekday name (Xxxx)
- %a      abbreviated weekday name (Xxx)
- %w      weekday index (Sunday as first day of week) as 9 (0-6)
- %u      weekday index (Monday as first day of week) as 9 (1-7)
- %W      week number (Monday as first day of week) as 99 (00-53)
- %U      week number (Sunday as first day of week) as 99 (00-53)
- %V      week number (Monday as first day of week) as 99 (01-53); if week containing 1/1 has 4+ days in the
          new year, then week 1; else last week of prior year and the next week is 1

# times
- %H      hour (24-hour clock) as 99 (00-23)
- %I      hour (12-hour clock) as 99 (00-11)
- %k      hour (24-hour clock) as [space] 9 (0-23), ' 0' or '13'
- %l      hour (12-hour clock) as [space] 9 (0-11), ' 0' or '11'
- %p      'a.m.' or 'p.m.'
- %M      minute as 99 (00-59)
- %S      second as 99 (00-59)
- %s      seconds since the Epoch, UTC
- %Z      time zone name
- %z      time zone offset from UTC

- %n      newline
- %t      tab
```

- - - -
## arrays in bash 4:
```bash
a=(foo bar)

echo "# ${a[0]}"    # get by index
#foo
a[1]="baz"          # set by index
echo "# ${a[1]}"
# baz
a+=("red")          # append
echo "# ${a[2]}"
# red
echo "# ${#a[@]}"   # length
# 3
echo "# ${!a[@]}"   # indexes
# 0 1 2

# Show [@] (individual quoted values) and [*] (one quoted vaue)
echo "# ${a[@]}"
# foo baz red
argc "${a[@]}"
3
echo "# ${a[*]}"
# foo baz red
argc "${a[*]}"
1
echo "# ${a[@]:1:2}"
# baz red
```
## associative arrays in bash 4:
```bash
declare -A a=( [foo]=bar [bar]=foo ) # initialise all at once

echo "# ${a[foo]}"    # get by key
# bar
a[baz]="boo"          # set by index
echo "# ${a[baz]}"
# boo
echo "# ${!a[@]}"    # keys
# bar foo
keys=(${!a[@]})        # array of keys
echo "# ${keys[0]}"

echo "# ${#a[@]}"    # length
# 2
echo "# ${a[foo]}"   # value
# bar

for k in "${!a[@]}"; do echo "# $k -> ${a[$k]}"; done
# bar -> foo
# foo -> bar
for v in "${a[@]}"; do echo "# $v"; done
# foo
# bar

if [ ${a[foo]+_} ]; then echo "# Found"; else echo "# Not found"; fi
# Found
if [ ${a[missing]+_} ]; then echo "# Found"; else echo "# Not found"; fi
# Not found

unset a[foo]
if [ ${a[foo]+_} ]; then echo "# Found"; else echo "# Not found"; fi
# Not found
```


- - - -
## extended pattern matching:
If you set `shopt -s extglob` then you can also use extended pattern matching:
```
?() - zero or one occurrences of pattern
*() - zero or more occurrences of pattern
+() - one or more occurrences of pattern
@() - one occurrence of pattern
!() - anything except the pattern
```

## better shebang
```bash
#!/usr/bin/env bash`
```

## stdout and/or stderr
```bash
ls > ls.out
ls 2> ls.err
ls . not.a.file > ls.all 2>&1
ls . not.a.file > ls.all 2>&1
ls . not.a.file 2>&1 | tr '[a-z]' '[A-Z]'
```

## disk usage in megabytes
```bash
du -sm * | sort -n
```

## convert ssh .pem file to .ppk
`puttygen ucp_infinitext_prod_2017.pem -O private -o ucp_infinitext_prod_2017.ppk`


## ip/name lookup using host, dif, nslookup
```bash
host 23.21.91.45
dig +noall +noanswer -x 23.21.91.45
nslookup 23.21.91.45

# my own public ip
dig +short myip.opendns.com @resolver1.opendns.com
```

## netcat (like nmap, netstat, ss, ping)
```bash
$ nc -4 -G 1 -z google.com 443; echo $?
-4 IPv4 only
-6
-G seconds  connection timeout
-z zero-i/o
-v verbose
-h help
```

## svn snippets
### equivalent of ls -l for revisions
```bash
for r in $(svn log FILE -q -l 13 | grep -v -- "^--" | cut -w -f1); do 
  svn ls -v -r ${r:1} FILE
done
```

## log4j snippets
### which packages are the noisiest?
```bash
grep -v -e com\.tsgrp -e org\.ucp\. alfresco-debug.log  \
| grep -e 2023  \
| awk '{$1=$2=$4=""; gsub(/^[[:space:]]+/, "", $0); print $0; }'
```

- - - -
## macOS-specific

### updating to bash 4 on macOS:
```bash
brew update
brew install bash

bash --version  #likely shows 4.x
echo $BASH_VERSION  #likely still shows 3.x
which bash  #/usr/local/bin/bash

sudo bash -c 'echo $(brew --prefix)/bin/bash >> /etc/shells'
cat /etc/shells

chsh -s $(brew --prefix)/bin/bash
```

- - - -
## Ubuntu-specific

## change ubuntu hostname
```bash
sudo vi /etc/hosts
127.0.0.1 localhost ip_9_9_9_9
# add new (leave old for now)
127.0.1.1 ip_9_9_9_9 zachsmum.tsgrp.com zachsmum

sudo vi /etc/hostname
# change ip_9_9_9_9_ to:
zachsmum

sudo hostname -b zachsmum

sudo vi /etc/hosts
# remove old host
127.0.0.1 localhost
127.0.1.1 zachsmum.tsgrp.com zachsmum
