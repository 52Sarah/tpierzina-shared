# exiv2 notes

NAME
       exiv2 - Image metadata manipulation tool

SYNOPSIS
       exiv2 [options] [action] file ...

ACTIONS
       The action argument is only required if it is not clear from the
       options which action is implied.

       pr | print
              Print image metadata. This is the default action, i.e., the
              command exiv2 image.jpg will print a summary of the image Exif
              metadata.

       ad | adjust
              Adjust Exif timestamps by the given time. Requires at least one
              of the options -a time, -Y yrs, -O mon or -D day.

       mv | rename
              Rename files and/or set file timestamps according to the Exif
              create timestamp. Uses the value of tag
              Exif.Photo.DateTimeOriginal or, if not present,
              Exif.Image.DateTime to determine the timestamp. The filename
              format can be set with -r fmt, timestamp options are -t and -T.
              When no rename format is provided, the default is
              ´%Y%m%d_%H%M%S´ using definitions from strftime(3).

COMMAND SUMMARY
       exiv2 [ opt [arg] ]+ [ act ] file ...

       option [arg]   long option    description
       -a   tim  --adjust  Modify time stamps.  [+|-]HH[:MM[:SS[.mmm]]]
       -D   +-n  --days    Time  adjustment by a positive or negative number of days ...
       -O   +-n  --months  Time adjustment by a positive or negative number of months, ...
       -Y   +-n  --years   Time adjustment by a positive or negative number of years ...

       -c   txt  --comment JPEG comment string to set in the image ('modify' action).  ...
       -f        --force   Do not prompt before overwriting existing  files ...
       -F        --Force   Do not prompt before renaming files (Force rename) ...
       -k        --keep    Preserve file timestamps when updating files
       -r   fmt  --rename  Filename format for the 'rename' action. ...
       -t        --timestamp    Set the file timestamp according to the Exif create timestamp ...
       -T        --Timestamp    Only set the file timestamp according to Exif create timestamp ...

       -g   key  --grep    Only output info for this Exiv2 key
       -K   key  --key     Report key.  Similar to -g (grep) however key must match exactly.
       -p   mod  --print   Print report (common reports)
       -P   flg  --Print   Print report (fine grained control)
       -u        --unknown Show unknown tags ...

       -Q   lvl  --log     Set the log-level to 'd'(ebug), 'i'(nfo), 'w'(arning), 'e'(rror)
       -q        --quiet   Silence warnings and error messages from the Exiv2 library ...
       -v        --verbose verbose

       act       pr | ex | in | rm | ad | mo | mv | fi | fc
                 print, extract, insert, delete, adjust, modify, rename, fixiso, fixcom

       cmd       See "Commands" below.

       flg       E | I | X | x | g | k | l | n | y | c | s | v | t | h
                 Exif, IPTC, XMP, num, grp, key, label, name, type, count, size, vanilla, translated, hex

       fmt       Default format is %Y%m%d_%H%M%S.

       lvl       d | i | i | w | e
                 debug, info, warning, error

       mod       s | a | e | t | v | h | i | x | c | p | i | C | R | S | X
                 summary, all, exif, translated, vanilla, hex, iptc, xmp, comment, preview,
                 ICC Profile, Recursive Structure, Simple Structure, raw XMP

       tgt       a | c | e | i | p | t | x | C | X | XX | -
                 all, comment, exif, iptc, preview, thumb, xmp, ICC Profile, SideCar, RawXMP, stdin/out

