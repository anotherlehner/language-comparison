#!/usr/bin/env bb

(require '[babashka.fs :as fs])

(def current-dir (System/getProperty "user.dir"))

(println "--- Contents of Current Directory (" current-dir "): ---")

(let [contents (fs/list-dir current-dir)]
  (if (empty? contents)
    (println "The current directory is empty.")
    (doseq [item contents]
      (println (str item)))))

(println "------------------------------------")
