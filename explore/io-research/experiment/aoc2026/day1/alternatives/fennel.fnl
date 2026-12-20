(local counts {})

(each id (string.gmatch (io.read "*a") "%S+")
  (local id (tonumber id))
  (tset counts id (+ 1 (or (. counts id) 0))))

(local ranked {})
(each [id count] (pairs counts)
  (table.insert ranked {:id id :count count}))

(table.sort ranked (fn [a b] (> a.count b.count)))
(print (* (. (ranked 1) :id) (. (ranked 2) :id) (. (ranked 3) :id)))
