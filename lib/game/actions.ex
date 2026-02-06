defmodule ExMon.Game.Actions do
  alias ExMon.Game
  alias ExMon.Game.Actions.{Attack, Heal}

  def fetch_move(key) do
    :player
    |> Game.fetch_player()
    |> Map.get(:moves)
    |> find_move(key)
  end

  def attack(move_type) do
    case Game.turn() do
      :player -> Attack.attack(:npc, move_type)
      :npc -> Attack.attack(:player, move_type)
    end
  end

  def heal do
    Heal.heal(Game.turn())
  end

  defp find_move(moves, key) do
    Enum.find_value(moves, {:error, key}, fn {type, move} ->
      if move == key, do: {:ok, type}
    end)
  end
end
