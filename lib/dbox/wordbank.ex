defmodule Dbox.WordBank do
  use Ash.Domain
  require Ash.Query

  resources do
    resource Dbox.WordBank.Word
  end

  @word_map %{
          1 => :first,
          2 => :second,
          3 => :third,
          4 => :fourth,
          5 => :fifth,
          6 => :sixth,
          7 => :seventh,
          8 => :eighth,
          9 => :ninth,
          10 => :tenth,
          11 => :eleventh,
          12 => :twelfth,
  }

  def get_random_from(number \\ 3, grade \\ 5) do
    number = if is_integer(number), do: number, else: String.to_integer(number)
    grade = if is_integer(grade), do: grade, else: String.to_integer(grade)
    do_get_random_from(number, grade)
  end

  defp do_get_random_from(number, grade) when grade < 12 do
    Map.merge(%{grade => get_random(number, grade)}, get_random_from(number, grade + 1))
  end

  defp do_get_random_from(number, grade) do
    %{grade => get_random(number, grade)}
  end

  def get_random(number \\ 3, grade \\ :fifth)

  def get_random(number, grade) when is_atom(grade) do
    number = if is_integer(number) do
      number
    else
      String.to_integer(number)
    end
    Dbox.WordBank.Word
    |> Ash.Query.for_read(:random, %{count: number, grade: grade})
    |> Ash.read!()
    |> Enum.map(fn word -> word.spelling end)
  end

  def get_random(number, grade) do
    grade = if is_integer(grade) do
      grade
    else
      String.to_integer(grade)
    end
    #grade_atom = case grade do
    #  6 -> :sixth
    #  7 -> :seventh
    #  8 -> :eighth
    #  9 -> :ninth
    #  10 -> :tenth
    #  11 -> :eleventh
    #  12 -> :twelfth
    #  _ -> :fifth
    #end
    get_random(number, @word_map[grade])
  end

end