OPTIONS
       -v     Be verbose during the program run.

       -q     Silence warnings and error messages from the Exiv2 library
              during the program run (quiet). Note that options -v and -q can
              be used at the same time.

       -Q lvl Set the log-level to 'd'(ebug), 'i'(nfo), 'w'(arning), 'e'(rror)
              or 'm'(ute). The default log-level is 'w'. -Qm is equivalent to
              -q. All log messages are written to standard error.

       -u     Show unknown tags (default is to suppress tags which don't have
              a name).

       -g key Only keys which match the given key (grep).
              Multiple -g options can be used to filter info to less keys.
              Example: exiv2 -v -V -g webready -g time.  The default exiv2
              command prints a "summary report" which is quite short.  When
              you use -g without a -pmod option, you do not get a summary
              report and in effect you get -g pattern -pa image ...

              $ bin/exiv2 -g Date http://clanmills.com/Stonehenge.jpg
              Exif.Image.DateTime                 Ascii    20  2015:07:16 20:25:28
              Exif.Photo.DateTimeOriginal         Ascii    20  2015:07:16 15:38:54
              Exif.Photo.DateTimeDigitized        Ascii    20  2015:07:16 15:38:54
              Exif.NikonWt.DateDisplayFormat      Byte      1  Y/M/D
              Exif.GPSInfo.GPSDateStamp           Ascii    11  2015:07:16
              Xmp.xmp.ModifyDate                  XmpText  25  2015-07-16T20:25:28+01:00

              You may use -pmod filters to further filter output.  For
              example:
              $ bin/exiv2 -px -g Date http://clanmills.com/Stonehenge.jpg
              Xmp.xmp.ModifyDate                           XmpText    25  2015-07-16T20:25:28+01:00

              The option -g (--grep) applies to keys and not values.
              The key may finish with the optional modifier /i to indicate
              case insensitive.

       -K key Only report data for given key.
              Multiple -K options can be used to report more than a single
              key.
              $ exiv2 -K Exif.Photo.DateTimeDigitized -K Exif.Photo.DateTimeOriginal -pt R.jpg
              Exif.Photo.DateTimeOriginal   Ascii    20  2011:09:18 16:25:48
              Exif.Photo.DateTimeDigitized  Ascii    20  2011:09:18 16:25:48

       -k     Preserve file timestamps when updating files (keep). Can be used
              with all options which update files. The flag is ignored by
              read-only options.

       -t     Set the file timestamp according to the Exif create timestamp in
              addition to renaming the file (overrides -k). This option is
              only used with the 'rename' action.  See Exif DateTime below for
              additional information.

       -T     Only set the file timestamp according to the Exif create
              timestamp, do not rename the file (overrides -k). This option is
              only used with the 'rename' action. Note: On Windows you may
              have to set the TZ environment variable for this option to work
              correctly.  See Exif DateTime below for additional information.

       -r fmt Filename format for the 'rename' action. The format string uses
              strftime(3) definitions and supports the following keywords:

              :basename:     original filename without extension
              :dirname:      name of the directory holding the original file
              :parentname:   name of parent directory

              Note that the colons are part of the keyword.

       -a time
              Time adjustment in the format [-]HH[:MM[:SS]]. This option is
              only used with the 'adjust' action. Examples: 1 adds one hour,
              1:01 adds one hour and one minute, -0:00:30 subtracts 30
              seconds.  See Exif DateTime below for additional information.

       -Y yrs Time adjustment by a positive or negative number of years, for
              the 'adjust' action.

       -O mon Time adjustment by a positive or negative number of months, for
              the 'adjust' action.

       -D day Time adjustment by a positive or negative number of days, for
              the 'adjust' action.

       -p mode
              Print mode for the 'print' action. Possible modes are:

              s : print a summary of the Exif metadata (the default)
              a : print Exif, IPTC and XMP metadata (shortcut for -Pkyct)
              e : print Exif metadata (shortcut for -PEkycv)
              t : interpreted (translated) Exif tags (-PEkyct)
              v : plain Exif tag values (-PExgnycv)
              i : IPTC datasets (-PIkyct)
              x : XMP properties (-PXkyct)
              c : JPEG comment

       -P flgs
              Print flags for fine control of the tag list ('print' action).
              Allows control of the type of metadata as well as data columns
              included in the print output.  Valid flags are:

              E : include Exif tags in the list
              I : IPTC datasets
              X : XMP properties
              x : print a column with the tag number
              g : group name
              k : key
              l : tag label
              n : tag name
              y : type
              c : number of components (count)
              s : size in bytes
              v : plain data value (vanilla values)
              V : plain data value AND the word 'set ' (for use with exiv2 -m-)
              t : interpreted (translated) human readable data

       -c txt JPEG comment string to set in the image ('modify' action). This
              option can also be used with the 'extract' and 'insert' actions
              to modify metadata on-the-fly.

EXIF TAGNAMES AND VALUES
       Exiv2 displays metadata tags and values.

       The tag is a triplet of Family.Group.Tagname.  The following groups are
       defined for the family Exif:

       GPSInfo      
       Image        
       Image2       
       Image3       
       Iop          
       MakerNote    
       MpfInfo      
       Photo        
       SubImage1    
       SubImage2                    
       SubImage3
       SubImage4
       SubImage5
       SubImage6
       SubImage7
       SubImage8
       SubImage9
       SubThumb1
       Thumbnail

       Exiv2 supports Exif 2.2 Standard Tags.  Exiv2 also supports reading and
       writing manufacturer's MakerNote.  The information in
       Exif.Photo.MakerNote is encoded as manufacturer's sub-records. Every
       tag is defined by a unique tagId (16 bit integer) which is unique
       within a Group.

       You can query Exiv2 groups and tags with the sample program taglist
       which is documented in README-SAMPLES.md

       Exif Metadata values are defined in the Exif Standard.  All data is an
       array of data elements.  The Count defines the number elements in the
       array.  All elements in an array have the same type.

       Type               Explanation
        1 BYTE            An 8-bit unsigned integer.
        2 ASCII           7-bit ASCII. NUL terminated.
        3 SHORT           A 16-bit (2-byte) unsigned integer.
        4 LONG            A 32-bit (4-byte) unsigned integer
        5 RATIONAL        Two LONGs. Numerator, denominator.
        7 UNDEFINED       An 8-bit byte.
        8 SSHORT          A 16-bit (2-byte) signed integer.
        9 SLONG           A 32-bit (4-byte) signed integer.
       10 SRATIONAL       Two SLONGs. Numerator, denominator.

       The printing flag t = translated and is intended for human use.
       Scripts should never use translated values as they are localised and
       the format may change as Exiv2 evolves.  The printing flag v reports
       the values recorded in the metadata and should be used by scripts.

