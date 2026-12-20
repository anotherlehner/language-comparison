defmodule Day01 do
  def solve(input) do
    input
    |> String.trim()
    |> String.split("\n", trim: true)
    |> Enum.reduce({50, 0, 0}, fn
      <<"L", n::binary>>, {pos, p1, p2} -> process(pos, -String.to_integer(n), p1, p2)
      <<"R", n::binary>>, {pos, p1, p2} -> process(pos, String.to_integer(n), p1, p2)
    end)
    |> then(fn {_pos, p1, p2} -> {p1, p2} end)
  end

  defp process(pos, shift, p1, p2) do
    dir = if shift < 0, do: -1, else: 1
    steps = abs(shift)

    {final_pos, zeros_in_move} =
      Enum.reduce(1..steps, {pos, 0}, fn _, {p, z} ->
        np = Integer.mod(p + dir, 100)
        {np, if(np == 0, do: z + 1, else: z)}
      end)

    {final_pos, p1 + if(final_pos == 0, do: 1, else: 0), p2 + zeros_in_move}
  end
end

{part1, part2} = Day01.solve(File.read!("input.txt"))
IO.puts("Part 1: #{part1}\nPart 2: #{part2}")