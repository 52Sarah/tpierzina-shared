2026 Pierzina Race Calendar

Week 12: 31 miles
BW: 4/27; CL: 6/8; MH: 7/6
 6 aerobic: 8x100
 8 endurance
 7 tempo: 14t, 4r, 12t
10 endurance

Week 11: 34 miles
BW: 5/4; CL: 6/15; MH: 7/13
 7 aerobic: 6x12s uphill
 8 endurance
 8 tempo: 18t, 4r, 12t
11 endurance

Week 10: 37 miles
BW: 5/11; CL: 6/22; MH: 7/20
 8 aerobic: 6x12s uphill
 9 endurance
 8 tempo: 18t, 4r, 12t
12 endurance: prog, last 2t

Week 9: 32 miles
BW: 5/18; CL: 6/29; MH: 7/27
 8 aerobic: 2x 5x150, 4r
 7 aerobic
 8 aerobic
 9 aerobic

Week 8: 40 miles
BW: 5/25; CL: 7/6; MH: 8/3
 8 tempo: 20t, 4r, 16t
 9 endurance
 7 aerobic: 10x100
 4 recovery
12 endurance: prog, last 3t

Week 7: 43 miles
BW: 6/1; CL: 7/13; MH: 8/10
 8 aerobic: 6x12s uphill
 9 endurance
 9 vo2max: 6x1000 @5k
 5 recovery
12 endurance

Week 6: 45 miles
BW: 6/8; CL: 7/20; MH: 8/17
 9 tempo: 38t
10 endurance
 8 aerobic: 10x100
 5 recovery
13 endurance: prog, last 3t

Week 5: 38 miles
BW: 6/15; CL: 7/27; MH: 8/24
 8 aerobic: 2x 4x150, 4r
 7 aerobic
 3 recovery: 4x100
10 race: race 10k
10 endurance

Week 4: 47 miles
BW: 6/22; CL: 8/3; MH: 8/31
 8 aerobic
11  endurance
10  vo2max: 2x (2x1200,800) @5k
 4 recovery
14  endurance

Week 3: 38 miles
BW: 6/29; CL: 8/10; MH: 9/7
 8 aerobic: 2x 4x150, 4r
 7 aerobic
 3 recovery: 4x100
10 race: race 10k
10 endurance

Week 2: 32 miles
BW: 7/6; CL: 8/17; MH: 9/14
 6 aerobic: 2x 6x100, 3r
 4 recovery
 9 vo2max: 2x (2x1200,2x1000,800) @5k
 3 recovery
10 endurance

Week 1: 32 miles
BW: 7/13; CL: 8/24; MH: 9/21
 7 tempo: 2t, 4x100
 5 recovery
 4 recovery
 3 recovery: 4x100
13 RACE: HALF


```
=AND(OR($D3=$D2,$D3=$D4), COUNTIF($C$4:$C,$C3)>1)
=AND(OR($U3=$U2,$U3=$U4), COUNTIF($T$4:$T,$T3)>1)
=AND(OR($AN3=$AN2,$AN3=$AN4), COUNTIF($AM$3:$AM,$AM3)>1)
=AND(OR($BB3=$BB2,$BB3=$BB4), COUNTIF($BA$3:$BA,$BA3)>1)

=F2=MAXIFS(F$2:F, $U$2:$U,$U2)

IFZERO
=IFERROR(IF(""&input="0",result_if_zero,input),result_if_error)

IFBLANK
=IFERROR(IF(ISBLANK(input),result_if_blank,input),result_if_error)

IFBLANKORZERO
=IFERROR(IF(OR(ISBLANK(input),""&input="0"),result_if_blank_or_zero,input),result_if_error)

ISBLANKORZERO
=IFERROR(OR(ISBLANK(input),""&input="0"),result_if_error)

SUBSTR_BEFORE_FIRST
=IFNA(REGEXEXTRACT(input,"^([^\"&delim&"]*)\"&delim),"")

SUBSTR_AFTER_FIRST
=IFNA(REGEXEXTRACT(input,"^(?:[^\"&delim&"]*)\"&delim&"(.*)$"),"")

CLEAN_NOTES
=ARRAYFORMULA(REGEXREPLACE(REGEXREPLACE(REGEXREPLACE(
  XLOOKUP($B2:$B, smashrun!$C$2:$C, smashrun!$X$2:$X, "")," was "," ")," months"," mo")," heart rate"," hr"))

```