#include <ncurses.h>
#include <ctype.h>
#include <stdbool.h>
#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

enum {
    ROOM_COUNT = 3,
    ITEM_COUNT = 3,
    DIR_COUNT = 4,
    NONE = -1,
    INPUT_MAX = 128,
    LOG_LINES = 200,
    LOG_WIDTH = 256
};

static char log_lines[LOG_LINES][LOG_WIDTH];
static int log_start, log_count;

static void log_message(const char *format, ...) {
    int index = (log_start + log_count) % LOG_LINES;
    if (log_count == LOG_LINES) {
        log_start = (log_start + 1) % LOG_LINES;
    } else {
        ++log_count;
    }
    va_list args;
    va_start(args, format);
    vsnprintf(log_lines[index], LOG_WIDTH, format, args);
    va_end(args);
}

typedef enum {
    DIR_NORTH,
    DIR_SOUTH,
    DIR_EAST,
    DIR_WEST
} Direction;

typedef struct {
    const char *name;
    const char *description;
    int exits[DIR_COUNT];
} Room;

typedef struct {
    const char *name;
    int room;
    bool carried;
} Item;

typedef struct {
    Room rooms[ROOM_COUNT];
    Item items[ITEM_COUNT];
    int current_room;
    bool running;
} Game;

static const char *dir_name(Direction d) {
    switch (d) {
        case DIR_NORTH: return "north";
        case DIR_SOUTH: return "south";
        case DIR_EAST:  return "east";
        case DIR_WEST:  return "west";
        default:        return "unknown";
    }
}

static int parse_dir(const char *s) {
    if (!s) return NONE;
    if (strcmp(s, "north") == 0 || strcmp(s, "n") == 0) return DIR_NORTH;
    if (strcmp(s, "south") == 0 || strcmp(s, "s") == 0) return DIR_SOUTH;
    if (strcmp(s, "east")  == 0 || strcmp(s, "e") == 0) return DIR_EAST;
    if (strcmp(s, "west")  == 0 || strcmp(s, "w") == 0) return DIR_WEST;
    return NONE;
}

static char *to_lower_inplace(char *s) {
    for (char *p = s; *p; ++p) {
        *p = (char)tolower((unsigned char)*p);
    }
    return s;
}

static char *trim_inplace(char *s) {
    while (*s && isspace((unsigned char)*s)) ++s;
    size_t len = strlen(s);
    while (len > 0 && isspace((unsigned char)s[len - 1])) {
        s[--len] = '\0';
    }
    return s;
}

static void game_init(Game *g) {
    g->current_room = 0;
    g->running = true;

    for (int i = 0; i < ROOM_COUNT; ++i) {
        for (int d = 0; d < DIR_COUNT; ++d) {
            g->rooms[i].exits[d] = NONE;
        }
    }

    g->rooms[0].name = "Foyer";
    g->rooms[0].description = "A quiet stone foyer with dust motes on the floor.";
    g->rooms[0].exits[DIR_NORTH] = 1;
    g->rooms[0].exits[DIR_EAST]  = 2;

    g->rooms[1].name = "Study";
    g->rooms[1].description = "Tall bookshelves line the walls beside an oak desk.";
    g->rooms[1].exits[DIR_SOUTH] = 0;

    g->rooms[2].name = "Courtyard";
    g->rooms[2].description = "Open sky above mossy flagstones and a dry fountain.";
    g->rooms[2].exits[DIR_WEST] = 0;

    g->items[0] = (Item){ .name = "key",     .room = 0, .carried = false };
    g->items[1] = (Item){ .name = "journal", .room = 1, .carried = false };
    g->items[2] = (Item){ .name = "lantern", .room = 2, .carried = false };
}

static int find_item_in_room(const Game *g, const char *name, int room) {
    for (int i = 0; i < ITEM_COUNT; ++i) {
        if (!g->items[i].carried && g->items[i].room == room && strcmp(g->items[i].name, name) == 0) {
            return i;
        }
    }
    return NONE;
}

static int find_carried_item(const Game *g, const char *name) {
    for (int i = 0; i < ITEM_COUNT; ++i) {
        if (g->items[i].carried && strcmp(g->items[i].name, name) == 0) {
            return i;
        }
    }
    return NONE;
}

