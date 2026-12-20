(ns list-files
  (:require [cljs.nodejs :as node]))

(def fs (node/require "fs"))
(def process (node/require "process"))

(defn list-files-async []
  (let [current-dir (.cwd process)]
    (println (str "--- Contents of Current Directory (" current-dir "): ---"))
    
    (.readdir fs current-dir
      (fn [err files]
        (if err
          (println (str "ERROR listing directory: " err))
          (do
            (doseq [file files]
              (println file))
            (println "------------------------------------")))))))

(list-files-async)
