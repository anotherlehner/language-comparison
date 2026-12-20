defmodule Adventure do
  def load do
    raw_json = File.read!("data.json")
    data = JSON.decode!(raw_json)
    exit_order_by_room = extract_exit_key_orders(raw_json)

    rooms =
      Map.new(data["rooms"], fn {room_name, room} ->
        exits_map = Map.get(room, "exits", %{})
        ordered_keys = Map.get(exit_order_by_room, room_name, Map.keys(exits_map))

        ordered_exits =
          for key <- ordered_keys, Map.has_key?(exits_map, key) do
            [key, Map.fetch!(exits_map, key)]
          end

        {room_name, Map.put(room, "exits", ordered_exits)}
      end)

    %{data | "rooms" => rooms}
  end

  def say(state, key, value \\ "") do
    IO.puts(String.replace(state.data["messages"][key], "{}", value))
  end

  def status(state) do
    room = current_room(state)
    separator()
    say(state, "location", state.current)
    IO.puts(room["description"])

    if room["exits"] != [] do
      say(state, "exits", Enum.map_join(room["exits"], ", ", &hd/1))
    end

    if room["items"] != [] do
      say(state, "items", Enum.join(room["items"], ", "))
    end

    separator()
  end

  def set_exit(state, direction, target) do
    exits = exits(state)

    exits =
      if has_exit?(exits, direction) do
        Enum.map(exits, fn [d, t] -> if d == direction, do: [d, target], else: [d, t] end)
      else
        exits ++ [[direction, target]]
      end

    update_current_room(state, "exits", exits)
  end

  def win(state) do
    if state.current == state.data["treasure_room"] do
      say(state, "game_over")
      say(state, "win")
      %{state | active: false}
    else
      state
    end
  end

  def move(state, direction) do
    exits = exits(state)

    cond do
      state.current == "Entrance Hall" and direction == "east" ->
        if carrying?(state, "Old Key") do
          say(state, "door_opens")
          %{set_exit(state, "east", "Storage Room") | current: "Storage Room"}
        else
          say(state, "door_sealed")
          state
        end

      state.current == "Storage Room" and carrying?(state, "Machete") and
        carrying?(state, "Old Key") and
          not has_exit_target?(exits, "Treasure Chamber") ->
        say(state, "chest_opens")
        state = set_exit(state, "east", "Treasure Chamber")

        if direction == "east" do
          win(%{state | current: "Treasure Chamber"})
        else
          say(state, "path_open")
          state
        end

      true ->
        case exit_target(exits, direction) do
          {:ok, target} ->
            win(%{state | current: target})

          :error ->
            say(state, "cannot_go", direction)
            state
        end
    end
  end

  def transfer(state, action, words) do
    name = titleize(words)

    case action do
      "drop" -> drop(state, name)
      "get" -> take(state, name)
      "take" -> take(state, name)
    end
  end

  def command(state, input) do
    case String.split(String.downcase(input)) do
      [] ->
        state

      [action | _] when action in ["quit", "exit"] ->
        say(state, "quit")
        %{state | active: false}

      ["go"] ->
        say(state, "go_where")
        state

      ["go", direction | _] ->
        move(state, direction)

      [action] when action in ["get", "take", "drop"] ->
        say(state, if(action == "drop", do: "drop_what", else: "get_what"))
        state

      [action | words] when action in ["get", "take", "drop"] ->
        transfer(state, action, words)

      ["look" | _] ->
        status(state)
        state

      [action | _] when action in ["inventory", "i"] ->
        inventory(state)
        state

      ["help" | _] ->
        say(state, "help")
        state

      _ ->
        say(state, "unknown", input)
        state
    end
  end

  defp extract_exit_key_orders(bin) do
    case scan_value(skip_ws(bin)) do
      {{:object, root_entries}, _rest} ->
        case List.keyfind(root_entries, "rooms", 0) do
          {"rooms", {:object, room_entries}} ->
            Map.new(room_entries, fn {room_name, room_val} ->
              {room_name, extract_room_exit_keys(room_val)}
            end)

          _ ->
            %{}
        end

      _ ->
        %{}
    end
  end

  defp extract_room_exit_keys({:object, room_entries}) do
    case List.keyfind(room_entries, "exits", 0) do
      {"exits", {:object, exit_entries}} -> Enum.map(exit_entries, fn {key, _val} -> key end)
      _ -> []
    end
  end

  defp extract_room_exit_keys(_), do: []

  defp scan_value(<<?", rest::binary>>) do
    {str, rest1} = scan_string(rest, <<>>)
    {{:string, str}, rest1}
  end

  defp scan_value(<<?{, rest::binary>>) do
    {entries, rest1} = scan_object_entries(skip_ws(rest), [])
    {{:object, entries}, rest1}
  end

  defp scan_value(<<?[, rest::binary>>) do
    {elems, rest1} = scan_array_elems(skip_ws(rest), [])
    {{:array, elems}, rest1}
  end

  defp scan_value(bin) do
    {:primitive, skip_primitive(bin)}
  end

  defp scan_object_entries(<<?}, rest::binary>>, acc) do
    {Enum.reverse(acc), rest}
  end

  defp scan_object_entries(<<?", rest::binary>>, acc) do
    {key, rest1} = scan_string(rest, <<>>)
    <<?:, rest2::binary>> = skip_ws(rest1)
    {val, rest3} = scan_value(skip_ws(rest2))

    case skip_ws(rest3) do
      <<?,, rest4::binary>> -> scan_object_entries(skip_ws(rest4), [{key, val} | acc])
      <<?}, rest4::binary>> -> {Enum.reverse([{key, val} | acc]), rest4}
    end
  end

  defp scan_array_elems(<<?], rest::binary>>, acc) do
    {Enum.reverse(acc), rest}
  end

  defp scan_array_elems(bin, acc) do
    {elem, rest1} = scan_value(bin)

    case skip_ws(rest1) do
      <<?,, rest2::binary>> -> scan_array_elems(skip_ws(rest2), [elem | acc])
      <<?], rest2::binary>> -> {Enum.reverse([elem | acc]), rest2}
    end
  end

  defp scan_string(<<?", rest::binary>>, acc), do: {acc, rest}

  defp scan_string(<<?\\, esc, rest::binary>>, acc),
    do: scan_string(rest, <<acc::binary, ?\\, esc>>)

  defp scan_string(<<c::utf8, rest::binary>>, acc),
    do: scan_string(rest, <<acc::binary, c::utf8>>)

  defp skip_primitive(<<c, rest::binary>>)
       when c not in [?, , ?}, ?], ?\s, ?\n, ?\r, ?\t],
       do: skip_primitive(rest)

  defp skip_primitive(rest), do: rest

  defp skip_ws(<<c, rest::binary>>) when c in [?\s, ?\n, ?\r, ?\t], do: skip_ws(rest)
  defp skip_ws(bin), do: bin

  defp current_room(state) do
    state.rooms[state.current]
  end

  defp exits(state) do
    current_room(state)["exits"]
  end

  defp items(state) do
    current_room(state)["items"]
  end

  defp carrying?(state, name) do
    name in state.inventory
  end

  defp has_exit?(exits, direction) do
    Enum.any?(exits, &(hd(&1) == direction))
  end

  defp has_exit_target?(exits, target) do
    Enum.any?(exits, fn [_, exit_target] -> exit_target == target end)
  end

  defp exit_target(exits, direction) do
    case Enum.find(exits, &(hd(&1) == direction)) do
      [_, target] -> {:ok, target}
      nil -> :error
    end
  end

  defp update_current_room(state, key, value) do
    put_in(state.rooms[state.current][key], value)
  end

  defp titleize(words) do
    words
    |> Enum.join(" ")
    |> then(&Regex.replace(~r/\p{L}+/u, &1, fn s -> String.capitalize(s) end))
  end

  defp drop(state, name) do
    if carrying?(state, name) do
      say(state, "dropped", name)
      state = update_current_room(state, "items", items(state) ++ [name])
      %{state | inventory: List.delete(state.inventory, name)}
    else
      say(state, "not_carrying", name)
      state
    end
  end

  defp take(state, name) do
    if name in items(state) do
      say(state, "picked_up", name)
      state = update_current_room(state, "items", List.delete(items(state), name))
      %{state | inventory: state.inventory ++ [name]}
    else
      say(state, "no_item", name)
      state
    end
  end

  defp inventory(state) do
    if state.inventory == [] do
      say(state, "inventory_empty")
    else
      say(state, "inventory", Enum.join(state.inventory, ", "))
    end
  end

  defp separator do
    IO.puts(String.duplicate("-", 50))
  end

  def loop(state) do
    if state.active and state.current != state.data["treasure_room"] do
      status(state)

      case IO.gets(state.data["messages"]["prompt"]) do
        input when is_binary(input) -> loop(command(state, String.trim(input)))
        _ -> :ok
      end
    end
  end

  def main do
    data = load()
    state = initial_state(data)

    say(state, "welcome")
    say(state, "goal")
    loop(state)
  end

  defp initial_state(data) do
    %{
      data: data,
      rooms: data["rooms"],
      current: data["start"],
      inventory: [],
      active: true
    }
  end
end

Adventure.main()