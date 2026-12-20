SIGNS = { "L" => -1, "R" => 1 }.freeze

def parse_line(raw)
  line = raw.strip
  raise "Input line too short: #{line}" if line.length < 2
  code, rest = line[0], line[1..]
  num = Integer(rest, 10)
  sign = SIGNS.fetch(code) { raise "Invalid direction code '#{code}'. Expected 'L' or 'R'." }
  [sign, num]
rescue ArgumentError
  raise "Could not parse number from line: #{line}"
end

def enter_combination(turns)
  scale, zeros = turns.reduce([50, 0]) do |(s, z), (sign, num)|
    next_s = (((s + sign * num) % 100) + 100) % 100
    [next_s, z + (next_s.zero? ? 1 : 0)]
  end
  puts "Scale: #{scale}, passed zero: #{zeros} times."
end

begin
  turns = File.readlines("input2.txt", chomp: true).reject { |l| l.strip.empty? }.map { |l| parse_line(l) }
  if turns.empty?
    puts "The resulting list is empty."
  else
    puts "Starting combination entry..."
    enter_combination(turns)
  end
rescue StandardError => e
  warn e.message
end