# oracle notes

## remove noise from schema ddl
```
^create sequence.*\n(.*\n){0,3}/\n
^create trigger .+\n(.*\n){0,99}/\n
            check \(.+\),\n
  constraint [A-Z]+
create PROCEDURE\s+.+[ \n](IS|is|AS|as)(.*\n)*?(end|END);
create PROCEDURE\s+.+
(NUMBER|VARCHAR2)\(\d+\) *( not null)?\,

```
