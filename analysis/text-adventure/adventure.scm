(import (scheme base)
        (scheme read)
        (scheme write)
        (scheme file)
        (scheme char)
        (scheme case-lambda))

;;; --- Minimal JSON Parser for data.json ---

(define (json-skip-ws port)
  (let loop ()
    (let ((c (peek-char port)))
      (when (and (char? c) (char-whitespace? c))
        (read-char port)
        (loop)))))

(define (json-expect-char port expected)
  (let ((c (read-char port)))
    (unless (and (char? c) (char=? c expected))
      (error "Invalid JSON: expected char" expected c))))

(define (json-read-string port)
  (json-expect-char port #\")
  (let loop ((chars '()))
    (let ((c (read-char port)))
      (when (eof-object? c)
        (error "Unterminated JSON string"))
      (cond
        ((char=? c #\")
         (list->string (reverse chars)))
        ((char=? c #\\)
         (let ((esc (read-char port)))
           (when (eof-object? esc)
             (error "Unterminated JSON escape"))
           (let ((mapped
                  (case esc
                    ((#\" #\\ #\/) esc)
                    ((#\n) #\newline)
                    ((#\r) #\return)
                    ((#\t) #\tab)
                    ((#\b) #\backspace)
                    ((#\f) #\page)
                    (else esc))))
             (loop (cons mapped chars)))))
        (else
         (loop (cons c chars)))))))

(define (json-read-number port)
  (let loop ((chars '()))
    (let ((c (peek-char port)))
      (if (and (char? c)
               (or (char-numeric? c)
                   (memv c '(#\- #\+ #\. #\e #\E))))
          (loop (cons (read-char port) chars))
          (let ((num (string->number (list->string (reverse chars)))))
            (if num num (error "Invalid JSON number")))))))

(define (json-read-literal port expected val)
  (let loop ((chars (string->list expected)))
    (unless (null? chars)
      (let ((c (read-char port)))
        (unless (and (char? c) (char=? c (car chars)))
          (error "Invalid JSON literal" expected)))
      (loop (cdr chars))))
  val)

(define (json-read-array port)
  (json-expect-char port #\[)
  (json-skip-ws port)
  (if (and (char? (peek-char port)) (char=? (peek-char port) #\]))
      (begin (read-char port) '())
      (let loop ((items '()))
        (let* ((val (json-read-value port))
               (next-items (cons val items)))
          (json-skip-ws port)
          (let ((c (read-char port)))
            (cond
              ((and (char? c) (char=? c #\,))
               (loop next-items))
              ((and (char? c) (char=? c #\]))
               (reverse next-items))
              (else
               (error "Invalid JSON array separator" c))))))))

(define (json-read-object port)
  (json-expect-char port #\{)
  (json-skip-ws port)
  (if (and (char? (peek-char port)) (char=? (peek-char port) #\}))
      (begin (read-char port) '())
      (let loop ((pairs '()))
        (json-skip-ws port)
        (let ((key (json-read-string port)))
          (json-skip-ws port)
          (json-expect-char port #\:)
          (let* ((val (json-read-value port))
                 (next-pairs (cons (cons key val) pairs)))
            (json-skip-ws port)
            (let ((c (read-char port)))
              (cond
                ((and (char? c) (char=? c #\,))
                 (loop next-pairs))
                ((and (char? c) (char=? c #\}))
                 (reverse next-pairs))
                (else
                 (error "Invalid JSON object separator" c)))))))))

(define (json-read-value port)
  (json-skip-ws port)
  (let ((c (peek-char port)))
    (when (eof-object? c)
      (error "Unexpected EOF in JSON"))
    (cond
      ((char=? c #\{) (json-read-object port))
      ((char=? c #\[) (json-read-array port))
      ((char=? c #\") (json-read-string port))
      ((char=? c #\t) (json-read-literal port "true" #t))
      ((char=? c #\f) (json-read-literal port "false" #f))
      ((char=? c #\n) (json-read-literal port "null" '()))
      ((or (char=? c #\-) (char-numeric? c)) (json-read-number port))
      (else (error "Unexpected JSON character" c)))))

(define (load-data)
  (call-with-input-file "data.json" json-read-value))

;;; --- String & List Helpers ---

(define (read-line-str)
  (let loop ((chars '()))
    (let ((c (read-char)))
      (cond
        ((eof-object? c)
         (if (null? chars)
             (eof-object)
             (list->string (reverse chars))))
        ((char=? c #\newline)
         (list->string (reverse chars)))
        ((char=? c #\return)
         (when (and (char? (peek-char)) (char=? (peek-char) #\newline))
           (read-char))
         (list->string (reverse chars)))
        (else
         (loop (cons c chars)))))))

(define (string-trim-ws str)
  (let* ((len (string-length str))
         (start
          (let loop ((i 0))
            (if (and (< i len) (char-whitespace? (string-ref str i)))
                (loop (+ i 1))
                i)))
         (end
          (let loop ((i len))
            (if (and (> i start) (char-whitespace? (string-ref str (- i 1))))
                (loop (- i 1))
                i))))
    (substring str start end)))

(define (string-split-ws str)
  (let ((len (string-length str)))
    (let outer ((i 0) (words '()))
      (cond
        ((>= i len) (reverse words))
        ((char-whitespace? (string-ref str i)) (outer (+ i 1) words))
        (else
         (let inner ((j (+ i 1)))
           (if (and (< j len) (not (char-whitespace? (string-ref str j))))
               (inner (+ j 1))
               (outer j (cons (substring str i j) words)))))))))

(define (string-join-sep items sep)
  (if (null? items)
      ""
      (let loop ((rest (cdr items)) (acc (car items)))
        (if (null? rest)
            acc
            (loop (cdr rest) (string-append acc sep (car rest)))))))

(define (string-replace-all str target replacement)
  (let ((t-len (string-length target))
        (s-len (string-length str)))
    (if (zero? t-len)
        str
        (let loop ((i 0) (parts '()))
          (cond
            ((> (+ i t-len) s-len)
             (string-append-all (reverse (cons (substring str i s-len) parts))))
            ((string=? (substring str i (+ i t-len)) target)
             (loop (+ i t-len) (cons replacement parts)))
            (else
             (let next-char ((k i) (acc '()))
               (if (or (> (+ k t-len) s-len)
                       (string=? (substring str k (+ k t-len)) target))
                   (let ((chunk (list->string (reverse acc))))
                     (loop k (cons chunk parts)))
                   (next-char (+ k 1) (cons (string-ref str k) acc))))))))))

(define (string-append-all parts)
  (apply string-append parts))

(define (title-case-word w)
  (let ((len (string-length w)))
    (if (zero? len)
        ""
        (string-append
         (string (char-upcase (string-ref w 0)))
         (string-downcase (substring w 1 len))))))

(define (title-case-words str)
  (string-join-sep (map title-case-word (string-split-ws str)) " "))

(define (alist-get alist key . default)
  (let ((entry (assoc key alist)))
    (if entry
        (cdr entry)
        (if (pair? default) (car default) #f))))

(define (alist-set alist key val)
  (let loop ((rest alist) (acc '()) (found? #f))
    (cond
      ((null? rest)
       (if found?
           (reverse acc)
           (reverse (cons (cons key val) acc))))
      ((equal? (caar rest) key)
       (loop (cdr rest) (cons (cons key val) acc) #t))
      (else
       (loop (cdr rest) (cons (car rest) acc) found?)))))

(define (remove-first lst target)
  (let loop ((rest lst) (acc '()) (removed? #f))
    (cond
      ((null? rest) (values (reverse acc) removed?))
      ((and (not removed?) (equal? (car rest) target))
       (loop (cdr rest) acc #t))
      (else
       (loop (cdr rest) (cons (car rest) acc) removed?)))))

;;; --- Game Logic ---

(define (exit-order rooms)
  (map
   (lambda (room-pair)
     (let* ((room-name (car room-pair))
            (room-alist (cdr room-pair))
            (exits (alist-get room-alist "exits" '()))
            (dirs
             (let loop ((candidates '("north" "south" "east" "west")) (found '()))
               (if (null? candidates)
                   (reverse found)
                   (let ((d (car candidates)))
                     (if (assoc d exits)
                         (loop (cdr candidates) (cons d found))
                         (loop (cdr candidates) found)))))))
       (cons room-name dirs)))
   rooms))

(define (new-game)
  (let* ((data (load-data))
         (rooms (alist-get data "rooms" '()))
         (messages (alist-get data "messages" '()))
         (start (alist-get data "start" "")))
    (list (cons 'data data)
          (cons 'rooms rooms)
          (cons 'messages messages)
          (cons 'order (exit-order rooms))
          (cons 'current start)
          (cons 'inventory '())
          (cons 'running #t))))

(define (state-get state k . default)
  (let ((entry (assq k state)))
    (if entry
        (cdr entry)
        (if (pair? default) (car default) #f))))

(define (state-set! state k val)
  (let loop ((rest state))
    (unless (null? rest)
      (if (eq? (caar rest) k)
          (set-cdr! (car rest) val)
          (loop (cdr rest))))))

(define (room-get room k . default)
  (apply alist-get room k default))

(define (room-set! room k val)
  (let loop ((rest room))
    (cond
      ((null? rest)
       (error "Room key not found" k))
      ((string=? (caar rest) k)
       (set-cdr! (car rest) val))
      (else
       (loop (cdr rest))))))

(define say
  (case-lambda
    ((state key) (say state key ""))
    ((state key value)
     (let* ((messages (state-get state 'messages '()))
            (msg (alist-get messages key ""))
            (val-str (if (string? value)
                         value
                         (if (boolean? value)
                             (if value "#t" "#f")
                             (if (null? value)
                                 ""
                                 (number->string value))))))
       (display (string-replace-all msg "{}" val-str))
       (newline)))))

(define (status state)
  (let* ((rooms (state-get state 'rooms '()))
         (current (state-get state 'current ""))
         (room (alist-get rooms current '()))
         (order (state-get state 'order '()))
         (ordered-exits (alist-get order current '()))
         (items (room-get room "items" '())))
    (display (make-string 50 #\-))
    (newline)
    (say state "location" current)
    (display (room-get room "description" ""))
    (newline)
    (when (> (length ordered-exits) 0)
      (say state "exits" (string-join-sep ordered-exits ", ")))
    (when (> (length items) 0)
      (say state "items" (string-join-sep items ", ")))
    (display (make-string 50 #\-))
    (newline)))

(define (set-exit! state current room exits direction target)
  (let* ((order (state-get state 'order '()))
         (room-order (alist-get order current '()))
         (next-order (if (assoc direction exits)
                         room-order
                         (append room-order (list direction))))
         (next-exits (alist-set exits direction target)))
    (state-set! state 'order (alist-set order current next-order))
    (room-set! room "exits" next-exits)))

(define (won? state)
  (let ((data (state-get state 'data '())))
    (string=? (state-get state 'current "")
              (alist-get data "treasure_room" ""))))

(define (check-win state)
  (when (won? state)
    (say state "game_over")
    (say state "win")))

(define (move state direction)
  (let* ((rooms (state-get state 'rooms '()))
         (current (state-get state 'current ""))
         (room (alist-get rooms current '()))
         (exits (room-get room "exits" '()))
         (inventory (state-get state 'inventory '()))
         (check-win? #f))
    (cond
      ((and (string=? current "Entrance Hall") (string=? direction "east"))
       (if (member "Old Key" inventory)
           (begin
             (say state "door_opens")
             (set-exit! state current room exits direction "Storage Room")
             (state-set! state 'current "Storage Room"))
           (say state "door_sealed")))
      ((and (string=? current "Storage Room")
            (member "Machete" inventory)
            (member "Old Key" inventory)
            (not (assoc "Treasure Chamber" exits)))
       (say state "chest_opens")
       (set-exit! state current room exits "east" "Treasure Chamber")
       (if (string=? direction "east")
           (begin
             (state-set! state 'current "Treasure Chamber")
             (set! check-win? #t))
           (say state "path_open")))
      ((assoc direction exits)
       => (lambda (entry)
            (state-set! state 'current (cdr entry))
            (set! check-win? #t)))
      (else
       (say state "cannot_go" direction)))
    (when check-win?
      (check-win state))))

(define (transfer-item state action words)
  (let* ((name (title-case-words (string-join-sep (cdr words) " ")))
         (dropping? (string=? action "drop"))
         (rooms (state-get state 'rooms '()))
         (current (state-get state 'current ""))
         (room (alist-get rooms current '()))
         (room-items (room-get room "items" '()))
         (inv-items (state-get state 'inventory '())))
    (if dropping?
        (let-values (((next-inv found?) (remove-first inv-items name)))
          (if found?
              (begin
                (state-set! state 'inventory next-inv)
                (room-set! room "items" (append room-items (list name)))
                (say state "dropped" name))
              (say state "not_carrying" name)))
        (let-values (((next-room found?) (remove-first room-items name)))
          (if found?
              (begin
                (room-set! room "items" next-room)
                (state-set! state 'inventory (append inv-items (list name)))
                (say state "picked_up" name))
              (say state "no_item" name))))))

(define (show-inventory state)
  (let ((inv (state-get state 'inventory '())))
    (if (null? inv)
        (say state "inventory_empty")
        (say state "inventory" (string-join-sep inv ", ")))))

(define (handle-command state input)
  (let* ((words (string-split-ws (string-downcase input)))
         (action (if (null? words) #f (car words))))
    (cond
      ((not action) (if #f #f))
      ((or (string=? action "quit") (string=? action "exit"))
       (say state "quit")
       (state-set! state 'running #f))
      ((string=? action "go")
       (if (>= (length words) 2)
           (move state (cadr words))
           (say state "go_where")))
      ((or (string=? action "get")
           (string=? action "take")
           (string=? action "drop"))
       (if (< (length words) 2)
           (say state (if (string=? action "drop") "drop_what" "get_what"))
           (transfer-item state action words)))
      ((string=? action "look")
       (status state))
      ((or (string=? action "inventory") (string=? action "i"))
       (show-inventory state))
      ((string=? action "help")
       (say state "help"))
      (else
       (say state "unknown" input)))))

(define (run state)
  (say state "welcome")
  (say state "goal")
  (let ((messages (state-get state 'messages '())))
    (let loop ()
      (when (and (state-get state 'running #f) (not (won? state)))
        (status state)
        (display (alist-get messages "prompt" "> "))
        (flush-output-port)
        (let ((line (read-line-str)))
          (if (eof-object? line)
              (state-set! state 'running #f)
              (begin
                (handle-command state (string-trim-ws line))
                (loop))))))))

(run (new-game))