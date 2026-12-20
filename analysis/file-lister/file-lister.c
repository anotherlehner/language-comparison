#include <stdio.h>
#include <dirent.h>
#include <errno.h>
#include <string.h>

static void list_files_in_current_directory(void) {
    const char *current_path = ".";
    DIR *dir = opendir(current_path);

    if (dir == NULL) {
        fprintf(stderr, "Error: Failed to open directory '%s'. Reason: %s\n",
                current_path, strerror(errno));
        return;
    }

    printf("--- Contents of Directory: %s ---\n", current_path);

    struct dirent *entry;
    while ((entry = readdir(dir)) != NULL) {
        printf("- %s\n", entry->d_name);
    }

    printf("----------------------------------\n");

    if (closedir(dir) == -1) {
        fprintf(stderr, "Warning: Failed to close directory stream.\n");
    }
}

int main(void) {
    list_files_in_current_directory();
    return 0;
}