Exif DateTime
       An Exif DateTime string is stored as 20 ascii bytes (including trailing
       nul) in the format:

       YYYY:MM:DD HH:MM:SS

       The exiv2 command-line program options -t and -T will accept files in
       which the Date has been incorrectly stored as YYYY-MM-DD.  The option
       -a enables the user to adjust the DateTime in the file and applies the
       YYYY:MM:DD HH:MM:SS standard.


CONFIGURATION FILE
       Exiv2 can read an optional configuration file ~/.exiv2 on Unix systems
       and %USERPROFILE%\exiv2.ini on Windows (using a Visual Studio build).
       Cygwin and MinGW/msys2 follow the unix convention and use ~/.exiv2  You
       can determine the location of the configuration file with the command:

       $ exiv2 --verbose --version --grep config_path
       exiv2 0.27.0.1
       config_path=/Users/rmills/.exiv2

       The purpose of the configuration file is to define your own lenses for
       recognition by Exiv2.  The configuration file is in Windows .ini format
       and has sections for each of the major camera manufactures
       canon,nikon,pentax,minolta,olympus and sony.  The lens metadata is
       stored as a integer called the lensID.  You can change the lens name
       associated with any lensID.

       $ cat ~/.exiv2
       [nikon]
       146=Robin's Sigma Lens  <--- The name of your lens

       You obtain the lensID for your camera with the command:
       $ exiv2 -pv --grep lens/i http://clanmills.com/Stonehenge.jpg
       0x0083 Nikon3       LensType           Byte       1  14
       0x0084 Nikon3       Lens               Rational   4  180/10 2500/10 35/10 63/10
       0x008b Nikon3       LensFStops         Undefined  4  55 1 12 0
       0x000c NikonLd3     LensIDNumber       Byte       1  146 <--- This number
       0x000d NikonLd3     LensFStops         Byte       1  55

