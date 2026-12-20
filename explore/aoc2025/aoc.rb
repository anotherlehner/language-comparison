def parse_line(line)
  raise "Input line too short: #{line}" if line.length < 2
  
  direction_code = line[0]
  d = case direction_code
      when 'L' then -1
      when 'R' then 1
      else raise "Invalid direction code '#{direction_code}'"
      end

  num = line[1..-1].to_i
  return d, num
end

def load_file(path)
  turns = []
  begin
    File.foreach(path) do |line|
      stripped_line = line.strip
      turns << parse_line(stripped_line) unless stripped_line.empty?
    end
    turns
  rescue StandardError => e
    warn "An unexpected error occurred: #{e.message}"
    []
  end
end

def enter_combination(turns)
  scale = 50
  passed_zero = 0
  
  turns.each do |sign, num|
    scale = (scale + (sign * num)) % 100
    scale += 100 if scale < 0
    passed_zero += 1 if scale == 0
  end
  
  puts "Scale: #{scale}, passed zero: #{passed_zero} times."
end

def main
  turns = load_file("input.txt")
  
  if turns.empty?
    puts "The resulting list is empty."
  else
    puts "Starting combination entry..."
    enter_combination(turns)
  end
end

main if $PROGRAM_NAME == __FILE__