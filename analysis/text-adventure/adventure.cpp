#include <algorithm>
#include <cctype>
#include <cwctype>
#include <fstream>
#include <iostream>
#include <map>
#include <sstream>
#include <stdexcept>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

namespace adventure {

struct Exit {
    std::string destination;
};

struct Message {
    std::string text;
};

struct Item {
    std::string name;

    bool operator==(const Item& other) const = default;
};

struct Room {
    std::string description;
    std::map<std::string, Exit> exits;
    std::vector<Item> items;
};

struct World {
    std::string start;
    std::string treasure_room;
    std::map<std::string, Room> rooms;
    std::map<std::string, Message> messages;
};

// Minimal standalone JSON parser tailored to the adventure world schema
class JsonParser {
public:
    explicit JsonParser(std::string_view src) : src_(src) {}

    World parse_world() {
        skip_ws();
        expect('{');
        World world;
        skip_ws();
        if (!try_consume('}')) {
            while (true) {
                std::string key = parse_string();
                skip_ws();
                expect(':');
                skip_ws();
                if (key == "start") {
                    world.start = parse_string();
                } else if (key == "treasure_room") {
                    world.treasure_room = parse_string();
                } else if (key == "rooms") {
                    world.rooms = parse_rooms();
                } else if (key == "messages") {
                    world.messages = parse_messages();
                } else {
                    skip_value();
                }
                skip_ws();
                if (try_consume('}')) break;
                expect(',');
                skip_ws();
            }
        }
        return world;
    }

private:
    std::string_view src_;
    std::size_t pos_ = 0;

    void skip_ws() {
        while (pos_ < src_.size() &&
               std::isspace(static_cast<unsigned char>(src_[pos_]))) {
            ++pos_;
        }
    }

    bool try_consume(char c) {
        if (pos_ < src_.size() && src_[pos_] == c) {
            ++pos_;
            return true;
        }
        return false;
    }

    void expect(char c) {
        if (!try_consume(c)) {
            throw std::runtime_error(std::string("Expected '") + c + "' in JSON");
        }
    }

    static int hex_val(char c) {
        if (c >= '0' && c <= '9') return c - '0';
        if (c >= 'a' && c <= 'f') return 10 + (c - 'a');
        if (c >= 'A' && c <= 'F') return 10 + (c - 'A');
        throw std::runtime_error("Invalid hex escape in JSON string");
    }

    static void append_utf8(std::string& out, unsigned int cp) {
        if (cp <= 0x7F) {
            out.push_back(static_cast<char>(cp));
        } else if (cp <= 0x7FF) {
            out.push_back(static_cast<char>(0xC0 | (cp >> 6)));
            out.push_back(static_cast<char>(0x80 | (cp & 0x3F)));
        } else if (cp <= 0xFFFF) {
            out.push_back(static_cast<char>(0xE0 | (cp >> 12)));
            out.push_back(static_cast<char>(0x80 | ((cp >> 6) & 0x3F)));
            out.push_back(static_cast<char>(0x80 | (cp & 0x3F)));
        } else {
            out.push_back(static_cast<char>(0xF0 | (cp >> 18)));
            out.push_back(static_cast<char>(0x80 | ((cp >> 12) & 0x3F)));
            out.push_back(static_cast<char>(0x80 | ((cp >> 6) & 0x3F)));
            out.push_back(static_cast<char>(0x80 | (cp & 0x3F)));
        }
    }

    std::string parse_string() {
        expect('"');
        std::string out;
        while (pos_ < src_.size()) {
            char c = src_[pos_++];
            if (c == '"') return out;
            if (c == '\\') {
                if (pos_ >= src_.size()) throw std::runtime_error("Unterminated escape");
                char esc = src_[pos_++];
                switch (esc) {
                    case '"': out.push_back('"'); break;
                    case '\\': out.push_back('\\'); break;
                    case '/': out.push_back('/'); break;
                    case 'b': out.push_back('\b'); break;
                    case 'f': out.push_back('\f'); break;
                    case 'n': out.push_back('\n'); break;
                    case 'r': out.push_back('\r'); break;
                    case 't': out.push_back('\t'); break;
                    case 'u': {
                        if (pos_ + 4 > src_.size()) {
                            throw std::runtime_error("Incomplete \\u escape");
                        }
                        unsigned int cp = 0;
                        for (int i = 0; i < 4; ++i) {
                            cp = (cp << 4) | static_cast<unsigned int>(hex_val(src_[pos_++]));
                        }
                        append_utf8(out, cp);
                        break;
                    }
                    default:
                        out.push_back(esc);
                        break;
                }
            } else {
                out.push_back(c);
            }
        }
        throw std::runtime_error("Unterminated string in JSON");
    }

    std::map<std::string, Message> parse_messages() {
        expect('{');
        std::map<std::string, Message> msgs;
        skip_ws();
        if (!try_consume('}')) {
            while (true) {
                std::string k = parse_string();
                skip_ws();
                expect(':');
                skip_ws();
                msgs.emplace(std::move(k), Message{parse_string()});
                skip_ws();
                if (try_consume('}')) break;
                expect(',');
                skip_ws();
            }
        }
        return msgs;
    }

