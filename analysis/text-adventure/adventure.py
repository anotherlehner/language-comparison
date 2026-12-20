import json
from collections.abc import Collection
from dataclasses import dataclass, field
from typing import Any


@dataclass
class Game:
    rooms: dict[str, dict[str, Any]]
    messages: dict[str, str]
    current_room: str
    treasure_room: str
    inventory: list[str] = field(default_factory=list)
    active: bool = True


def load_game(path: str = "data.json") -> Game:
    with open(path, encoding="utf-8") as data_file:
        data = json.load(data_file)
    return Game(
        rooms=data["rooms"],
        messages=data["messages"],
        current_room=data["start"],
        treasure_room=data["treasure_room"],
    )


def say(game: Game, key: str, value: str = "") -> None:
    print(game.messages[key].replace("{}", value))


def say_list(game: Game, key: str, values: Collection[str]) -> None:
    if values:
        say(game, key, ", ".join(values))


def current_room(game: Game) -> dict[str, Any]:
    return game.rooms[game.current_room]


def display_status(game: Game) -> None:
    room = current_room(game)
    print("-" * 50)
    say(game, "location", game.current_room)
    print(room["description"])
    say_list(game, "exits", room["exits"].keys())
    say_list(game, "items", room["items"])
    print("-" * 50)


def has_items(game: Game, *items: str) -> bool:
    return all(item in game.inventory for item in items)


def check_win_condition(game: Game) -> None:
    if game.current_room == game.treasure_room:
        say(game, "game_over")
        say(game, "win")
        game.active = False


def enter_room(game: Game, destination: str) -> None:
    game.current_room = destination
    check_win_condition(game)


def move_player(game: Game, direction: str) -> None:
    direction = direction.lower()
    exits = current_room(game)["exits"]
    if game.current_room == "Entrance Hall" and direction == "east":
        if has_items(game, "Old Key"):
            say(game, "door_opens")
            exits["east"] = "Storage Room"
            game.current_room = "Storage Room"
        else:
            say(game, "door_sealed")
    elif (
        game.current_room == "Storage Room"
        and has_items(game, "Machete", "Old Key")
        and "Treasure Chamber" not in exits
    ):
        say(game, "chest_opens")
        exits["east"] = "Treasure Chamber"
        if direction == "east":
            enter_room(game, "Treasure Chamber")
        else:
            say(game, "path_open")
    elif direction in exits:
        enter_room(game, exits[direction])
    else:
        say(game, "cannot_go", direction)


def transfer_item(game: Game, item_name: str, taking: bool) -> None:
    name = item_name.title()
    room_items = current_room(game)["items"]
    source, destination = (
        (room_items, game.inventory) if taking else (game.inventory, room_items)
    )
    if name not in source:
        say(game, "no_item" if taking else "not_carrying", name)
        return

    source.remove(name)
    destination.append(name)
    say(game, "picked_up" if taking else "dropped", name)


def handle_item_command(game: Game, taking: bool, args: list[str]) -> None:
    if not args:
        say(game, "get_what" if taking else "drop_what")
        return
    transfer_item(game, " ".join(args), taking)


def show_inventory(game: Game) -> None:
    if game.inventory:
        say_list(game, "inventory", game.inventory)
    else:
        say(game, "inventory_empty")


def process_command(game: Game, command: str) -> None:
    words = command.lower().split()
    if not words:
        return

    action = words[0]
    args = words[1:]
    if action in ("quit", "exit"):
        say(game, "quit")
        game.active = False
    elif action == "go":
        if args:
            move_player(game, args[0])
        else:
            say(game, "go_where")
    elif action in ("get", "take", "drop"):
        handle_item_command(game, action != "drop", args)
    elif action == "look":
        display_status(game)
    elif action in ("inventory", "i"):
        show_inventory(game)
    elif action == "help":
        say(game, "help")
    else:
        say(game, "unknown", command)


def main() -> None:
    game = load_game()
    say(game, "welcome")
    say(game, "goal")
    while game.active and game.current_room != game.treasure_room:
        display_status(game)
        user_input = input(game.messages["prompt"]).strip()
        if user_input:
            process_command(game, user_input)


if __name__ == "__main__":
    main()
