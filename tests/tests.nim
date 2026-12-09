import std/[unittest, times, strutils]
import ../news
import ../config

const feed = """<?xml version="1.0" encoding="utf-8"?>
<rss version="2.0"><channel>
<item><title>newest</title><pubDate>Mon, 08 Dec 2026 10:00:00 +0000</pubDate></item>
<item><title>middle</title><pubDate>Fri, 05 Dec 2026 10:00:00 +0000</pubDate></item>
<item><title>oldest</title><pubDate>Mon, 01 Dec 2026 10:00:00 +0000</pubDate></item>
</channel></rss>"""

proc utc(s: string): DateTime =
  parse(s, "yyyy-MM-dd HH:mm", utc())

suite "news":
  test "returns every item since the upgrade, newest first":
    check newsSince(feed, utc("2026-12-02 00:00")) == @[
      "Mon, 08 Dec 2026 10:00:00 +0000|newest",
      "Fri, 05 Dec 2026 10:00:00 +0000|middle",
    ]

  test "nothing new since the upgrade":
    check newsSince(feed, utc("2026-12-09 00:00")).len == 0

  test "item posted at the exact upgrade time is not new":
    check newsSince(feed, utc("2026-12-08 10:00")).len == 0

  test "formats age in days and hours":
    let threeDays = (now() - 3.days - 1.hours).format(rssDateFormat)
    check formatNews(threeDays & "|foo") == "⚠ arch news (3d ago): \"foo\""
    let fiveHours = (now() - 5.hours - 1.minutes).format(rssDateFormat)
    check formatNews(fiveHours & "|foo").startsWith("⚠ arch news (5h ago)")

  test "empty cache line prints nothing":
    check formatNews("") == ""

suite "colors":
  test "maps names to ansi codes":
    check ansiCode("red", "33") == "31"
    check ansiCode(" Bright_Cyan ", "33") == "96"
    check ansiCode("none", "33") == ""

  test "unknown names fall back":
    check ansiCode("purple", "33") == "33"
    check ansiCode("bright_purple", "33") == "33"
