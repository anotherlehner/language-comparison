#include <iostream>
#include <vector>
#include <algorithm>
#include <filesystem>
#include <string>

namespace fs = std::filesystem;

int main() {
    fs::path current_path;
    try {
        current_path = fs::current_path();
    } catch (const fs::filesystem_error& e) {
        std::cerr << "Error getting current path: " << e.what() << std::endl;
        return 1;
    }

    std::cout << "--- Listing contents of: " << current_path << " ---" << std::endl;

    std::vector<std::string> entries;
    try {
        for (const auto& entry : fs::directory_iterator(current_path)) {
            entries.push_back(entry.path().filename().string());
        }
    } catch (const fs::filesystem_error& e) {
        std::cerr << "Error reading directory: " << e.what() << std::endl;
        return 1;
    }

    std::sort(entries.begin(), entries.end());

    for (const auto& entry_name : entries) {
        std::cout << entry_name << '\n';
    }

    std::cout << "-----------------------------------------------\n";

    return 0;
}