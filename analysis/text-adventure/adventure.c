#define _POSIX_C_SOURCE 200809L
#include <ctype.h>
#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/types.h>

/* json-c is linked directly (no development headers are installed), so the
 * handful of functions used here are declared by hand. */
typedef struct json_object J;
typedef struct {
    const void *opaque;
} Iter;

extern J *json_object_from_file(const char *);
extern int json_object_object_get_ex(const J *, const char *, J **);
extern int json_object_object_add(J *, const char *, J *);
extern const char *json_object_get_string(J *);
extern J *json_object_new_string(const char *);
extern J *json_object_new_array(void);
extern int json_object_array_add(J *, J *);
extern size_t json_object_array_length(const J *);
extern J *json_object_array_get_idx(const J *, size_t);
extern int json_object_array_del_idx(J *, size_t, size_t);
extern Iter json_object_iter_begin(J *);
extern Iter json_object_iter_end(const J *);
extern int json_object_iter_equal(const Iter *, const Iter *);
extern void json_object_iter_next(Iter *);
extern const char *json_object_iter_peek_name(const Iter *);
extern int json_object_put(J *);

#define RULE "--------------------------------------------------"
#define WHITESPACE " \t\r\n\v\f"

typedef struct {
    J *rooms;
    J *messages;
    J *inventory;
    const char *current;
    const char *treasure;
    bool active;
} Game;

static J *get(J *object, const char *key) {
    J *value = NULL;
    json_object_object_get_ex(object, key, &value);
    return value;
}

static const char *str(J *value) { return json_object_get_string(value); }

static void say(const Game *game, const char *key, const char *value) {
    const char *text = str(get(game->messages, key));
    const char *placeholder;
    while ((placeholder = strstr(text, "{}"))) {
        fwrite(text, 1, placeholder - text, stdout);
        fputs(value, stdout);
        text = placeholder + 2;
    }
    puts(text);
}

static J *current_room(const Game *game) { return get(game->rooms, game->current); }

static int find(J *array, const char *item) {
    for (size_t i = 0; i < json_object_array_length(array); i++) {
        if (!strcmp(str(json_object_array_get_idx(array, i)), item)) {
            return (int)i;
        }
    }
    return -1;
}

static bool carrying(const Game *game, const char *item) {
    return find(game->inventory, item) >= 0;
}

static void add_exit(J *exits, const char *direction, const char *destination) {
    json_object_object_add(exits, direction, json_object_new_string(destination));
}

static void append(FILE *out, const char *separator, const char *text) {
    fprintf(out, "%s%s", ftell(out) ? separator : "", text);
}

/* The join helpers return a malloc'd, comma-separated string. */
static char *join_keys(J *object) {
    char *joined = NULL;
    size_t length = 0;
    FILE *out = open_memstream(&joined, &length);
    Iter it = json_object_iter_begin(object);
    Iter end = json_object_iter_end(object);
    while (!json_object_iter_equal(&it, &end)) {
        append(out, ", ", json_object_iter_peek_name(&it));
        json_object_iter_next(&it);
    }
    fclose(out);
    return joined;
}

static char *join_items(J *array) {
    char *joined = NULL;
    size_t length = 0;
    FILE *out = open_memstream(&joined, &length);
    for (size_t i = 0; i < json_object_array_length(array); i++) {
        append(out, ", ", str(json_object_array_get_idx(array, i)));
    }
    fclose(out);
    return joined;
}

static char *join_words(const char *first, char **save) {
    char *joined = NULL;
    size_t length = 0;
    FILE *out = open_memstream(&joined, &length);
    for (const char *word = first; word; word = strtok_r(NULL, WHITESPACE, save)) {
        append(out, " ", word);
    }
    fclose(out);
    return joined;
}

/* Says `key` with the joined list, but only when the list is not empty. */
static void say_list(const Game *game, const char *key, char *joined) {
    if (*joined) {
        say(game, key, joined);
    }
    free(joined);
}

static void status(const Game *game) {
    J *room = current_room(game);
    puts(RULE);
    say(game, "location", game->current);
    puts(str(get(room, "description")));
    say_list(game, "exits", join_keys(get(room, "exits")));
    say_list(game, "items", join_items(get(room, "items")));
    puts(RULE);
}

static void title_case(char *text) {
    bool word_start = true;
    for (; *text; text++) {
        unsigned char c = (unsigned char)*text;
        if (isalpha(c)) {
            *text = word_start ? toupper(c) : tolower(c);
        }
        word_start = !isalpha(c);
    }
}