EXAMPLES
       $ exiv2 *.jpg
       Prints a summary of the Exif information for all JPEG files in the
       directory.  The summary report is rather brief and presentation does
       not use the Family.Group.Tag convention.

       If you use --grep pattern, the default becomes -pa.  See -g/grep above.


       $ exiv2 -g Date http://clanmills.com/Stonehenge.jpg
       $ exiv2 -pi image.jpg
       Prints the IPTC metadata of the image.

       $ exiv2 rename img_1234.jpg
       Renames img_1234.jpg (taken on 13-Nov-05 at 22:58:31) to
       20051113_225831.jpg

       $ exiv2 -r'basename_%Y%m' rename img_1234.jpg
       Renames img_1234.jpg to img_1234_200511.jpg

       $ exiv2 -et img1.jpg img2.jpg
       Extracts the Exif thumbnails from the two files into img1-thumb.jpg and
       img2-thumb.jpg.

       $ exiv2 -it img1.jpg img2.jpg
       Inserts (copies) metadata from img1.exv to img1.jpg and from img2.exv
       to img2.jpg.

       $ exiv2 -ep1,2 image.jpg
       Extracts previews 1 and 2 from the image to the files
       image-preview1.jpg and image-preview2.jpg.

       $ exiv2 -eiX image.jpg
       Extracts IPTC datasets into an XMP sidecar file image.xmp and in the
       process converts them to "IPTC Core" XMP schema.

       $ exiv2 -iixX image.jpg
       Inserts IPTC and XMP metadata from an XMP sidecar file image.xmp into
       image.jpg.  The resulting IPTC datasets are converted from the "IPTC
       Core" XMP schema properties in the sidecar file to the older IPTC IIM4
       format. The inserted XMP properties include those in the "IPTC Core"
       XMP schema.

       $ exiv2 -M"set Exif.Photo.UserComment charset=Ascii New Exif comment" image.jpg
       Sets the Exif comment to an ASCII string.

       $ exiv2 -M"set Exif.GPSInfo.GPSLatitude 4/1 15/1 33/1" \ -M"set Exif.GPSInfo.GPSLatitudeRef N" image.jpg
       Sets the latitude to 4 degrees, 15 minutes and 33 seconds north. The
       Exif standard stipulates that the GPSLatitude tag consists of three
       Rational numbers for the degrees, minutes and seconds of the latitude
       and GPSLatitudeRef contains either 'N' or 'S' for north or south
       latitude respectively.

       $ exiv2 -l/tmp -S.CRW insert /data/*.JPG
       Copy all metadata from CRW files in the /tmp directory to JPG files
       with corresponding basenames in the /data directory. Note that this
       copies metadata as is, without any modifications to adapt it to the
       requirements of the target format. Some tags copied like this may not
       make sense in the target image.

REAL FILES (minus unneeded info)

$ exiv2 -u -PEIXxkt pr 20191208_162917322_iOS.jpg

0xa002 Exif.Photo.PixelXDimension                    960
0xa003 Exif.Photo.PixelYDimension                    720

exiv2 -PEIXxkt pr '2011-01-09 Piano Recital 001.jpg'

15:35 $ exiv2 -PEIXxkt pr '2011-01-09 Piano Recital 001.jpg'
0x010e Exif.Image.ImageDescription                   January 2011
0x0132 Exif.Image.DateTime                           2011:01:21 14:32:05
0x9003 Exif.Photo.DateTimeOriginal                   2011:01:09 14:28:05
0x9004 Exif.Photo.DateTimeDigitized                  2011:01:09 14:28:05
0x9286 Exif.Photo.UserComment
0xa002 Exif.Photo.PixelXDimension                    3372
0xa003 Exif.Photo.PixelYDimension                    2247
0xa420 Exif.Photo.ImageUniqueID                      88E074E641ED44969C38F8387A5F6084
0x9c9b Exif.Image.XPTitle                            January 2011
0x9c9e Exif.Image.XPKeywords                         2011/201101
0x0000 Xmp.MP.RegionInfo/MPRI:Regions[1]/MPReg:PersonDisplayName  todd
0x0000 Xmp.dc.subject                                2011/201101
0x0000 Xmp.dc.title                                  lang="x-default" January 2011
0x0000 Xmp.dc.description                            lang="x-default" January 2011
0x0000 Xmp.MicrosoftPhoto.LastKeywordXMP             2011/201101
0x0000 Xmp.xmpMM.InstanceID                          uuid:faf5bdd5-ba3d-11da-ad31-d33d75182f1b

$ exiv2 -Pkt pr '2011-01-09 Piano Recital 001.jpg'
Exif.Image.DateTime                           2011:01:21 14:32:05
Exif.Image.ImageDescription                   January 2011
Exif.Image.XPKeywords                         2011/201101
Exif.Image.XPTitle                            January 2011
Exif.Photo.DateTimeDigitized                  2011:01:09 14:28:05
Exif.Photo.DateTimeOriginal                   2011:01:09 14:28:05
Exif.Photo.ImageUniqueID                      88E074E641ED44969C38F8387A5F6084
Exif.Photo.PixelXDimension                    3372
Exif.Photo.PixelYDimension                    2247
Exif.Photo.UserComment                        
Xmp.dc.description                            lang="x-default" January 2011
Xmp.dc.subject                                2011/201101
Xmp.dc.title                                  lang="x-default" January 2011
Xmp.MicrosoftPhoto.LastKeywordXMP             2011/201101
Xmp.MP.RegionInfo/MPRI:Regions[1]/MPReg:PersonDisplayName  todd
Xmp.xmpMM.InstanceID                          uuid:faf5bdd5-ba3d-11da-ad31-d33d75182f1b

$ exiv2 -Pkt print '2011-01-09 Piano Recital 001.jpg' | egrep -f $HOME/ttpp/dotfiles/exiv2_grep.txt | sort
Exif.Image.DateTime                           2011:01:21 14:32:05
Exif.Image.ImageDescription                   January 2011
Exif.Image.XPKeywords                         2011/201101
Exif.Image.XPTitle                            January 2011
Exif.Photo.DateTimeOriginal                   2011:01:09 14:28:05
Exif.Photo.ImageUniqueID                      88E074E641ED44969C38F8387A5F6084
Exif.Photo.PixelXDimension                    3372
Exif.Photo.PixelYDimension                    2247
Exif.Photo.UserComment
Xmp.MicrosoftPhoto.LastKeywordXMP             2011/201101
Xmp.dc.description                            lang="x-default" January 2011
Xmp.dc.subject                                2011/201101
Xmp.dc.title                                  lang="x-default" January 2011
Xmp.xmpMM.InstanceID                          uuid:faf5bdd5-ba3d-11da-ad31-d33d75182f1b
