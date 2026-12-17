# agilix-reels

Instagram reels for Agilix Business Plus.

- `videos/` holds each reel once Tom has approved it. GitHub Pages serves it at a public link so Instagram can fetch it.
- **Publish reel to Instagram** (Actions tab) posts one reel. It runs only when Tom presses "Run workflow".
- **Check Instagram token** reads the account name and type. It posts nothing.
- The Instagram token lives only in the repo secret `IG_ACCESS_TOKEN`. Never put it in a file or a chat.
