(ns adventure.core
  (:require ["fs" :as fs]
            ["readline" :as readline]
            [clojure.string :as str]))

(defn read-json [source]
  (js->clj (js/JSON.parse source)))

(defn field [object k]
  (get object k))

(defn set-field [object k value]
  (assoc object k value))

(defn ordered-directions [exits]
  (vec
   (for [direction ["north" "south" "east" "west"]
         :when (field exits direction)]
     direction)))

(defn split-words [input]
  (vec (str/split (str/trim input) #"[ \t\r\n\u000B\f]+")))

(defn title-item [input]
  (let [[out _]
        (reduce
         (fn [[acc prev-letter?] ch]
           (let [letter? (boolean (re-matches #"[A-Za-z]" ch))
                 mapped (if prev-letter?
                          (str/lower-case ch)
                          (str/upper-case ch))]
             [(conj acc mapped) letter?]))
         [[] false]
         input)]
    (apply str out)))

(defn say
  ([messages k] (say messages k ""))
  ([messages k value]
   (println (str/replace (field messages k) "{}" (or value "")))))

(defn say-list [messages k values]
  (when (seq values)
    (say messages k (str/join ", " values))))

(defn current-room [state]
  (let [{:keys [rooms current]} @state]
    (field rooms current)))

(defn status [messages state]
  (let [current (current-room state)
        {:keys [current]} @state
        exits (field current "exits")
        items (field current "items")]
    (println (apply str (repeat 50 "-")))
    (say messages "location" current)
    (println (field current "description"))
    (say-list messages "exits" (ordered-directions exits))
    (say-list messages "items" items)
    (println (apply str (repeat 50 "-")))))

(defn has-item? [state item-name]
  (some #(= % item-name) (:inventory @state)))

(defn enter [messages treasure state destination]
  (swap! state
         (fn [st]
           (let [won? (= destination treasure)
                 st' (assoc st :current destination)]
             (if won?
               (do
                 (say messages "game_over")
                 (say messages "win")
                 (assoc st' :active false))
               st')))))

(defn move [messages treasure state direction]
  (let [{:keys [current]} @state
        exits (field (current-room state) "exits")
        room-path [:rooms current "exits"]]
    (cond
      (and (= current "Entrance Hall") (= direction "east"))
      (if (has-item? state "Old Key")
        (do
          (say messages "door_opens")
          (swap! state #(-> %
                           (assoc-in (conj room-path "east") "Storage Room")
                           (assoc :current "Storage Room"))))
        (say messages "door_sealed"))

      (and (= current "Storage Room")
           (has-item? state "Old Key")
           (has-item? state "Machete")
           (nil? (field exits "Treasure Chamber")))
      (do
        (say messages "chest_opens")
        (swap! state assoc-in (conj room-path "east") "Treasure Chamber")
        (if (= direction "east")
          (enter messages treasure state "Treasure Chamber")
          (say messages "path_open")))

      (field exits direction)
      (enter messages treasure state (field exits direction))

      :else
      (say messages "cannot_go" direction))))

(defn remove-first [coll target]
  (let [[before after] (split-with #(not= % target) coll)]
    (vec (concat before (rest after)))))

(defn transfer-item! [messages state item-name taking?]
  (let [current (:current @state)]
    (if taking?
      (swap! state (fn [st]
                     (-> st
                         (update-in [:rooms current "items"] remove-first item-name)
                         (update :inventory conj item-name))))
      (swap! state (fn [st]
                     (-> st
                         (update :inventory remove-first item-name)
                         (update-in [:rooms current "items"] conj item-name)))))
    (say messages (if taking? "picked_up" "dropped") item-name)))

(defn item [messages state raw-name taking?]
  (let [item-name (title-item raw-name)
        items (field (current-room state) "items")
        inventory (:inventory @state)
        source (if taking? items inventory)]
    (if (some #(= % item-name) source)
      (transfer-item! messages state item-name taking?)
      (say messages (if taking? "no_item" "not_carrying") item-name))))

(defn item-command [messages state taking? args]
  (if (empty? args)
    (say messages (if taking? "get_what" "drop_what"))
    (item messages state (str/join " " args) taking?)))

(defn show-inventory [messages state]
  (let [inventory (:inventory @state)]
    (if (empty? inventory)
      (say messages "inventory_empty")
      (say-list messages "inventory" inventory))))

(defn quit-game [messages state]
  (say messages "quit")
  (swap! state assoc :active false))

(defn process-input [input messages treasure state]
  (let [trimmed (str/trim input)]
    (when (seq trimmed)
      (let [parts (split-words (str/lower-case trimmed))
            action (first parts)
            args (vec (rest parts))]
        (case action
          "quit" (quit-game messages state)
          "exit" (quit-game messages state)
          "go" (if (empty? args)
                 (say messages "go_where")
                 (move messages treasure state (first args)))
          ("get" "take") (item-command messages state true args)
          "drop" (item-command messages state false args)
          "look" (status messages state)
          ("inventory" "i") (show-inventory messages state)
          "help" (say messages "help")
          (say messages "unknown" input))))))

(defn prompt-loop [rl messages treasure state]
  (let [{:keys [active current]} @state]
    (if (and active (not= current treasure))
      (do
        (status messages state)
        (.question rl (field messages "prompt")
                   (fn [answer]
                     (process-input (or answer "") messages treasure state)
                     (prompt-loop rl messages treasure state))))
      (.close rl))))

(defn -main [& _args]
  (let [raw-json (fs/readFileSync "data.json" "utf8")
        data (read-json raw-json)
        rooms (field data "rooms")
        messages (field data "messages")
        treasure (field data "treasure_room")
        state (atom {:rooms rooms
                     :current (field data "start")
                     :inventory []
                     :active true})
        rl (.createInterface readline
                             #js {:input js/process.stdin
                                  :output js/process.stdout})]
    (.on rl "close"
         (fn []
           (when (:active @state)
             (swap! state assoc :active false))))
    (say messages "welcome")
    (say messages "goal")
    (prompt-loop rl messages treasure state)))