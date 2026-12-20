import os

proc listCurrentDirectory() =
  try:
    let cwd = getCurrentDir()
    echo "--- Contents of Current Directory: ", cwd, " ---"

    for entryName in listDir(cwd):
      if entryName == "." or entryName == "..":
        continue

      let fullPath = joinPath(cwd, entryName)
      var entryType: string

      if isDir(fullPath):
        entryType = "Directory"
      elif isFile(fullPath):
        entryType = "File"
      else:
        entryType = "Other"

      echo entryType, ": ", entryName

  except:
    echo "ERROR: Could not read the current directory contents."
    echo "Details: ", getCurrentExceptionMsg()

listCurrentDirectory()