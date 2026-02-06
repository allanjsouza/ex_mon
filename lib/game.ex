defmodule ExMon.Game do
  use Agent

  alias ExMon.Player

  def start(npc, player) do
    initial_value = %{
      npc: npc,
      player: player,
      turn: :player,
      status: :started
    }

    Agent.start_link(fn -> initial_value end, name: __MODULE__)
  end

  def info, do: Agent.get(__MODULE__, & &1)

  def update(state), do: Agent.update(__MODULE__, fn _ -> update_game(state) end)

  def turn, do: Map.get(info(), :turn)

  def fetch_player(key), do: Map.get(info(), key)

  defp update_game(%{player: %Player{life: 0}} = state), do: Map.put(state, :status, :game_over)
  defp update_game(%{npc: %Player{life: 0}} = state), do: Map.put(state, :status, :game_over)

  defp update_game(state) do
    state
    |> Map.put(:status, :continue)
    |> update_turn()
  end

  defp update_turn(%{turn: :player} = state), do: Map.put(state, :turn, :npc)
  defp update_turn(%{turn: :npc} = state), do: Map.put(state, :turn, :player)
end