    std::map<std::string, Exit> parse_exits() {
        expect('{');
        std::map<std::string, Exit> exits;
        skip_ws();
        if (!try_consume('}')) {
            while (true) {
                std::string dir = parse_string();
                skip_ws();
                expect(':');
                skip_ws();
                exits.emplace(std::move(dir), Exit{parse_string()});
                skip_ws();
                if (try_consume('}')) break;
                expect(',');
                skip_ws();
            }
        }
        return exits;
    }

    std::vector<Item> parse_items() {
        expect('[');
        std::vector<Item> items;
        skip_ws();
        if (!try_consume(']')) {
            while (true) {
                skip_ws();
                items.push_back(Item{parse_string()});
                skip_ws();
                if (try_consume(']')) break;
                expect(',');
            }
        }
        return items;
    }

    Room parse_room() {
        expect('{');
        Room room;
        skip_ws();
        if (!try_consume('}')) {
            while (true) {
                std::string key = parse_string();
                skip_ws();
                expect(':');
                skip_ws();
                if (key == "description") {
                    room.description = parse_string();
                } else if (key == "exits") {
                    room.exits = parse_exits();
                } else if (key == "items") {
                    room.items = parse_items();
                } else {
                    skip_value();
                }
                skip_ws();
                if (try_consume('}')) break;
                expect(',');
                skip_ws();
            }
        }
        return room;
    }

    std::map<std::string, Room> parse_rooms() {
        expect('{');
        std::map<std::string, Room> rooms;
        skip_ws();
        if (!try_consume('}')) {
            while (true) {
                std::string name = parse_string();
                skip_ws();
                expect(':');
                skip_ws();
                rooms.emplace(std::move(name), parse_room());
                skip_ws();
                if (try_consume('}')) break;
                expect(',');
                skip_ws();
            }
        }
        return rooms;
    }

    void skip_value() {
        skip_ws();
        if (pos_ >= src_.size()) return;
        char c = src_[pos_];
        if (c == '"') {
            (void)parse_string();
        } else if (c == '{') {
            ++pos_;
            skip_ws();
            if (!try_consume('}')) {
                while (true) {
                    (void)parse_string();
                    skip_ws();
                    expect(':');
                    skip_value();
                    skip_ws();
                    if (try_consume('}')) break;
                    expect(',');
                }
            }
        } else if (c == '[') {
            ++pos_;
            skip_ws();
            if (!try_consume(']')) {
                while (true) {
                    skip_value();
                    skip_ws();
                    if (try_consume(']')) break;
                    expect(',');
                }
            }
        } else {
            while (pos_ < src_.size() &&
                   src_[pos_] != ',' && src_[pos_] != '}' && src_[pos_] != ']') {
                ++pos_;
            }
        }
    }
};

class Game {
public:
    explicit Game(World world)
        : rooms_(std::move(world.rooms)),
          messages_(std::move(world.messages)),
          current_(std::move(world.start)),
          treasure_(std::move(world.treasure_room)) {}

    void run() {
        say("welcome");
        say("goal");
        std::string command;
        while (active_ && current_ != treasure_) {
            status();
            std::cout << messages_.at("prompt").text << std::flush;
            if (!std::getline(std::cin, command)) break;
            handle(command);
        }
    }

private:
    static inline const std::string kRule = std::string(50, '-');

    std::map<std::string, Room> rooms_;
    std::map<std::string, Message> messages_;
    std::vector<Item> inventory_;
    std::string treasure_;
    std::string current_;
    bool active_ = true;

    void say(const std::string& key, const std::string& value = "") const {
        std::string text = messages_.at(key).text;
        const std::string token = "{}";
        std::size_t pos = text.find(token);
        if (pos != std::string::npos) {
            text.replace(pos, token.size(), value);
        }
        std::cout << text << '\n';
    }

    template <typename Range>
    void say_list(const std::string& key, const Range& values) const {
        if (values.empty()) return;
        std::ostringstream joined;
        bool first = true;
        for (const auto& v : values) {
            if (!first) joined << ", ";
            joined << v;
            first = false;
        }
        say(key, joined.str());
    }

    Room& room() { return rooms_.at(current_); }
    const Room& room() const { return rooms_.at(current_); }
    std::map<std::string, Exit>& exits() { return room().exits; }
    std::vector<Item>& items() { return room().items; }

    bool has_item(std::string_view item_name) const {
        return std::any_of(inventory_.begin(), inventory_.end(),
                           [&](const Item& item) { return item.name == item_name; });
    }

    void status() const {
        const auto& r = room();
        std::cout << kRule << '\n';
        say("location", current_);
        std::cout << r.description << '\n';

        std::vector<std::string> exit_keys;
        exit_keys.reserve(r.exits.size());
        for (const auto& [dir, _] : r.exits) {
            exit_keys.push_back(dir);
        }
        say_list("exits", exit_keys);

        std::vector<std::string> item_names;
        item_names.reserve(r.items.size());
        for (const auto& item : r.items) {
            item_names.push_back(item.name);
        }
        say_list("items", item_names);

        std::cout << kRule << '\n';
    }

    void enter(const std::string& destination) {
        current_ = destination;
        if (current_ == treasure_) {
            say("game_over");
            say("win");
            active_ = false;
        }
    }

    void move(const std::string& direction) {
        auto& room_exits = exits();
        if (current_ == "Entrance Hall" && direction == "east") {
            if (has_item("