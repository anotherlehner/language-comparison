using Printf

function list_directory_contents()
    current_dir = pwd()
    println("--- Listing contents of: $current_dir ---")
    try
        entries = readdir(current_dir)
        sort!(entries)
        for name in entries
            println(name)
        end 
    catch e
        @printf("An unexpected error occurred: %s\n", e)
    end
    println("------------------------------------")
end

list_directory_contents()