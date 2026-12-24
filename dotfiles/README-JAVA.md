# dotfiles README-JAVA

## Prompt to Muse

Can you explain the most minlmal method I can use to have multiple JDKs available on my Mac? 
I want to make sure I "play nicely" with Mac's libexec/java_home subsystem, while allowing IDEA and command line java to access the same installations.


## Response from Muse

The minimal method is: vendor JDK bundles in the standard macOS location, java_home for CLI selection, IDEA's detected-SDK list for projects — no version manager at all.

1. Install JDKs where macOS looks
- Use vendor .pkg installers (Temurin, Azul Zulu, Microsoft, Oracle) or Homebrew casks (brew install --cask temurin@21). These install .jdk bundles into /Library/Java/JavaVirtualMachines/, each with Contents/Home as its JAVA_HOME. Per-user installs in ~/Library/Java/JavaVirtualMachines/ are also scanned.
- Homebrew's openjdk@21 formula is keg-only and invisible to java_home until you symlink the bundle in: sudo ln -sfn "$(brew --prefix openjdk@21)/libexec/openjdk.jdk" /Library/Java/JavaVirtualMachines/openjdk-21.jdk. Casks skip this step.
- Verify registration with /usr/libexec/java_home -V — it lists every JDK macOS can see, with version and architecture. If it's not in that list, it doesn't exist as far as the system is concerned, whatever is on disk elsewhere.

2. Command line: one variable, no PATH surgery
- /usr/bin/java is a stub, not a JDK: it runs the JDK in JAVA_HOME if set, otherwise java_home's default (newest installed). So selecting a JDK is just:
bash
export JAVA_HOME=$(/usr/libexec/java_home -F -v 21)
Put your default version in your rc file; switch per-shell or per-command (JAVA_HOME=$(/usr/libexec/java_home -F -v 17) ./gradlew build) as needed. A tiny jdk() function wrapping that export is the whole "manager."
- The -F matters: without it, asking for a version you don't have silently falls back to the newest JDK instead of failing.
- Don't prepend $JAVA_HOME/bin to PATH on every switch — it accumulates stale entries. The stub makes it unnecessary, provided which java resolves to /usr/bin/java. A Homebrew or manager java earlier in PATH wins over JAVA_HOME entirely, so check which -a java.

3. IDEA: same installations, its own selection
- IDEA detects JDKs in the standard location and offers them in Project Structure → SDKs / Detected SDKs; if one is missing, Add JDK from disk pointing at the .jdk bundle. Same physical installs as the CLI — no duplicate copies.
- But selection is independent: Project SDK (and Gradle JVM / Maven importer settings) decide what IDEA builds with, not your shell's JAVA_HOME. IDEA also injects the project JDK into its built-in terminal via JAVA_HOME/PATH, which can differ from your external terminal's choice — worth knowing before debugging a "works in terminal, fails in IDEA" (or reverse) mismatch.
- launchctl setenv JAVA_HOME ... is optional in this setup: it only helps GUI tools that read the parent environment. IDEA's SDK settings don't need it.

For your setup specifically: this is the clean exit from the four-manager situation on your personal Mac — keep the guarded jenv/SDKMAN/mise/asdf code in the repo for employer machines, but init none of them locally, remove their shims from PATH so /usr/bin/java wins, and let java_home be the single source of truth both CLI and IDEA draw from. The one thing you give up is automatic per-directory switching (.java-version and friends); with the minimal method that's a manual jdk 17 per shell, or direnv if you want it back without a Java manager.