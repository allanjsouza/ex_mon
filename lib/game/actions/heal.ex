defmodule ExMon.Game.Actions.Heal do
  @max_life 100
  @heal_power 18..25

  alias ExMon.Game
  alias ExMon.Game.Status

  def heal(player) do
    healing = Enum.random(@heal_power)

    player
    |> Game.fetch_player()
    |> Map.get(:life)
    |> calculate_total_life(healing)
    |> update_life(player)
    |> update_game(player)

    Status.move_message(player, :heal, healing)
  end

  defp calculate_total_life(life, healing) when life + healing >= @max_life, do: @max_life
  defp calculate_total_life(life, healing), do: life + healing

  defp update_life(life, player) do
    player
    |> Game.fetch_player()
    |> Map.put(:life, life)
  end

  defp update_game(player_data, player) do
    Game.info()
    |> Map.put(player, player_data)
    |> Game.update()
  end
end
