(import os)
(import fs)

(def process os)

(defn list-files-async []
  (def current-dir (process/cwd))
  (print (string "--- Contents of Current Directory (" current-dir "): ---"))

  (fs/read-dir-async current-dir
    (fn [err files]
      (if err
        (print (string "ERROR listing directory: " err))
        (let [filtered-files (filter |(not (in $ (array "." ".."))) files)]
          (each file filtered-files
            (print file))
          (print "------------------------------------"))))))

(list-files-async)