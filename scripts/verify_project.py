from pathlib import Path
import plistlib, re, sys
root=Path(__file__).resolve().parents[1]
checks=[]
def check(name, ok):
    checks.append((name, bool(ok)))
check('main URL scheme', 'lexiglow' in (root/'LexiGlow/Info.plist').read_text())
wp=plistlib.loads((root/'LexiGlowWidget/Info.plist').read_bytes())
check('widget extension point', wp.get('NSExtension',{}).get('NSExtensionPointIdentifier')=='com.apple.widgetkit-extension')
check('widget executable', wp.get('CFBundleExecutable')=='$(EXECUTABLE_NAME)')
widget=(root/'LexiGlowWidget/LexiGlowWidget.swift').read_text()
check('widget exact word deep link', 'lexiglow://word?term=' in widget)
notif=(root/'LexiGlow/NotificationManager.swift').read_text()
check('notification carries exact word', '"word": word.term' in notif)
check('notification delegate routing', 'didReceive response' in (root/'LexiGlow/AppDelegate.swift').read_text())
check('cold/open URL routing', 'openWord(term:' in (root/'LexiGlow/WordStore.swift').read_text())
check('learning hub', (root/'LexiGlow/LearnView.swift').exists())
check('practice modes', sum(x in (root/'LexiGlow/PracticeViews.swift').read_text() for x in ['MultipleChoiceView','ClozeView','SpellingView','ListeningView','WritingPromptView'])==5)
check('widget embedded target', 'embed: true' in (root/'project.yml').read_text())
for name,ok in checks: print(('PASS' if ok else 'FAIL'), name)
if not all(ok for _,ok in checks): sys.exit(1)
print(f'\n{len(checks)} structural checks passed.')
