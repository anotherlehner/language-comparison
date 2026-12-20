counts =
  IO.read(:stdio, :all)
  |> String.split()
  |> Enum.frequencies()

product =
  counts
  |> Enum.sort_by(fn {_id, count} -> -count end)
  |> Enum.take(3)
  |> Enum.map(fn {id, _count} -> String.to_integer(id) end)
  |> Enum.product()

IO.puts(product)
