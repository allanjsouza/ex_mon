defmodule ExMon do
  @moduledoc """
  Documentation for `ExMon`.
  """
  alias ExMon.Game.{Actions, Status}
  alias ExMon.{Game, Player}

  @npc_moves [:move_avg, :move_rnd, :move_heal]

  @doc """
  Hello world.

  ## Examples

      iex> ExMon.hello()
      :world

  """
  def hello do
    :world
  end

  def create_player(name, move_avg, move_rnd, move_heal) do
    Player.build(name, move_avg, move_rnd, move_heal)
  end

  def start_game(player) do
    "Robotinik"
    |> create_player(:punch, :kick, :heal)
    |> Game.start(player)

    Status.round_message(Game.info())
  end

  def make_move(key) do
    Game.info()
    |> Map.get(:status)
    |> handle_status(key)
  end

  defp handle_status(:game_over = _status, _move_key), do: Status.round_message(Game.info())

  defp handle_status(_status, move_key) do
    move_key
    |> Actions.fetch_move()
    |> do_move()

    npc_move(Game.info())
  end

  defp do_move({:ok, move_type}) do
    case move_type do
      :move_heal -> Actions.heal()
      type -> Actions.attack(type)
    end

    Status.round_message(Game.info())
  end

  defp do_move({:error, key}), do: Status.move_message(:player, :unknown, key)

  defp npc_move(%{turn: :npc, status: :continue} = _info) do
    do_move({:ok, Enum.random(@npc_moves)})
  end

  defp npc_move(_info), do: :ok
end
