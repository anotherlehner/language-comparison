defmodule FileLister do
  def main do
    with {:ok, path} <- File.cwd(),
         {:ok, files} <- File.list(path) do
      IO.puts("--- Contents of Directory: #{path} ---")
      Enum.each(files, &IO.puts/1)
    else
      {:error, reason} ->
        IO.puts(:stderr, "ERROR: Could not list directory. Reason: #{reason}")
    end

    IO.puts("------------------------------------")
  end
end

FileLister.main()
