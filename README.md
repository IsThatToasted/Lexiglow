# LexiGlow iPhone Prototype

Native SwiftUI vocabulary-learning prototype for iOS 17+.

## Included
- Home/Lock Screen WidgetKit widgets
- Vocabulary notifications with definitions and examples
- On-device pronunciation with US/UK/Australian voices
- Live reader for pasted text
- Automatic detection of longer/unfamiliar-looking words
- SM-2-inspired spaced repetition
- Word library, search, favorites, and custom words
- Daily goal, streak-style dashboard, local-only persistence

## Build on a Mac
1. Install Xcode from the Mac App Store.
2. Install XcodeGen: `brew install xcodegen`
3. In Terminal, open this folder and run: `xcodegen generate`
4. Open `LexiGlow.xcodeproj`.
5. Connect and unlock the iPhone with USB. Trust the computer if prompted.
6. In Xcode > Settings > Accounts, add the Apple Account you want to sign with.
7. Select the LexiGlow project, then the LexiGlow target > Signing & Capabilities. Choose your Personal Team.
8. Do the same for LexiGlowWidget. If the bundle IDs conflict, replace `com.brianchambers` in project.yml with something unique, regenerate, and reopen.
9. Choose your iPhone as the run destination and press Run.
10. On iPhone, enable Developer Mode if iOS requests it, restart, confirm, then run again.

## Add widgets
- Home Screen: long-press the wallpaper, tap Edit/Add Widget, search LexiGlow.
- Lock Screen: long-press Lock Screen, Customize, tap the widget area, search LexiGlow.

## Free Apple Account limitation
Personal Team provisioning expires after 7 days. Reconnect to Xcode and press Run again to refresh it.

## Windows-only path using GitHub Actions + Sideloadly
1. Create a private GitHub repository and upload every file/folder from this project, including `.github`.
2. Open the repository's **Actions** tab, select **Build unsigned IPA**, and choose **Run workflow**.
3. When the run completes, download the `LexiGlow-unsigned-ipa` artifact and unzip it to obtain `LexiGlow-unsigned.ipa`.
4. Install the current Windows version of Sideloadly from its official site.
5. Install Apple's iTunes/iCloud desktop components if Sideloadly requests them.
6. Connect and unlock the iPhone by USB, trust the PC, drag the IPA into Sideloadly, and enter your Apple Account email.
7. Use an app-specific password if your Apple Account security configuration requires one. Never put your Apple password into this project or GitHub.
8. Start the sideload. On the iPhone, enable Developer Mode if requested and trust the developer profile if iOS presents that option.

The unsigned GitHub build is intentionally not signed with any credentials. Signing happens only on your own PC.

## Personalized onboarding and smart plan

On first launch, LexiGlow now presents a seven-step onboarding flow:

- A polished welcome screen
- Easy, intermediate, and advanced recognition quizzes
- A weekly word goal selector
- Gentle, balanced, focused, or custom reminder rhythms
- Preferred reminder hours
- A generated smart-plan summary
- Notification permission and first-week scheduling

The resulting level, weekly target, daily new-word pace, review goal, reminder schedule, and estimated daily study time are persisted locally. The assessment can be retaken from Settings.

## Sideloadly “could not find executable” fix

This project now explicitly sets `CFBundleExecutable` for both the main app and its widget extension. The GitHub workflow also validates that each declared executable exists before uploading the IPA.

After updating the repository, delete the old GitHub Actions artifact, run **Build unsigned IPA** again, download the new artifact, extract the artifact ZIP once, and drag the inner `LexiGlow-unsigned.ipa` file into Sideloadly. Do not drag the GitHub artifact ZIP itself into Sideloadly.

## Natural voice and expanded dictionary update

LexiGlow now automatically prefers the best installed Apple voice (Premium, then Enhanced, then Standard). For a major quality improvement on iPhone, open **Settings → Accessibility → Spoken Content → Voices → English**, select the desired accent, and download a Premium or Enhanced voice. Return to LexiGlow → Settings → Reader voice to select it.

The Discover library includes a large three-level vocabulary catalog. Definitions, phonetics, examples, and synonyms are fetched on demand from the free Dictionary API at dictionaryapi.dev. No account or API key is required. Saved words remain local and usable offline after import.

### Widget troubleshooting when sideloading

The IPA contains `LexiGlowWidget.appex`, and the GitHub workflow now fails if it is missing. In Sideloadly Advanced Options, **do not enable “Remove app extensions.”** Launch LexiGlow once after installing, wait about a minute, then open the iPhone widget gallery and search for LexiGlow. Apple requires the containing app to be launched at least once before its widget appears.
