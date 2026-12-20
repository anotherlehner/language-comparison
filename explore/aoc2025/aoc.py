import sys

def parse_line(line):
    if len(line) < 2: 
        raise ValueError(f"Input line too short: {line}")
    d = {'L': -1, 'R': 1}.get(line[0])
    if d is None: 
        raise ValueError(f"Invalid direction code '{line[0]}'")
    return d, int(line[1:])

def load_file(path):
    try:
        with open(path) as f: 
            return [parse_line(line.strip()) for line in f if line.strip()]
    except Exception as e:
        print(f"An unexpected error occurred: {e}", file=sys.stderr); return []

def enter_combination(turns):
    scale, passed_zero = 50, 0
    for sign, num in turns:
        scale = (scale + (sign * num)) % 100
        if scale < 0: 
            scale += 100
        if scale == 0: 
            passed_zero += 1
    print(f"Scale: {scale}, passed zero: {passed_zero} times.")

def main():
    turns = load_file("input.txt")
    if not turns: print("The resulting list is empty.")
    else: print("Starting combination entry..."); enter_combination(turns)

if __name__ == "__main__": main()