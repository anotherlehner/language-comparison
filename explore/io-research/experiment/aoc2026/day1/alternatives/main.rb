product =
  STDIN.read
    .split
    .map(&:to_i)
    .tally
    .sort_by { |_, count| -count }
    .take(3)
    .map(&:first)
    .reduce(:*)

puts product
