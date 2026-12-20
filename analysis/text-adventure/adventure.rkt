#lang racket

(require json
         srfi/13)

(define (load-data)
  (call-with-input-file "data.json"
    (lambda (in)
      (read-json in))))

(define (exit-order rooms)
  (define order (make-hasheq))
  (for ([(room-name room) (in-hash rooms)])
    (define exits (hash-ref room 'exits))
    (define directions
      (for/list ([dir '("north" "south" "east" "west")]
                 #:when (hash-has-key? exits (string->symbol dir)))
        dir))
    (hash-set! order exits directions))
  order)

(define (new-game)
  (define data (load-data))
  (define rooms (hash-ref data 'rooms))
  (make-hasheq
   `((data . ,data)
     (rooms . ,rooms)
     (messages . ,(hash-ref data 'messages))
     (order . ,(exit-order rooms))
     (current . ,(hash-ref data 'start))
     (inventory . ())
     (running . #t))))

(define (say state key [value ""])
  (define messages (hash-ref state 'messages))
  (define msg (hash-ref messages key ""))
  (define replacement (if (and value (non-empty-string? (format "~a" value)))
                          (format "~a" value)
                          ""))
  (displayln (string-replace msg "{}" replacement)))

(define (status state)
  (define rooms (hash-ref state 'rooms))
  (define current (hash-ref state 'current))
  (define room (hash-ref rooms (string->symbol current)))
  (define exits (hash-ref room 'exits))
  (define ordered-exits (hash-ref (hash-ref state 'order) exits '()))
  (define items (hash-ref room 'items '()))
  (displayln (make-string 50 #\-))
  (say state 'location current)
  (displayln (hash-ref room 'description))
  (when (> (length ordered-exits) 0)
    (say state 'exits (string-join ordered-exits ", ")))
  (when (> (length items) 0)
    (say state 'items (string-join items ", ")))
  (displayln (make-string 50 #\-)))

(define (set-exit! state exits direction target)
  (define dir-sym (string->symbol direction))
  (define order (hash-ref state 'order))
  (unless (hash-has-key? exits dir-sym)
    (hash-set! order exits (append (hash-ref order exits '()) (list direction))))
  (hash-set! exits dir-sym target))

(define (won? state)
  (define data (hash-ref state 'data))
  (equal? (hash-ref state 'current)
          (hash-ref data 'treasure_room)))

(define (check-win state)
  (when (won? state)
    (say state 'game_over)
    (say state 'win)))

(define (move state direction)
  (define rooms (hash-ref state 'rooms))
  (define current (hash-ref state 'current))
  (define room (hash-ref rooms (string->symbol current)))
  (define exits (hash-ref room 'exits))
  (define inventory (hash-ref state 'inventory))
  (define dir-sym (string->symbol direction))
  (define check-win? #f)

  (cond
    [(and (equal? current "Entrance Hall") (equal? direction "east"))
     (if (member "Old Key" inventory)
         (begin
           (say state 'door_opens)
           (set-exit! state exits direction "Storage Room")
           (hash-set! state 'current "Storage Room"))
         (say state 'door_sealed))]

    [(and (equal? current "Storage Room")
          (member "Machete" inventory)
          (member "Old Key" inventory)
          (not (hash-has-key? exits '|Treasure Chamber|)))
     (say state 'chest_opens)
     (set-exit! state exits "east" "Treasure Chamber")
     (if (equal? direction "east")
         (begin
           (hash-set! state 'current "Treasure Chamber")
           (set! check-win? #t))
         (say state 'path_open))]

    [(hash-has-key? exits dir-sym)
     (hash-set! state 'current (hash-ref exits dir-sym))
     (set! check-win? #t)]

    [else
     (say state 'cannot_go direction)])

  (when check-win?
    (check-win state)))

(define (title-case-words str)
  (string-join
   (for/list ([w (in-list (string-split str))])
     (string-titlecase (string-downcase w)))
   " "))

(define (remove-first lst target)
  (let loop ([rest lst] [acc '()] [removed? #f])
    (cond
      [(null? rest) (values (reverse acc) removed?)]
      [(and (not removed?) (equal? (car rest) target))
       (loop (cdr rest) acc #t)]
      [else
       (loop (cdr rest) (cons (car rest) acc) removed?)])))

(define (transfer-item state action words)
  (define raw-name (string-join (cdr words) " "))
  (define name (title-case-words raw-name))
  (define dropping? (equal? action "drop"))
  (define rooms (hash-ref state 'rooms))
  (define current (hash-ref state 'current))
  (define room (hash-ref rooms (string->symbol current)))
  (define room-items (hash-ref room 'items '()))
  (define inv-items (hash-ref state 'inventory))

  (if dropping?
      (let-values ([(next-inv found?) (remove-first inv-items name)])
        (if found?
            (begin
              (hash-set! state 'inventory next-inv)
              (hash-set! room 'items (append room-items (list name)))
              (say state 'dropped name))
            (say state 'not_carrying name)))
      (let-values ([(next-room found?) (remove-first room-items name)])
        (if found?
            (begin
              (hash-set! room 'items next-room)
              (hash-set! state 'inventory (append inv-items (list name)))
              (say state 'picked_up name))
            (say state 'no_item name)))))

(define (show-inventory state)
  (define inv (hash-ref state 'inventory))
  (if (null? inv)
      (say state 'inventory_empty)
      (say state 'inventory (string-join inv ", "))))

(define (handle-command state input)
  (define words (string-split (string-downcase input)))
  (define action (if (null? words) #f (car words)))
  (cond
    [(not action) (void)]
    [(or (equal? action "quit") (equal? action "exit"))
     (say state 'quit)
     (hash-set! state 'running #f)]
    [(equal? action "go")
     (if (>= (length words) 2)
         (move state (cadr words))
         (say state 'go_where))]
    [(or (equal? action "get") (equal? action "take") (equal? action "drop"))
     (if (< (length words) 2)
         (say state (if (equal? action "drop") 'drop_what 'get_what))
         (transfer-item state action words))]
    [(equal? action "look")
     (status state)]
    [(or (equal? action "inventory") (equal? action "i"))
     (show-inventory state)]
    [(equal? action "help")
     (say state 'help)]
    [else
     (say state 'unknown input)]))

(define (run state)
  (say state 'welcome)
  (say state 'goal)
  (define messages (hash-ref state 'messages))
  (let loop ()
    (when (and (hash-ref state 'running) (not (won? state)))
      (status state)
      (display (hash-ref messages 'prompt "> "))
      (flush-output)
      (define line (read-line))
      (if (eof-object? line)
          (hash-set! state 'running #f)
          (begin
            (handle-command state (string-trim line))
            (loop))))))

(run (new-game))