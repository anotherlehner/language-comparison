(defn parse-line [line]
  (let [line (.trim line)
        d (get {"L" -1 "R" 1} (str (first line)))
        n (parse-long (subs line 1))]
    (when (or (< (count line) 2) (nil? d) (nil? n))
      (throw (ex-info (str "Invalid input line: " line) {:line line})))
    [d n]))

(defn load-input-file [path]
  (try (->> (slurp path)
         (clojure.string/split-lines)
         (map #(.trim %))
         (filter not-empty)
         (map parse-line)
         doall)
    (catch Exception e
      (binding [*out* *err*] (println "An unexpected error occurred:" (.getMessage e))) nil)))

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
    (println (format "Scale: %d, passed zero: %d times." scale passed-zero))))

(defn main []
  (let [turns (load-input-file "input.txt")]
    (if (seq turns)
      (do (println "Starting combination entry...") (enter-combination turns))
      (println "The resulting list is empty."))))

(main)