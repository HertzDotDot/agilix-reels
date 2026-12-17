# agilix-reels

Instagram reels for Agilix Business Plus.

- `videos/` holds each reel once Tom has approved it. GitHub Pages serves it at a public link so Instagram can fetch it.
- **Publish reel to Instagram** (Actions tab) posts one reel. It runs only when Tom presses "Run workflow".
- **Check Instagram token** shows which Instagram account the token reaches and whether posting permission works. It posts nothing.
- The Instagram token lives only in the repo secret `IG_ACCESS_TOKEN`. Never put it in a file or a chat.
- Both token types work: the Unified login system user token (graph.facebook.com) and the Instagram login token (graph.instagram.com). If one token covers several Instagram accounts, set the repo variable `IG_ACCOUNT_ID` to pick one.


## Post on time after Tom's OK in chat
- Claude adds an approved reel to `queue/` as `<UTC time>__<video>.txt` (the file holds the caption), only after Tom says OK in chat.
- `.github/workflows/post-queue.yml` checks every 10 minutes (at :07, :17, ...) and posts at most one reel whose time has come, then moves its file to `posted/` (or `failed/` if Instagram refuses it, or if it is more than 3 hours late).
- To cancel a queued reel, delete its file from `queue/` before its time.
- The manual "Publish reel to Instagram" workflow still works for one-off posts.
