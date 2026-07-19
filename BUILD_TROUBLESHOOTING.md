# GitHub build troubleshooting

The workflow no longer installs XcodeGen through Homebrew. It downloads a pinned official XcodeGen release directly, so unrelated preinstalled taps such as `aws/tap` cannot interrupt setup.

The workflow also uses `actions/checkout@v5`, opts into Node.js 24, and uploads a `LexiGlow-build-diagnostics` artifact on every run.

If a build fails:

1. Open the failed **Build unsigned app** step.
2. Expand **Important Xcode errors** at the bottom.
3. Download the `LexiGlow-build-diagnostics` artifact from the run summary.
4. Share `xcodebuild.log`; the actual compiler error appears there. Exit code 65 only means Xcode reported a build failure and is not itself the cause.
