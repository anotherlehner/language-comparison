;; Parse an input line like "L68" or "R48" into a signed offset
(fn parse-instruction [line]
  (let [(dir dist) (line:match "([LR])(%d+)")]
    (when (and dir dist)
      (let [steps (tonumber dist)]
        (if (= dir "R") steps (- steps))))))

;; Parse the full input file into a sequential table of integer steps
(fn load-instructions [filename]
  (icollect [line (io.lines filename)]
    (parse-instruction line)))

;; Part 1: Count times the dial stops on 0 after a full rotation instruction
(fn solve-part-1 [instructions]
  (let [(_ hits) (accumulate [(dial 50) (hits 0)]
                             [_ step (ipairs instructions)]
                   (let [new-dial (% (+ dial step) 100)
                         ;; Lua's % operator on negative numbers wraps correctly!
                         normalized-dial (if (< new-dial 0) (+ new-dial 100) new-dial)
                         new-hits (if (= normalized-dial 0) (+ hits 1) hits)]
                     (values normalized-dial new-hits)))]
    hits))

;; Part 2: Simulate step-by-step clicks and count every time dial touches 0
(fn solve-part-2 [instructions]
  (var dial 50)
  (var zero-passes 0)
  (each [_ step (ipairs instructions)]
    (let [dir (if (> step 0) 1 -1)
          clicks (math.abs step)]
      (for [_ 1 clicks]
        (set dial (% (+ dial dir) 100))
        (when (< dial 0) (set dial (+ dial 100)))
        (when (= dial 0)
          (set zero-passes (+ zero-passes 1))))))
  zero-passes)

;; --- Entry Point ---
(let [filename (or (. arg 1) "input.txt")
      instructions (load-instructions filename)]
  (print (.. "Part 1 (Stopping on 0): " (solve-part-1 instructions)))
  (print (.. "Part 2 (Touching 0):   " (solve-part-2 instructions))))