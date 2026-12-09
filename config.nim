import std/[parsecfg, os, appdirs, paths, strutils, terminal]

const colorNames = ["black", "red", "green", "yellow", "blue", "magenta", "cyan", "white"]

proc ansiCode*(name, fallback: string): string =
  let name = name.strip().toLowerAscii()
  if name == "none":
    return ""

  # 30-37 normal, 90-97 bright
  if name.startsWith("bright_"):
    let i = colorNames.find(name[7 .. ^1])
    if i >= 0:
      return $(90 + i)
  else:
    let i = colorNames.find(name)
    if i >= 0:
      return $(30 + i)
  return fallback

proc loadColors*(): tuple[key, value, warning: string] =
  # defaults: key blue, value terminal default, warning yellow
  result = (key: "34", value: "", warning: "33")

  # plain text when piped or when the user opted out
  if getEnv("NO_COLOR") != "" or not isatty(stdout):
    return ("", "", "")

  let configPath = $(appdirs.getConfigDir() / Path"canaryfetch/config.ini")
  if not fileExists(configPath):
    return result

  var cfg: Config
  try:
    cfg = loadConfig(configPath)
  except CatchableError:
    return result
  result.key = ansiCode(cfg.getSectionValue("colors", "key"), result.key)
  result.value = ansiCode(cfg.getSectionValue("colors", "value"), result.value)
  result.warning = ansiCode(cfg.getSectionValue("colors", "warning"), result.warning)
  return result

proc paint*(text, color: string): string =
  if color == "":
    return text
  return "\e[" & color & "m" & text & "\e[0m"
