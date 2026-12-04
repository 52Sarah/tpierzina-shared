# mac | misc notes

## HARDWARE INFO

### 2018-08 | TSG MacBook Air
**SHEFFIELD**
- macOS High Sierra 10.13.6
- MacBook Air (13-inch, Early 2015)
- 2.2 GHz Intel Core i7
- 8 GB 1600 MHz DDR3 RAM
- Intel HD Graphics 600 1536 MB
- s/n: C1MS14NCH3QK
- model: A1466
- built-in display: 13.3” 1440x900
- storage: 500 GB Flash Storage

- - - -
## KEY SYSTEM PREFERENCES

**Mission Control**
- change Mission Control <kbd>⌃</kbd><kbd>UP</kbd> hotkey to <kbd></kbd><kbd>=</kbd>
- Clear Application windows’ <kbd>⌥</kbd><kbd>DOWN</kbd> hotkey
**Spotlight**
- Change keyboard shortcuts to <kbd>⌥</kbd><kbd>SPACE</kbd> and <kbd>⌥</kbd><kbd>⌘</kbd><kbd>SPACE</kbd>, in anticipation of Alfred

- - - -
## SYSTEM TWEAKS

### full file path in finder title
  defaults write com.apple.finder _FXShowPosixPathInTitle -bool true; killall Finder

### disable ctrl-command-d dictionary lookup
  defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 70 '<dict><key>enabled</key><false/></dict>'

### clear local DNS cache
  sudo killall -HUP mDNSResponder

### set delay on dock show to 15 seconds
(in effect, disables the dock)

  defaults write com.apple.Dock autohide-delay -float 15 && killall Dock

### disable dock bounce
    defaults write com.apple.dock no-bouncing -bool false && \
    killall Dock

- - - -
## KEY SOFTWARE INSTALLATION

### Homebrew
```bash
brew tap caskroom/cask
brew tap homebrew/cask-versions
brew cask install java8
```
### Gradle
```bash
brew install gradle
```
### MySQL 5.7
```bash
brew install mysql@5.7
brew services start mysql@5.7
```
add /usr/local/Cellar/mysql@5.7/5.7.23/bin to PATH
```bash
mysql -u root --skip-password
ALTER USER 'root'@'localhost' IDENTIFIED BY 'Promolytics123';
```
### Ruby
```bash
sudo xcode-select --install
curl -sSL https://get.rvm.io | bash -s stable
```
### Node.js
Initially tried these, but failed:
```bash
brew install nvm
mkdir ~/.nvm
```
Add to ~/.bashrc:
```bash
export NVM_DIR="$HOME/.nvm"
. "/usr/local/opt/nvm/nvm.sh"
```
Then:
```bash
nvm install 6.11.0
```
Issues with BASH_ENV and bashrc not firing, so Instead used one of (can't recall which):
* <https://nodejs.org/download/release/v6.11.0/node-v6.11.0-darwin-x64.tar.gz>
* <https://nodejs.org/en/#download>

- - - -
## TROUBLESHOOTING WEIRD OS ISSUES
* [Mac Startup Keyboard Shortcuts](https://www.lifewire.com/mac-os-x-startup-keyboard-shortcuts-2260348)
    * Hold <kbd>D</kbd> to boot using Apple Diagnostics
    * Hold <kbd>⌥</kbd><kbd>D</kbd> to boot using Apple Diagnostics over the internet
    * Hold <kbd>⇧</kbd> to boot in Safe Mode
    * Hold <kbd>⌘</kbd><kbd>R</kbd> to to boot in Recovery mode

* From [http://apple.stackexchange.com/questions/267595/mac-mini-2012-with-dell-u2717d-dell-u2417h](http://apple.stackexchange.com/questions/267595/mac-mini-2012-with-dell-u2717d-dell-u2417h)

#### Resetting the SMC on your Mac Mini
1. Shut down your computer.
2. Unplug it from power
3. Press and hold the power button for 5 seconds.
4. Plug it back in and turn it on.

#### Resetting the NVRAM on your Mac Mini
1. Shut down your machine. Yes, a full shut down, not just logging out.
2. Press the power button _and then_ press the commandoptionpr keys. You have to make sure you press these keys before the gray screen appears or it won’t work.
3. Hold those keys down until your Mac reboots again and you hear the startup chime.
4. Let go of the keys and let your Mac reboot normally
5. .**Note:** When you log back in you **_may_** need to readjust some of your system preferences (e.g. speaker volume, screen resolution, startup disk selection, time zone information, etc).

### Mac Mini-specific issues
* [Patch for 2012 Mini](https://support.apple.com/kb/DL1616?locale=en_US) to address HDMI video issues
* [Disabling X86PlatformShim.kext](http://apple.stackexchange.com/questions/164923/rmbp-kernel-task-spikes-when-connecting-more-than-one-external-monitor/164947#164947) to avoid kernel spike when CPU warms

- - - -
## ADD SSH KEY TO KEYCHAIN
```
chmod 400 keyfile.pem
ssh-add -K keyfile.pem
ssh-add -L  #list
```

_ _ _ _
## KEYBOARD | SHORTCUTS | APP SHORTCUTS
From: https://superuser.com/questions/670584/how-can-i-migrate-all-keyboard-shortcuts-from-one-mac-to-another
```
# list all shortcuts, dump to file
$ defaults find NSUserKeyEquivalents
Found 1 keys in domain 'com.stairways.keyboardmaestro.editor': {
​    NSUserKeyEquivalents =     {
​        "\033Actions\033Try Action" = "@~k";
​    };
}
Found 1 keys in domain 'com.ScooterSoftware.BeyondCompare': {
​    NSUserKeyEquivalents =     {
​        "\033Actions\033Copy to Left" = "^l";
​        "\033Actions\033Copy to Right" = "^r";
​    };
}
Found 1 keys in domain 'com.apple.iTunes': {
​    NSUserKeyEquivalents =     {
​        "\033Scripts\033Assimilate View Options" = "@~v";
​        "\033Scripts\033Track Name Edit with sed" = "@~d";
​        "\033View\033View As\033Songs" = "@~s";
​    };
}

## load shortcuts
$ defaults write -app Safari NSUserKeyEquivalents '{
​ "Reopen Last Closed Window" = "~@r";
​ "Reopen All Windows from Last Session" = "~$@r";
​ "Mail Contents of This Page" = "\1";
}'
$ defaults write 'com.ScooterSoftware.BeyondCompare' NSUserKeyEquivalents '{
  "\033Actions\033Copy to Left" = "^l";
  "\033Actions\033Copy to Right" = "^r";
}'
```

## VIRTUABOX VMS

### SHEFFIELD-W | win10 | 2017-12
- using tpierzina@tsgrp.com microsoft account
- password: Apri2018
