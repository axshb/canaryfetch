import std/[osproc, strutils, strformat, times, xmlparser, xmltree]

const newsUrl = "https://archlinux.org/feeds/news/"
const rssDateFormat = "ddd, dd MMM yyyy HH:mm:ss ZZZ"

proc getNewsSince*(lastUpgrade: string): string =
  # pacman log timestamp, e.g. [2026-12-02T06:10:20+1100]
  let since = parse(lastUpgrade.strip(chars = {'[', ']'}), "yyyy-MM-dd'T'HH:mm:ssZZZ")

  let (output, exitCode) = execCmdEx("curl -fsS --max-time 10 " & newsUrl)
  if exitCode != 0:
    raise newException(OSError, "Failed to fetch arch news: " & output)

  # feed is newest first, so first item after last upgrade is the newest one
  for item in parseXml(output).findAll("item"):
    let pubDate = item.child("pubDate").innerText
    if parse(pubDate, rssDateFormat) > since:
      return pubDate & "|" & item.child("title").innerText
  return ""

proc formatNews*(cached: string): string =
  if cached == "":
    return ""

  # cached is pubDate|title
  let parts = cached.split('|', maxsplit = 1)
  let age = now() - parse(parts[0], rssDateFormat)

  var ago: string
  if age.inDays > 0:
    ago = &"{age.inDays}d ago"
  elif age.inHours > 0:
    ago = &"{age.inHours}h ago"
  else:
    ago = "just now"
  return &"⚠ arch news ({ago}): \"{parts[1]}\""
