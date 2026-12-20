(load "lib/common-lisp/.qlot/setup.lisp")
(ql:quickload "com.inuoe.jzon" :silent t)

(defun field (object key)
  (gethash key object))

(defun (setf field) (value object key)
  (setf (gethash key object) value))

(defun ordered-exits (exits)
  (loop for direction in '("north" "south" "east" "west")
        when (field exits direction) collect direction))

(defun normalize-json-value (value)
  (cond ((hash-table-p value)
         (maphash (lambda (key element)
                    (setf (gethash key value) (normalize-json-value element)))
                  value)
         value)
        ((and (vectorp value) (not (stringp value)))
         (loop for element across value collect (normalize-json-value element)))
        (t value)))

(defun join (strings)
  (format nil "~{~a~^, ~}" strings))

(defun words (s)
  (loop with start = nil
        for i from 0 to (length s)
        for whitespace = (or (= i (length s))
                             (find (char s i) '(#\Space #\Tab #\Newline #\Return #\Page)))
        when (and (not whitespace) (null start)) do (setf start i)
        when (and whitespace start) collect (prog1 (subseq s start i) (setf start nil))))

(defun title-item (s)
  (let ((previous nil))
    (map 'string
         (lambda (c)
           (prog1 (if previous (char-downcase c) (char-upcase c))
             (setf previous (char/= (char-downcase c) (char-upcase c)))))
         s)))

(defun replace-placeholders (s value)
  (with-output-to-string (out)
    (loop with start = 0
          for pos = (search "{}" s :start2 start)
          do (write-string s out :start start :end pos)
          if pos do (write-string value out) (setf start (+ pos 2))
          else do (return))))

(defstruct game
  rooms
  messages
  current
  treasure
  (inventory nil)
  (active t))

(defun load-game (pathname)
  (with-open-file (stream pathname :external-format :utf-8)
    (normalize-json-value (com.inuoe.jzon:parse stream))))

(defun say (game key &optional (value ""))
  (write-line
   (replace-placeholders
    (field (game-messages game) key)
    value)))

(defun say-list (game key values)
  (unless (null values)
    (say game key (join values))))

(defun current-room (game)
  (field (game-rooms game) (game-current game)))

(defun show-status (game)
  (let* ((room (current-room game))
         (exits (field room "exits"))
         (items (field room "items")))
    (write-line (make-string 50 :initial-element #\-))
    (say game "location" (game-current game))
    (write-line (field room "description"))
    (say-list game "exits" (ordered-exits exits))
    (say-list game "items" items)
    (write-line (make-string 50 :initial-element #\-))))

(defun enter-room (game destination)
  (setf (game-current game) destination)
  (when (equal destination (game-treasure game))
    (say game "game_over")
    (say game "win")
    (setf (game-active game) nil)))

(defun has-item-p (game name)
  (member name (game-inventory game) :test #'equal))

(defun move-player (game direction)
  (let ((exits (field (current-room game) "exits")))
    (cond
      ((and (equal (game-current game) "Entrance Hall")
            (equal direction "east"))
       (if (has-item-p game "Old Key")
           (progn
             (say game "door_opens")
             (setf (field exits "east") "Storage Room"
                   (game-current game) "Storage Room"))
           (say game "door_sealed")))
      ((and (equal (game-current game) "Storage Room")
            (has-item-p game "Old Key")
            (has-item-p game "Machete")
            (not (field exits "Treasure Chamber")))
       (say game "chest_opens")
       (setf (field exits "east") "Treasure Chamber")
       (if (equal direction "east")
           (enter-room game "Treasure Chamber")
           (say game "path_open")))
      ((field exits direction)
       (enter-room game (field exits direction)))
      (t
       (say game "cannot_go" direction)))))

(defun transfer-item (game name taking)
  (let* ((room (current-room game))
         (items (field room "items"))
         (inventory (game-inventory game))
         (source (if taking items inventory)))
    (if (member name source :test #'equal)
        (progn
          (if taking
              (setf (field room "items")
                    (remove name items :test #'equal :count 1)
                    (game-inventory game)
                    (append inventory (list name)))
              (setf (game-inventory game)
                    (remove name inventory :test #'equal :count 1)
                    (field room "items")
                    (append items (list name))))
          (say game (if taking "picked_up" "dropped") name))
        (say game (if taking "no_item" "not_carrying") name))))

(defun handle-item-command (game args taking)
  (if args
      (transfer-item game (title-item (format nil "~{~a~^ ~}" args)) taking)
      (say game (if taking "get_what" "drop_what"))))

(defun show-inventory (game)
  (if (game-inventory game)
      (say-list game "inventory" (game-inventory game))
      (say game "inventory_empty")))

(defun quit-game (game)
  (say game "quit")
  (setf (game-active game) nil))

(defun process-command (game input)
  (let* ((parts (words (string-downcase input)))
         (action (first parts))
         (args (rest parts)))
    (cond
      ((null action) nil)
      ((member action '("quit" "exit") :test #'equal)
       (quit-game game))
      ((equal action "go")
       (if args
           (move-player game (first args))
           (say game "go_where")))
      ((member action '("get" "take") :test #'equal)
       (handle-item-command game args t))
      ((equal action "drop")
       (handle-item-command game args nil))
      ((equal action "look")
       (show-status game))
      ((member action '("inventory" "i") :test #'equal)
       (show-inventory game))
      ((equal action "help")
       (say game "help"))
      (t
       (say game "unknown" input)))))

(defun game-loop (game)
  (loop while (and (game-active game)
                   (not (equal (game-current game) (game-treasure game))))
        do (show-status game)
           (write-string (field (game-messages game) "prompt"))
           (finish-output)
           (let ((input (read-line *standard-input* nil nil)))
             (unless input
               (return))
             (process-command
              game
              (string-trim '(#\Space #\Tab #\Newline #\Return #\Page)
                           input)))))

(defun main ()
  (let* ((data (load-game "data.json"))
         (game (make-game :rooms (field data "rooms")
                          :messages (field data "messages")
                          :current (field data "start")
                          :treasure (field data "treasure_room"))))
    (say game "welcome")
    (say game "goal")
    (game-loop game)))

(main)