static void cmd_look(const Game *g) {
    const Room *r = &g->rooms[g->current_room];
    log_message("== %s ==", r->name);
    log_message("%s", r->description);

    char line[LOG_WIDTH] = "Items here:";
    bool any_item = false;
    for (int i = 0; i < ITEM_COUNT; ++i) {
        if (!g->items[i].carried && g->items[i].room == g->current_room) {
            size_t used = strlen(line);
            snprintf(line + used, sizeof(line) - used, " %s", g->items[i].name);
            any_item = true;
        }
    }
    log_message("%s%s", line, any_item ? "" : " none");

    strcpy(line, "Exits:");
    bool any_exit = false;
    for (int d = 0; d < DIR_COUNT; ++d) {
        int dest = r->exits[d];
        if (dest != NONE) {
            size_t used = strlen(line);
            snprintf(line + used, sizeof(line) - used, " %s (%s)",
                     dir_name((Direction)d), g->rooms[dest].name);
            any_exit = true;
        }
    }
    log_message("%s%s", line, any_exit ? "" : " none");
}

static void cmd_go(Game *g, const char *arg) {
    int dir = parse_dir(arg);
    if (dir == NONE) {
        log_message("Go where? Try north, south, east, or west.");
        return;
    }
    int dest = g->rooms[g->current_room].exits[dir];
    if (dest == NONE) {
        log_message("There is no exit to the %s.", dir_name((Direction)dir));
        return;
    }
    g->current_room = dest;
    cmd_look(g);
}

static void cmd_get(Game *g, const char *arg) {
    if (!arg || *arg == '\0') {
        log_message("Pick up what?");
        return;
    }
    int idx = find_item_in_room(g, arg, g->current_room);
    if (idx == NONE) {
        log_message("No %s here.", arg);
        return;
    }
    g->items[idx].carried = true;
    g->items[idx].room = NONE;
    log_message("Picked up %s.", g->items[idx].name);
}

static void cmd_drop(Game *g, const char *arg) {
    if (!arg || *arg == '\0') {
        log_message("Put down what?");
        return;
    }
    int idx = find_carried_item(g, arg);
    if (idx == NONE) {
        log_message("You are not carrying %s.", arg);
        return;
    }
    g->items[idx].carried = false;
    g->items[idx].room = g->current_room;
    log_message("Put down %s.", g->items[idx].name);
}

static void cmd_inventory(const Game *g) {
    char line[LOG_WIDTH] = "Carrying:";
    bool any = false;
    for (int i = 0; i < ITEM_COUNT; ++i) {
        if (g->items[i].carried) {
            size_t used = strlen(line);
            snprintf(line + used, sizeof(line) - used, " %s", g->items[i].name);
            any = true;
        }
    }
    log_message("%s%s", line, any ? "" : " nothing");
}

static void cmd_help(void) {
    log_message("Commands: look, go <dir>, get <item>, drop <item>, inv, help, quit");
}

static void handle_line(Game *g, char *line) {
    char *clean = to_lower_inplace(trim_inplace(line));
    if (*clean == '\0') return;

    log_message("> %s", clean);
    char *verb = clean;
    char *arg = clean;
    while (*arg && !isspace((unsigned char)*arg)) ++arg;
    if (*arg) {
        *arg++ = '\0';
        arg = trim_inplace(arg);
        if (!*arg) arg = NULL;
    } else {
        arg = NULL;
    }

    if (strcmp(verb, "look") == 0 || strcmp(verb, "l") == 0) {
        cmd_look(g);
    } else if (strcmp(verb, "go") == 0 || strcmp(verb, "move") == 0) {
        cmd_go(g, arg);
    } else if (parse_dir(verb) != NONE && !arg) {
        cmd_go(g, verb);
    } else if (strcmp(verb, "get") == 0 || strcmp(verb, "take") == 0) {
        cmd_get(g, arg);
    } else if (strcmp(verb, "drop") == 0 || strcmp(verb, "put") == 0) {
        cmd_drop(g, arg);
    } else if (strcmp(verb, "inv") == 0 || strcmp(verb, "inventory") == 0) {
        cmd_inventory(g);
    } else if (strcmp(verb, "help") == 0 || strcmp(verb, "h") == 0) {
        cmd_help();
    } else if (strcmp(verb, "quit") == 0 || strcmp(verb, "exit") == 0) {
        g->running = false;
    } else {
        log_message("Unknown command. Type 'help' for options.");
    }
}

