defmodule Counter do
  use Agent

  def start_link(initial_value), do: Agent.start_link(fn -> initial_value end, name: __MODULE__)
  def value, do: Agent.get(__MODULE__, & &1)
  def increment, do: Agent.update(__MODULE__, &(&1 + 1))
end

defmodule ZeroCounter do
  use Agent

  def start_link(initial \\ 0), do: Agent.start_link(fn -> initial end, name: __MODULE__)
  def increment, do: Agent.update(__MODULE__, &(&1 + 1))
  def value, do: Agent.get(__MODULE__, & &1)
end

defmodule CircularCounter do
  @max 99

  def start_link(initial \\ 0), do: Agent.start_link(fn -> initial end, name: __MODULE__)
  def increment(n), do: Agent.update(__MODULE__, &rem(&1 + n, @max + 1))
  def decrement(n), do: Agent.update(__MODULE__, &rem(&1 - n + @max + 1, @max + 1))
  def value, do: Agent.get(__MODULE__, & &1)
end

defmodule Input do
  def read_lines, do: File.stream!("input.txt") |> Enum.map(&String.trim/1)
  def line(lines, line_number), do: Enum.at(lines, line_number - 1)
end

defmodule Pass do
  def run do
    {time_microseconds, _} = :timer.tc(fn -> process_lines() end)
    IO.puts("Number of times 0 appeared: #{ZeroCounter.value()}")
    IO.puts("Program took #{time_microseconds / 1_000_000} seconds")
  end

  defp process_lines do
    lines = Input.read_lines()
    total_lines = length(lines)
    do_process_lines(lines, total_lines)
  end

  defp do_process_lines(lines, total_lines) do
    line_num = Counter.value()

    if line_num > total_lines do
      :ok
    else
      line = Input.line(lines, line_num)

      if line do
        Counter.increment()

        head = String.first(line)
        tail = String.slice(line, 1..-1//1)

        num =
          case Integer.parse(tail) do
            {n, ""} -> n
            :error -> 0
          end

        case head do
          "R" -> CircularCounter.increment(num)
          "L" -> CircularCounter.decrement(num)
          _ -> :ok
        end

        if CircularCounter.value() == 0 do
          ZeroCounter.increment()
        end
      end

      do_process_lines(lines, total_lines)
    end
  end
end

Counter.start_link(1)
{:ok, _} = CircularCounter.start_link(50)
{:ok, _} = ZeroCounter.start_link(0)

Pass.run()

