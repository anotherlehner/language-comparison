(import json :as json)

(defn read-json [source]
  (json/decode source))

(defn field [object key]
  (get object key))

(defn set-field [object key value]
  (put object key value))

(defn ordered-directions [exits]
  (def result @[])
  (each direction ["north" "south" "east" "west"]
    (when (field exits direction)
      (array/push result direction)))
  result)

(defn split-words [input]
  (def result @[])
  (var current "")
  (each byte input
    (def char (string/from-bytes byte))
    (if (string/find char " \t\r\n\v\f")
      (do
        (unless (= current "")
          (array/push result current))
        (set current ""))
      (set current (string current char))))
  (unless (= current "")
    (array/push result current))
  result)

(defn title-item [input]
  (var previous false)
  (def result @[])
  (each byte input
    (def char (string/from-bytes byte))
    (array/push result (if previous (string/ascii-lower char) (string/ascii-upper char)))
    (set previous (or (<= 65 byte 90) (<= 97 byte 122))))
  (string/join result ""))

(defn say [messages key &opt value]
  (print (string/replace-all "{}" (or value "") (field messages key))))

(defn say-list [messages key values]
  (unless (empty? values)
    (say messages key (string/join values ", "))))

(defn current-room [rooms state]
  (field rooms (state :current)))

(defn status [messages rooms state]
  (def current (current-room rooms state))
  (def exits (field current "exits"))
  (def items (field current "items"))
  (print (string/repeat "-" 50))
  (say messages "location" (state :current))
  (print (field current "description"))
  (say-list messages "exits" (ordered-directions exits))
  (say-list messages "items" items)
  (print (string/repeat "-" 50)))

(defn has-item? [state name]
  (find |(= $ name) (state :inventory)))

(defn enter [messages treasure state destination]
  (put state :current destination)
  (when (= destination treasure)
    (say messages "game_over")
    (say messages "win")
    (put state :active false)))

(defn move [messages rooms treasure state direction]
  (def exits (field (current-room rooms state) "exits"))
  (cond
    (and (= (state :current) "Entrance Hall") (= direction "east"))
    (if (has-item? state "Old Key")
      (do
        (say messages "door_opens")
        (set-field exits "east" "Storage Room")
        (put state :current "Storage Room"))
      (say messages "door_sealed"))

    (and (= (state :current) "Storage Room")
         (has-item? state "Old Key")
         (has-item? state "Machete")
         (nil? (field exits "Treasure Chamber")))
    (do
      (say messages "chest_opens")
      (set-field exits "east" "Treasure Chamber")
      (if (= direction "east")
        (enter messages treasure state "Treasure Chamber")
        (say messages "path_open")))

    (field exits direction)
    (enter messages treasure state (field exits direction))

    :else (say messages "cannot_go" direction)))

(defn transfer-item! [messages items inventory index name taking]
  (array/remove (if taking items inventory) index)
  (array/push (if taking inventory items) name)
  (say messages (if taking "picked_up" "dropped") name))

(defn item [messages rooms state raw-name taking]
  (def name (title-item raw-name))
  (def items (field (current-room rooms state) "items"))
  (def inventory (state :inventory))
  (def source (if taking items inventory))
  (def index (find-index |(= $ name) source))
  (if (nil? index)
    (say messages (if taking "no_item" "not_carrying") name)
    (transfer-item! messages items inventory index name taking)))

(defn item-command [messages rooms state taking args]
  (if (empty? args)
    (say messages (if taking "get_what" "drop_what"))
    (item messages rooms state (string/join args " ") taking)))

(defn show-inventory [messages state]
  (def inventory (state :inventory))
  (if (empty? inventory)
    (say messages "inventory_empty")
    (say-list messages "inventory" inventory)))

(defn quit-game [messages state]
  (say messages "quit")
  (put state :active false))

(defn process [input messages rooms treasure state]
  (def parts (split-words (string/ascii-lower input)))
  (def action (get parts 0))
  (def args (if (empty? parts) @[] (array/slice parts 1)))
  (case action
    nil nil
    "quit" (quit-game messages state)
    "exit" (quit-game messages state)
    "go" (if (empty? args)
           (say messages "go_where")
           (move messages rooms treasure state (get args 0)))
    "get" (item-command messages rooms state true args)
    "take" (item-command messages rooms state true args)
    "drop" (item-command messages rooms state false args)
    "look" (status messages rooms state)
    "inventory" (show-inventory messages state)
    "i" (show-inventory messages state)
    "help" (say messages "help")
    (say messages "unknown" input)))

(defn game-loop [messages rooms treasure state]
  (while (and (state :active) (not= (state :current) treasure))
    (status messages rooms state)
    (file/write stdout (field messages "prompt"))
    (file/flush stdout)
    (def input (file/read stdin :line))
    (if (nil? input)
      (put state :active false)
      (process (string/trim input) messages rooms treasure state))))

(defn main [& args]
  (def f (file/open "data.json" :r))
  (def data (read-json (file/read f :all)))
  (file/close f)
  (def rooms (field data "rooms"))
  (def messages (field data "messages"))
  (def treasure (field data "treasure_room"))
  (def state @{:current (field data "start") :inventory @[] :active true})
  (say messages "welcome")
  (say messages "goal")
  (game-loop messages rooms treasure state))
