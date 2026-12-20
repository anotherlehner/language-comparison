(defn parse-line [line]
  (let [line (.trim line)
        d (get {"L" -1 "R" 1} (str (first line)))
        n (js/parseInt (subs line 1) 10)]
    (when (or (< (count line) 2) (nil? d) (js/isNaN n))
      (throw (js/Error. (str "Invalid input line: " line))))
    [d n]))

(defn load-input-file [path]
  (try
    (let [fs (js/require "fs")
          data (.readFileSync fs path "utf8")]
      (->> data
           (clojure.string/split-lines)
           (map #(.trim %))
           (filter not-empty)
           (map parse-line)
           doall))
    (catch js/Error e
      (js/console.error "An unexpected error occurred:" (.-message e))
      nil)))

(defn enter-combination [turns]
  (let [[scale passed-zero]
        (reduce
          (fn [[s pz] [sign num]]
            (let [new-s (mod (+ s (* sign num)) 100)
                  final-s (if (neg? new-s) (+ new-s 100) new-s)
                  new-pz (if (zero? final-s) (inc pz) pz)]
              [final-s new-pz]))
          [50 0]
          turns)]
    (println (str "Scale: " scale ", passed zero: " passed-zero " times."))))

(defn main []
  (let [turns (load-input-file "input.txt")]
    (if (seq turns)
      (do (println "Starting combination entry...") (enter-combination turns))
      (println "The resulting list is empty."))))

(main)