# SpeedRead — App Store listing copy

Single source of truth for the listing. `upload_asc.py --text` pushes the blocks below; edit
here, never in the ASC web UI, so the listing cannot drift from what was reviewed.

## Name (30 max)

<!-- The App Store name, chosen 2026-12-01 for the phrases people search ("speed reading",
"epub reader"). It lives on the appInfo localization with the subtitle and changes only with a
version submission. The Home Screen name (CFBundleDisplayName) stays "SpeedRead", and the
description below may keep calling the app SpeedRead. -->

    Speed Reading: EPUB Reader

## Subtitle (30 max)

    RSVP for Books, PDF & OPDS

## Promotional text (170 max) — editable without review

<!-- This field names the version, so it goes stale the moment the next one ships, and nothing
fails when it does: it needs no App Review, so no gate ever looks at it. 1.2's copy was still
saying "New in 1.2." while 1.3 was being prepared. Re-read this line at every release.
Note also: continuation lines here must NOT be indented four spaces. parse_metadata treats any
four-space-indented line as section content, so an aligned comment silently becomes the copy. -->

    New in 1.5: going back in a book syncs with your library server, books show their series, and server problems read as plain sentences.

## Keywords (100 byte max)

<!-- 1.5: "kindle" is another company's mark (guideline 2.3.7) and "dyslexia" is a benefit claim
nobody has verified, so both are out. Words already in the name or subtitle are not repeated. -->

    read,faster,ebook,wpm,txt,rtf,watch,library,highlight,bookmark,focus,study,offline,classics,sync

## Description (4000 max)

    SpeedRead is a cozy reader with a speed-reading superpower.
    
    Tap any word in any book and it expands into a single-word RSVP stream — one word at a time, centered exactly where your eye naturally lands. The red ORP letter cuts eye movement to zero. You read faster because you stop moving your eyes.
    
    300 WPM is comfortable. 500 WPM is books-in-a-day. 700 WPM is for when you have a flight to catch.
    
    WHAT'S INSIDE
    • Tappable word reader with three cozy themes — parchment, sepia, night
    • Tap-to-RSVP — drop into speed mode mid-sentence, jump back exactly where you stopped
    • Adjustable WPM 100–1500 with Optimal Recognition Point (ORP) alignment
    • Bookmarks, highlights and notes, and your place kept in every book
    • Chapters you can jump between without losing your place
    • Your own Calibre, Calibre-Web or other OPDS library: browse it, download books, and on a server that supports sync, keep your place, highlights and notes in step with it
    • Adjustable font size and line spacing
    • Reading-time estimates at your current speed
    • Apple Watch companion for hands-free reading on the go
    
    FORMATS
    Import your own PDF, EPUB, RTF and TXT files from anywhere — Files, iCloud, AirDrop, email. The library ships with four classics so you can start reading immediately: The Yellow Wallpaper, Metamorphosis, and A Christmas Carol (in both PDF and EPUB).
    
    PRIVACY FIRST
    SpeedRead collects nothing. No account, no ads, no tracking, no analytics. Your books, highlights and place stay on your devices, and go to a library server only if you connect one of your own.
    
    ABOUT RSVP
    Rapid Serial Visual Presentation is a research-backed reading technique that presents text one word at a time at the same on-screen position. By eliminating saccadic eye movement, readers can comprehend text 2–4× faster than traditional reading. SpeedRead pairs RSVP with a classic paragraph reader so you can switch modes whenever you want — speed when you need to cover ground, paragraph when you want to savor it.
    
    The library is yours. The pace is yours. Sit back and read.

## What's New (4000 max)

    Going back to an earlier place in a book now syncs with your library server. SpeedRead tells the server which device it is, so the server knows the move was yours.

    If your server could keep your place but Share my place is off for this device, the library and the reader say so once, and tell you where to turn it on.

    Server problems read as plain sentences, like a password the server didn't accept or a server that isn't answering, and a page that failed to load can be tried again.

    A book in a series says so on its row and its page. Covers are kept on your device at the size they're shown, and downloads go straight to storage.

    A search for C++ now reaches the server as C++.
