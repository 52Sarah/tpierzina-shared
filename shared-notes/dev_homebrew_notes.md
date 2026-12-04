# homebrew notes

As of 2/09/23:
```bash
$ brew ls -l | awk '{printf("%-20s %s %2d\n", $9, $6, $7)}'
ansible              Jan  4
bash                 Jan 23
bash-completion      Jan  4
bash-git-prompt      Jan  4
brew-cask-completion Jan  4
ca-certificates      Jan 17
cairo                Jan  6
fontconfig           Jan  6
freetype             Jan  6
gettext              Jan  4
giflib               Jan  6
git                  Jan  4
git-lfs              Jan  4
glib                 Jan 27
gnu-getopt           Jan 25
graphite2            Jan  6
hadoop               Jan 27
harfbuzz             Jan 17
icu4c                Jan 17
jpeg-turbo           Jan  6
krb5                 Jan 17
libpng               Jan  6
libtiff              Jan  6
libx11               Jan  6
libxau               Jan  6
libxcb               Jan  6
libxdmcp             Jan  6
libxext              Jan  6
libxrender           Jan  6
libyaml              Jan  4
little-cms2          Jan  6
lz4                  Jan  6
lzo                  Jan  6
mpdecimal            Jan  4
netcat               Jan  9
openjdk              Jan 27
openjdk@11           Jan 27
openjdk@17           Jan 27
openssl@1.1          Jan  4
pcre2                Jan  4
pdsh                 Jan 27
pip-completion       Jan  4
pixman               Jan  6
postgresql@12        Jan 17
python@3.11          Jan  4
pyyaml               Jan  4
qlmarkdown           Feb  9  1.0.15
readline             Jan  4
ruby-completion      Jan  4
six                  Jan  4
sqlite               Jan  4
tomcat@9             Jan 17
xorgproto            Jan  6
xz                   Jan 17
zstd                 Jan  6
alfred               Jan  4
customshortcuts      Jan  5
fantastical          Jan  4
intellij-idea        Jan  4
keyboard-maestro     Jan  4
qlstephen            Jan 11  1.5.1
sublime-text         Jan  4
virtualbox           Jan 10

```