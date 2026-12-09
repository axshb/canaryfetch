import std/[strutils, osproc, strformat, os, times, posix, appdirs, paths]
import news
import config

let cacheFilePath = $(appdirs.getCacheDir() / Path"canaryfetch/data.cache")
const pacmanLogPath = "/var/log/pacman.log"

proc getPendingUpdatesCount(): int =
  let (output, exitCode) = execCmdEx("checkupdates")
  # 0 = updates available, 2 = none available
  if exitCode == 0:
    let lines = output.strip().splitLines()
    return lines.len
  elif exitCode == 2:
    return 0
  else:
    raise newException(OSError, "Failed to check updates: " & output)

proc getLastUpgrade(): string =
  var content: string
  try:
    content = readfile(pacmanLogPath)
  except IOError as e:
    echo "Failed to read pacman log: ", e.msg

  # find last upgrade line of log and return timestamp
  var lastLine: string
  for line in content.splitLines():
    if "starting full system upgrade" in line:
      lastLine = line
  return lastLine[0 .. lastLine.find(']')]

proc writeToCache(time: string, count: int, news: seq[string]) =
  var data = &"{count} updates pending\nlast upgraded: {time}"
  for item in news:
    data.add(&"\nnews: {item}")
  createDir(cacheFilePath.parentDir)
  writeFile(cacheFilePath, data)

proc runCacheUpdate() =
  let rawUpgradeTime = getLastUpgrade()
  let lastUpgradeTime = rawUpgradeTime.strip(chars = {'[', ']'}).replace("T", " ").split('+')[0]
  var news: seq[string]
  try:
    news = getNewsSince(rawUpgradeTime)
  except CatchableError:
    discard
  let count = getPendingUpdatesCount()
  writeToCache(lastUpgradeTime, count, news)

proc readCache(): string =
  return readFile(cacheFilePath)

proc spawnRefresh() =
  if fork() == 0: # fork success code, child proc
    discard setsid() # detach from terminal
    let devnull = posix.open("/dev/null", O_WRONLY)
    discard dup2(devnull, 0)
    discard dup2(devnull, 1)
    discard dup2(devnull, 2)
    discard chdir("/")
    runCacheUpdate()
    exitnow(0)

when isMainModule:
  let colors = loadColors()
  if fileExists(cacheFilePath):
    let lastModified = getLastModificationTime(cacheFilePath)
    let age = getTime() - lastModified
    if age > initDuration(hours = 2):
      setLastModificationTime(cacheFilePath, getTime())
      spawnRefresh()
    for line in readCache().splitLines():
      if line.startsWith("news: "):
        let n = formatNews(line[6..^1])
        if n != "":
          echo paint(n, colors.warning)
      elif ": " in line:
        let parts = line.split(": ", maxsplit = 1)
        echo paint(parts[0] & ":", colors.key), " ", paint(parts[1], colors.value)
      else:
        let parts = line.split(' ', maxsplit = 1)
        echo paint(parts[0], colors.value), " ", paint(parts[1], colors.key)
  else:
    echo paint("No cached pacman data (first run). Re-run to see info.", colors.warning)
    spawnRefresh()
