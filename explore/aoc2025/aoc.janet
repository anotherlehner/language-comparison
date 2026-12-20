(def *directions* {"L" -1 "R" 1})
(def *err* (file/stderr))

(defn parse-line [line]
  (def line (string/trim line))
  (def d (get *directions* (string/slice line 0 1)))
  (def n (scan-number (string/slice line 1)))
  (if (or (< (length line) 2) (nil? d) (nil? n))
    (error (string/format "Invalid input line: %s" line)))
  (tuple d n))

(defn load-file [path]
  (try
    (->> (os/slurp path)
         (string/split-lines)
         (map string/trim)
         (filter (fn [s] (not= "" s)))
         (map parse-line)
         (array/to-tuple))
    ([e]
     (file/write *err* (string/format "An unexpected error occurred: %s\n" (os/message e)))
     nil)))

(defn enter-combination [turns]
  (def result
    (reduce
      (fn [[s pz] [sign num]]
        (def final-s (math/mod (+ s (* sign num)) 100))
        (def final-s (if (neg? final-s) (+ final-s 100) final-s))
        (tuple final-s (if (zero? final-s) (inc pz) pz)))
      turns
      (tuple 50 0)))
  (prn (string/format "Scale: %d, passed zero: %d times." (result 0) (result 1))))

(defn main []
  (def turns (load-file "input.txt"))
  (if (not-empty turns)
    (prn "Starting combination entry..." (enter-combination turns))
    (prn "The resulting list is empty.")))

(main)