static void frame(int top, int height, int width, const char *title) {
    mvhline(top, 0, ACS_HLINE, width);
    mvhline(top + height - 1, 0, ACS_HLINE, width);
    mvvline(top, 0, ACS_VLINE, height);
    mvvline(top, width - 1, ACS_VLINE, height);
    mvaddch(top, 0, ACS_ULCORNER);
    mvaddch(top, width - 1, ACS_URCORNER);
    mvaddch(top + height - 1, 0, ACS_LLCORNER);
    mvaddch(top + height - 1, width - 1, ACS_LRCORNER);
    mvaddnstr(top, 2, title, width - 4);
}

static void draw(const char *input, int *scroll) {
    int rows, cols;
    getmaxyx(stdscr, rows, cols);
    erase();
    if (rows < 8 || cols < 20) {
        mvaddnstr(0, 0, "Resize terminal (minimum 20x8).", cols - 1);
        refresh();
        return;
    }

    int log_height = rows * 4 / 5;
    if (log_height > rows - 3) log_height = rows - 3;
    frame(0, log_height, cols, " Adventure Log ");
    frame(log_height, rows - log_height, cols, " Command Input ");

    int width = cols - 2, total = 0;
    for (int i = 0; i < log_count; ++i) {
        size_t len = strlen(log_lines[(log_start + i) % LOG_LINES]);
        total += len ? (int)((len + width - 1) / width) : 1;
    }
    int max_scroll = total > log_height - 2 ? total - (log_height - 2) : 0;
    if (*scroll > max_scroll) *scroll = max_scroll;
    int skip = max_scroll - *scroll;
    int row = 1;
    for (int i = 0; i < log_count && row < log_height - 1; ++i) {
        const char *line = log_lines[(log_start + i) % LOG_LINES];
        size_t len = strlen(line);
        for (size_t offset = 0; (offset < len || offset == 0) && row < log_height - 1; offset += width) {
            if (skip > 0) --skip;
            else mvaddnstr(row++, 1, line + offset, width);
        }
    }

    size_t len = strlen(input);
    int input_width = cols - 5;
    const char *visible = input + (len > (size_t)input_width ? len - input_width : 0);
    mvprintw(log_height + 1, 1, "> %s", visible);
    move(log_height + 1, 3 + (int)strlen(visible));
    refresh();
}

int main(void) {
    SCREEN *screen = newterm(NULL, stdout, stdin);
    if (!screen) {
        fprintf(stderr, "Could not initialize ncurses terminal.\n");
        return EXIT_FAILURE;
    }
    if (raw() == ERR || noecho() == ERR || keypad(stdscr, TRUE) == ERR) {
        endwin();
        delscreen(screen);
        fprintf(stderr, "Could not configure ncurses terminal.\n");
        return EXIT_FAILURE;
    }

    Game game;
    game_init(&game);
    log_message("Welcome to the C TUI Adventure!");
    cmd_help();
    cmd_look(&game);

    char input[INPUT_MAX] = "";
    size_t length = 0;
    int status = EXIT_SUCCESS, scroll = 0;
    while (game.running) {
        draw(input, &scroll);
        int key = getch();
        if (key == ERR) {
            status = EXIT_FAILURE;
            break;
        } else if (key == 3 || key == 4 || key == 27) {
            break;
        } else if (key == '\n' || key == '\r' || key == KEY_ENTER) {
            handle_line(&game, input);
            length = 0;
            input[0] = '\0';
            scroll = 0;
        } else if (key == KEY_PPAGE) {
            scroll += 5;
        } else if (key == KEY_NPAGE) {
            scroll = scroll > 5 ? scroll - 5 : 0;
        } else if (key == KEY_BACKSPACE || key == 127 || key == '\b') {
            if (length) input[--length] = '\0';
        } else if (key >= 0 && key <= 255 && isprint((unsigned char)key) && length + 1 < sizeof(input)) {
            input[length++] = (char)key;
            input[length] = '\0';
        }
    }
    endwin();
    delscreen(screen);
    if (status != EXIT_SUCCESS) fprintf(stderr, "Could not read terminal input.\n");
    return status;
}
