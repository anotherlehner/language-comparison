(def counts @{})
(def input (file/read (file/open "/dev/stdin" :read) :all))

(each token (string/split input "\n")
  (when (not (= token ""))
    (def id (scan-number token))
    (put counts id (+ 1 (get counts id 0)))))

(def ranked
  (sort-by (fn [[_ count]] (- count)) (pairs counts)))

(print (* (get (ranked 0) 0)
          (get (ranked 1) 0)
          (get (ranked 2) 0)))
