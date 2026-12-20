(def signs {"L" -1 "R" 1})

(defn parse-line [raw]
  (def line (string/trim raw))
  (when (< (length line) 2) (error (string "Input line too short: " line)))
  (def [code num] [(string/slice line 0 1) (scan-number (string/slice line 1))])
  (when (or (nil? num) (not= (% num 1) 0)) (error (string "Could not parse number from line: " line)))
  (def sign (signs code))
  (when (nil? sign) (error (string "Invalid direction code '" code "'. Expected 'L' or 'R'.")))
  [sign num])

(defn enter-combination [turns]
  (var [scale zeros] [50 0])
  (each [sign num] turns
    (set scale (mod (+ scale (* sign num)) 100))
    (when (= scale 0) (++ zeros)))
  (printf "Scale: %d, passed zero: %d times." scale zeros))

(try
  (let [turns (->> (slurp "input2.txt") (string/split "\n") (filter |(not= (string/trim $) "")) (map parse-line))]
    (if (empty? turns) (print "The resulting list is empty.")
      (do (print "Starting combination entry...") (enter-combination turns))))
  ([err] (eprint err)))