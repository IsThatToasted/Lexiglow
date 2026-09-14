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

## Expanded learning release 1.2

This build fixes notification and widget navigation so a tapped word opens its exact detail sheet. It also adds a dedicated Learn area and a broad English-learning foundation.

### Features included in this release

1. Exact-word notification routing
2. Exact-word widget deep links
3. Cold-launch notification handling
4. Foreground notification banners
5. Dedicated word detail sheets
6. Definition panels
7. Example-sentence panels
8. Synonym exploration
9. Memory hooks
10. Slow pronunciation playback
11. Again/Hard/Got-it grading
12. Adaptive spaced repetition
13. XP rewards
14. Mastery tracking
15. Due-word tracking
16. Vocabulary placement checks
17. Vocabulary lessons
18. Grammar lessons
19. Listening lessons
20. Pronunciation lessons
21. Reading lessons
22. Writing lessons
23. Flashcard sprints
24. Multiple-choice meaning quizzes
25. Context/cloze exercises
26. Spelling exercises
27. Listening-and-spelling exercises
28. Synonym practice
29. Daily writing prompts
30. Word-count feedback
31. Lesson completion rewards
32. Progress dashboard
33. Achievement milestones
34. Adaptive weekly plan integration
35. Searchable local library
36. Open dictionary lookup
37. Reader word discovery
38. Premium/enhanced Apple voice selection
39. Home Screen widget families
40. Lock Screen widget families
41. Widget bundle validation in CI
42. Source-level automated validation

### Widget installation notes

Sideloadly must preserve and separately sign the embedded `LexiGlowWidget.appex`. In Advanced Options, keep **Remove app extensions** disabled. Delete the previous LexiGlow installation before installing build 1.2, launch the containing app once, wait a minute, and then restart the iPhone if the widget gallery cache still does not refresh.

The GitHub workflow now validates the extension point, extension executable, embedded PlugIns path, URL scheme, and exact-word deep links before uploading the IPA.

## Version 2.0 English-learning expansion

The prototype now includes a versioned 12-step learner onboarding, Spanish support, age-specific content profiles, CEFR placement, goals/interests, a persistent learning path, conversational role-play, optional speech recognition, and Spanish-to-English bridge lessons. See `EXPANSION_2_0.md` for details.

Because this build introduces microphone and speech-recognition practice, iOS will ask for those permissions only if voice practice is selected during onboarding. Notification permission is also requested at the end of onboarding. Both can be skipped and changed later.
