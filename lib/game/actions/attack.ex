defmodule ExMon.Game.Actions.Attack do
  alias ExMon.Game
  alias ExMon.Game.Status

  @move_avg_power 18..25
  @move_rnd_power 10..35

  def attack(opponent, type) do
    damage = calculate_damage(type)

    opponent
    |> Game.fetch_player()
    |> Map.get(:life)
    |> calculate_total_life(damage)
    |> update_life(opponent)
    |> update_game(opponent)

    Status.move_message(opponent, :attack, damage)
  end

  defp calculate_damage(:move_avg), do: Enum.random(@move_avg_power)
  defp calculate_damage(:move_rnd), do: Enum.random(@move_rnd_power)

  defp calculate_total_life(life, damage) when damage >= life, do: 0
  defp calculate_total_life(life, damage), do: life - damage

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
