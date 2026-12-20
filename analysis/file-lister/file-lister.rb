def list_directory_contents
  current_dir = Dir.pwd
  puts "--- Listing contents of: #{current_dir} ---"
  begin
    Dir.children(current_dir).sort.each { |file| puts file }
    puts "------------------------------------"
  rescue SystemCallError => e
    puts "ERROR: Failed to read directory."
    puts "Reason: #{e.message}"
    puts "------------------------------------"
  end
end

list_directory_contents