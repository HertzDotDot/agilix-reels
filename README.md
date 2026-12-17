# agilix-reels

Instagram reels for Agilix Business Plus.

- `videos/` holds each reel once Tom has approved it. GitHub Pages serves it at a public link so Instagram can fetch it.
- **Publish reel to Instagram** (Actions tab) posts one reel. It runs only when Tom presses "Run workflow".
- **Check Instagram token** shows which Instagram account the token reaches and whether posting permission works. It posts nothing.
- The Instagram token lives only in the repo secret `IG_ACCESS_TOKEN`. Never put it in a file or a chat.
- Both token types work: the Unified login system user token (graph.facebook.com) and the Instagram login token (graph.instagram.com). If one token covers several Instagram accounts, set the repo variable `IG_ACCOUNT_ID` to pick one.
