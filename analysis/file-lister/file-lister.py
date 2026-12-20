import os
import sys

def list_files_in_current_directory():
    try:
        current_path = os.getcwd()
        print(f"--- Contents of Directory: {current_path} ---")
        entries = os.listdir(current_path)
        entries.sort()
        for entry in entries:
            print(f"- {entry}")
        print("---------------------------------------------")
    except Exception as e:
        print(f"An unexpected error occurred: {e}", file=sys.stderr)
        sys.exit(1)

if __name__ == "__main__":
    list_files_in_current_directory()
