(local signs {:L -1 :R 1})

(fn parse-line [raw]
  (local line (raw:match "^%s*(.-)%s*$"))
  (when (< (# line) 2) (error (.. "Input line too short: " line)))
  (local (code num) (values (line:sub 1 1) (tonumber (line:sub 2))))
  (when (or (not num) (not= (% num 1) 0)) (error (.. "Could not parse number from line: " line)))
  (local sign (. signs code))
  (when (not sign) (error (.. "Invalid direction code '" code "'. Expected 'L' or 'R'.")))
  [sign num])

(fn enter-combination [turns]
  (var (scale zeros) (values 50 0))
  (each [_ [sign num] (ipairs turns)]
    (set scale (% (+ (% (+ scale (* sign num)) 100) 100) 100))
    (when (= scale 0) (set zeros (+ zeros 1))))
  (print (string.format "Scale: %d, passed zero: %d times." scale zeros)))

(let [(ok res) (pcall #(icollect [l (io.lines "input2.txt")] (when (l:match "%S") (parse-line l))))]
  (if (not ok) (io.stderr:write (.. (tostring res) "\n"))
      (= (# res) 0) (print "The resulting list is empty.")
      (do (print "Starting combination entry...") (enter-combination res))))