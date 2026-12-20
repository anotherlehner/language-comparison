import std/os/file
import std/os/path
import std/text/parse

fun main()
  read-text-file("ids.txt".path)
    .split("\n")
    .filter(fn(line) line != "")
    .map(fn(line) parse-int(line).default(0))
    .foldl(map(), fn(m, id) m[id := m.get(id, 0) + 1])
    .to-list
    .sort-by(fn((_, n)) ~n)
    .take(3)
    .foldl(1, fn(acc, (id, _)) acc * id)
    .println
