(local lua-version (string.match _VERSION "%d+%.%d+"))

(set package.path (.. "lib/lua/share/lua/" lua-version "/?.lua;" package.path))

(set package.cpath (.. "lib/lua/lib/lua/" lua-version "/?.so;" package.cpath))

(local cjson (require "cjson"))

(fn load-data []
  (let [file (assert (io.open "data.json"))
        data (cjson.decode (file:read "*a"))]
    (file:close)
    data))

(fn exit-order [rooms]
  (let [order {}]
    (each [_ room (pairs rooms)]
      (let [directions []]
        (each [_ direction (ipairs ["north" "south" "east" "west"])]
          (when (. room.exits direction)
            (table.insert directions direction)))
        (tset order room.exits directions)))
    order))

(fn new-game []
  (let [data (load-data)]
    {:data data
     :rooms data.rooms
     :messages data.messages
     :order (exit-order data.rooms)
     :current data.start
     :inventory []
     :running true}))

(fn say [state key value]
  (let [message (. state.messages key)
        output (message:gsub "{}" (fn [] (or value "")))]
    (print output)))

(fn status [state]
  (let [room (. state.rooms state.current)]
    (print (string.rep "-" 50))
    (say state :location state.current)
    (print room.description)
    (when (> (length (. state.order room.exits)) 0)
      (say state :exits (table.concat (. state.order room.exits) ", ")))
    (when (> (length room.items) 0)
      (say state :items (table.concat room.items ", ")))
    (print (string.rep "-" 50))))

(fn find-item [items name]
  (var result nil)
  (each [i item (ipairs items)]
    (when (and (not result) (= item name))
      (set result i)))
  result)

(fn set-exit [state exits direction target]
  (when (not (. exits direction))
    (table.insert (. state.order exits) direction))
  (tset exits direction target))

(fn won? [state]
  (= state.current state.data.treasure_room))

(fn check-win [state]
  (when (won? state)
    (say state :game_over)
    (say state :win)))

(fn move [state direction]
  (let [exits (. state.rooms state.current :exits)]
    (var check-win? false)
    (if (and (= state.current "Entrance Hall") (= direction "east"))
        (if (find-item state.inventory "Old Key")
            (do
              (say state :door_opens)
              (set-exit state exits direction "Storage Room")
              (set state.current "Storage Room"))
            (say state :door_sealed))
        (and (= state.current "Storage Room")
             (find-item state.inventory "Machete")
             (find-item state.inventory "Old Key")
             (not (. exits "Treasure Chamber")))
        (do
          (say state :chest_opens)
          (set-exit state exits "east" "Treasure Chamber")
          (if (= direction "east")
              (do
                (set state.current "Treasure Chamber")
                (set check-win? true))
              (say state :path_open)))
        (. exits direction)
        (do
          (set state.current (. exits direction))
          (set check-win? true))
        (say state :cannot_go direction))
    (when check-win?
      (check-win state))))

(fn transfer-item [state action words]
  (let [name (string.gsub (table.concat words " " 2)
                           "(%a)([%a]*)"
                           (fn [a b] (.. (a:upper) (b:lower))))
        dropping (= action "drop")
        items (. state.rooms state.current :items)
        source (if dropping state.inventory items)
        target (if dropping items state.inventory)
        index (find-item source name)]
    (if index
        (do
          (table.insert target (table.remove source index))
          (say state (if dropping :dropped :picked_up) name))
        (say state (if dropping :not_carrying :no_item) name))))

(fn inventory [state]
  (if (= (length state.inventory) 0)
      (say state :inventory_empty)
      (say state :inventory (table.concat state.inventory ", "))))

(fn handle-command [state input]
  (let [words []]
    (each [word (string.gmatch (input:lower) "%S+")]
      (table.insert words word))
    (let [action (. words 1)]
      (if (or (= action "quit") (= action "exit"))
          (do
            (say state :quit)
            (set state.running false))
          (= action "go")
          (if (. words 2)
              (move state (. words 2))
              (say state :go_where))
          (or (= action "get") (= action "take") (= action "drop"))
          (if (not (. words 2))
              (say state (if (= action "drop") :drop_what :get_what))
              (transfer-item state action words))
          (= action "look")
          (status state)
          (or (= action "inventory") (= action "i"))
          (inventory state)
          (= action "help")
          (say state :help)
          action
          (say state :unknown input)))))

(fn run [state]
  (say state :welcome)
  (say state :goal)
  (while (and state.running (not (won? state)))
    (status state)
    (io.write state.messages.prompt)
    (io.flush)
    (let [line (io.read "*l")]
      (if line
          (handle-command state (line:match "^%s*(.-)%s*$"))
          (set state.running false)))))

(run (new-game))
