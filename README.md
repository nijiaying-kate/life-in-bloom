English · [简体中文](README.zh-CN.md) · [日本語](README.ja.md)

# Life in Bloom

**好好生活 · 日々、咲く。** A daily planner for picking up where you left off, with room for the things you want to remember.

[Open the planner](https://nijiaying-kate.github.io/life-in-bloom/) · [v2.5.1 — in order](CHANGELOG.md)

> If Life in Bloom makes your day a little easier, you can help it grow on GitHub.
>
> [⭐ Star the project](https://github.com/nijiaying-kate/life-in-bloom) · [♡ Follow the creator](https://github.com/nijiaying-kate)

![Today with sample tasks, notes and a two-day preview](today.png)

## v2.5.1 · in order

New items appear immediately. Opt-in automation waits about three seconds after edits. Updated helpers share 10 Codex batches per local day per OS user across manual and automatic requests. Up to 20 records per batch. Background and automatic batches allow 6,000 serialized characters. Failures count and pause automation. Counts in ~/.life-in-bloom/usage limit batches, not account tokens.

**Optional Codex background helper** · Sign in to Codex CLI and stop any older helper. On Mac run `python3 background-mac.py` from the project with Swift installed. Run again to update or append `remove` to uninstall. On Windows use Task Scheduler to start node.exe at logon for the current interactive user only. Pass the quoted absolute path to smart.mjs followed by `--background`. Ensure Codex is on PATH. Stop and delete the task to uninstall.

Choose in order → AI organizer → Request local approval. Approve only requests you initiated with matching six-digit numbers. Background sessions last up to 12 hours. Reloading requires another approval. Disconnect at any time. Enable automatic sending after each pairing. The helper does not persist the code. Other pages on the same origin share the site boundary. Reject unexpected prompts. The steps below are for running without the background helper.

Click a category label or right-click a row to change its category. Select Automatic to undo the override. Categories for split actions are stored separately in the browser’s AI cache.

A sortable table of open items. Filter by Studies, Job search or Interests, search original text, and expand a title to check sources. Completing an individual suggestion from a note or multi-action record leaves the source unchanged.

AI is optional. Default: Codex CLI with your ChatGPT sign-in and Codex allowance. No automatic API fallback. Requires Node.js 22+ and a recent Codex CLI on PATH.

1. Download [smart.mjs](smart.mjs), sign in with `codex login` using ChatGPT and run `node smart.mjs`. For separately billed OpenAI API access only, select API and run `node smart.mjs --api`. Enter your own API key only at the hidden terminal prompt.
2. In the [hosted planner](https://nijiaying-kate.github.io/life-in-bloom/), open in order → AI organizer. Allow local network access and paste only the temporary pairing code. For the OfferFlow page at `http://127.0.0.1:5173/bloom/`, start with `node smart.mjs --local` instead.
3. Confirm Send & organize to include unprocessed and changed records, excluding completed tasks. Optional automatic sending applies to subsequent edits this session. Language changes pause automation. Expand results to check the original before editing. Stop with Ctrl+C.


Optional: add `--confirm` when starting Codex mode, select Request local approval and enter `yes` in the terminal only if both numbers match. Try three records before organizing the rest.
OpenAI receives record text, progress, dates and status with URLs reduced to hostnames. Avoid sensitive content. No calendar feed, activity logs, backups or drafts are attached. AI suggestions can be wrong. Results and source snapshots are cached in this browser and included in backups. Clear them under AI organizer. The helper uses loopback only, an in-memory key and temporary pairing. Never share the code or expose the port.

## v1.5.0

Daily snapshots and exports include AI results, categories, stars, completion and Trash. On another computer restore data.json in Settings, then reconnect the private folder and calendar. Older backups lack AI results. Keep plaintext backups private. Pairing codes and API keys are excluded.

## Optional OfferFlow connection

Both apps work on their own. To opt in, put the two source folders next to each other as `offerflow` and `life-in-bloom`. In OfferFlow run `npm ci` and `npm run dev`. Use the same browser profile and open [Tasks](http://127.0.0.1:5173/#plan), choose **连接好好生活**, then **打开本地好好生活**. This uses the local /bloom/ planner, which is separate from GitHub Pages, the installed hosted PWA and standalone files. No records transfer between those origins. Keep the local server running. Task titles, deadlines, planned dates, times and completion are exchanged locally. Disconnect in either app to stop sharing and keep existing records.

## v1.4.1

Update the Mac helper as well as the web app. Choose a private planner folder. When recording is on, the helper keeps a local log and automatically syncs a copy to `活动记录/bloom-activity.json` in that folder. Review checks the linked file every 30 seconds while visible. If you change folders, reconnect the new file and manage the old copy separately.

In the Mac Bloom menu, enable Record activity and reveal bloom-activity.json. Select it in Review. Chrome and Edge can refresh a linked file. Other browsers can import a snapshot. Windows supports reading only. The helper stores local time intervals and categories, never browser URLs or titles. Pause or clear from the Mac menu. Disconnecting the page only stops reading.

## Install on Mac or Windows

1. Open the [online planner](https://nijiaying-kate.github.io/life-in-bloom/) in a regular Chrome or Edge window. Use the same browser profile you normally use for the online planner.
2. Select **Install app** at the top or in Settings and confirm in the browser. If the prompt is unavailable, use the browser's install menu. On supported Macs, Safari also offers **File → Add to Dock**.
3. Wait for **Ready offline** in Settings before disconnecting. Launch Life in Bloom from your apps or pin it to the Windows taskbar or Mac Dock. When a new version is ready, save open edits and choose **Update and restart**.

The installed app can run offline after setup. Clearing browser site data can erase both offline files and records. Back up first. A downloaded HTML file, another browser or a separate app profile can have different storage. Export JSON from the old copy and restore it in the new one. Apple Calendar requires a Mac helper. Reminders only run while the page is active.

## Why I built it

My calendar could tell me when a meeting started. The next morning, it couldn't tell me where I had stopped working. I wanted to leave one sentence for my future self, then see it beside today's plans and the next two days.

I kept picturing an open window, a curtain lifting in the breeze, sunlight on a wooden desk and a latte within reach. Even on a busy day, I wanted opening my planner to feel a little like sitting down at that desk.

## A day in the planner

- **Morning.** Read yesterday's progress and carry a task forward. Expand the date to browse the month.
- **During the day.** Drag cards to rearrange your desk. Reorder tasks or drop one onto tomorrow. Capture an idea now and turn it into a task later.
- **Looking back.** Pick a bar to revisit a day or month. Write a reflection in your own words. The chart helps you remember what happened without scoring your day.

![Weekly review using sample data](review.png)

## Getting started

Open the link above or download the repository and open `index.html` in a modern browser. No account or build step required. Settings include English, Simplified Chinese, Japanese, appearance, sample removal and JSON export. Reminders require the page to be running.

### Backups and switching computers

On **Windows or macOS**, use desktop Chrome or Edge. In Settings choose a private, dedicated folder outside your project, such as Documents/Life in Bloom. Grant access and check the last saved time. If asked again, use **Back up now** to renew access. The browser keeps its own copy. Browser profiles, the hosted site and local files have separate storage.

- Changes update `data.json` and the current day's `backups/YYYY-MM-DD.json` while the app is running. These are plain JSON files with tasks, notes, drafts, preferences and Trash. They exclude Apple Calendar events. Keep them private.
- To move, copy the folder excluding `日历同步` and select it on the new computer. Confirm the counts before replacing local records. **Restore file** also accepts a daily snapshot or an earlier JSON export. A successful restore retains one previous browser copy for undo. A connected folder receives the restored data.
- Use one writer at a time. If the file changes elsewhere, saving pauses. Export your current work before reconnecting. Other browsers can use manual JSON export and restore.

## Apple Calendar on Mac

The optional menu bar helper reads Apple Calendar on macOS 14+. Windows users can skip this section. The planner works without it.

1. Quit older helpers and build the updated helper below. In its menu select **Choose planner folder** and choose a private, local folder outside Git and cloud storage.
2. In the installed Chrome or Edge app choose **Settings → Connect Apple Calendar**. Inside your chosen folder select `日历同步/events.js`. Select only that file. Grant read access only to a site you trust.
3. The planner checks the cache every minute while running and on focus. **Refresh now** rereads the file. Use the helper menu for an immediate calendar sync or optional **Open at login**. Disconnect in Settings to forget the file handle. To revoke site permissions, use browser settings.

The PWA parses the file as data. It does not execute it or add events to planner backups. Event details stay in memory. The browser remembers the file handle and may request permission again. Do not commit the calendar cache.

```sh
mkdir -p 好好生活日历同步.app/Contents/MacOS
cp Info.plist 好好生活日历同步.app/Contents/
swiftc CalendarSync.swift -o 好好生活日历同步.app/Contents/MacOS/Riye
codesign -s - --force 好好生活日历同步.app
open 好好生活日历同步.app
```

Grant calendar access. The helper requests full access but only reads event titles, times and all-day flags from 30 days ago through 90 days ahead. It refreshes the legacy cache and a private copy every minute at `日历同步/events.js`. Use the menu bar to stop and clear it.

## Project

Created by **nijiaying-kate**. The Flower Clock brings together a calendar's sense of time and a flower opening at its own pace. [Daybook](https://github.com/joseamijares/daybook) and [Taskmana](https://github.com/billye2/taskmana-mobile) inspired the planning workflow.

[MIT for code](LICENSE) · [Brand and artwork exclusions](NOTICE.md) · [Design history](CHANGELOG.md)