static char *trim(char *text) {
    while (isspace((unsigned char)*text)) {
        text++;
    }
    char *end = text + strlen(text);
    while (end > text && isspace((unsigned char)end[-1])) {
        *--end = '\0';
    }
    return text;
}

static void arrive(Game *game, const char *place) {
    game->current = place;
    if (!strcmp(place, game->treasure)) {
        say(game, "game_over", "");
        say(game, "win", "");
        game->active = false;
    }
}

static bool chest_openable(const Game *game, J *exits) {
    return !strcmp(game->current, "Storage Room") && carrying(game, "Machete") &&
           carrying(game, "Old Key") && !get(exits, "Treasure Chamber");
}

static void go(Game *game, const char *direction) {
    J *exits = get(current_room(game), "exits");
    J *destination;
    if (!strcmp(game->current, "Entrance Hall") && !strcmp(direction, "east")) {
        if (carrying(game, "Old Key")) {
            say(game, "door_opens", "");
            add_exit(exits, "east", "Storage Room");
            game->current = "Storage Room";
        } else {
            say(game, "door_sealed", "");
        }
    } else if (chest_openable(game, exits)) {
        say(game, "chest_opens", "");
        add_exit(exits, "east", "Treasure Chamber");
        if (!strcmp(direction, "east")) {
            arrive(game, "Treasure Chamber");
        } else {
            say(game, "path_open", "");
        }
    } else if ((destination = get(exits, direction))) {
        arrive(game, str(destination));
    } else {
        say(game, "cannot_go", direction);
    }
}

static void transfer(Game *game, bool dropping, char *name) {
    title_case(name);
    J *items = get(current_room(game), "items");
    J *source = dropping ? game->inventory : items;
    J *destination = dropping ? items : game->inventory;
    int index = find(source, name);
    if (index < 0) {
        say(game, dropping ? "not_carrying" : "no_item", name);
        return;
    }
    json_object_array_del_idx(source, index, 1);
    json_object_array_add(destination, json_object_new_string(name));
    say(game, dropping ? "dropped" : "picked_up", name);
}

static void show_inventory(const Game *game) {
    if (json_object_array_length(game->inventory)) {
        say_list(game, "inventory", join_items(game->inventory));
    } else {
        say(game, "inventory_empty", "");
    }
}

static void handle(Game *game, char *input) {
    char *command = trim(input);
    if (!*command) {
        return;
    }

    char *lowered = strdup(command);
    for (char *p = lowered; *p; p++) {
        *p = tolower((unsigned char)*p);
    }
    char *save;
    const char *action = strtok_r(lowered, WHITESPACE, &save);
    char *argument = strtok_r(NULL, WHITESPACE, &save);

    if (!strcmp(action, "quit") || !strcmp(action, "exit")) {
        say(game, "quit", "");
        game->active = false;
    } else if (!strcmp(action, "look")) {
        status(game);
    } else if (!strcmp(action, "help")) {
        say(game, "help", "");
    } else if (!strcmp(action, "inventory") || !strcmp(action, "i")) {
        show_inventory(game);
    } else if (!strcmp(action, "go")) {
        if (argument) {
            go(game, argument);
        } else {
            say(game, "go_where", "");
        }
    } else if (!strcmp(action, "get") || !strcmp(action, "take") || !strcmp(action, "drop")) {
        bool dropping = !strcmp(action, "drop");
        if (argument) {
            char *name = join_words(argument, &save);
            transfer(game, dropping, name);
            free(name);
        } else {
            say(game, dropping ? "drop_what" : "get_what", "");
        }
    } else {
        say(game, "unknown", command);
    }
    free(lowered);
}

int main(void) {
    J *data = json_object_from_file("data.json");
    if (!data) {
        return 1;
    }
    Game game = {
        .rooms = get(data, "rooms"),
        .messages = get(data, "messages"),
        .inventory = json_object_new_array(),
        .current = str(get(data, "start")),
        .treasure = str(get(data, "treasure_room")),
        .active = true,
    };

    say(&game, "welcome", "");
    say(&game, "goal", "");
    char *line = NULL;
    size_t capacity = 0;
    while (game.active && strcmp(game.current, game.treasure)) {
        status(&game);
        fputs(str(get(game.messages, "prompt")), stdout);
        fflush(stdout);
        if (getline(&line, &capacity, stdin) < 0) {
            break;
        }
        handle(&game, line);
    }

    free(line);
    json_object_put(game.inventory);
    json_object_put(data);
    return 0;
}
