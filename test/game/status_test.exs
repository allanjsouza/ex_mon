defmodule ExMon.Game.StatusTest do
  @moduledoc false
  use ExUnit.Case

  import ExUnit.CaptureIO

  alias ExMon.Game
  alias ExMon.Game.Status
  alias ExMon.Player

  setup do
    npc = %Player{
      life: 40,
      moves: %{move_avg: :quick_attack, move_heal: :protect, move_rnd: :hidden_power},
      name: "Eevee"
    }

    player = %Player{
      life: 100,
      moves: %{move_avg: :quick_attack, move_heal: :lightning_rod, move_rnd: :thunder_shock},
      name: "Pikachu"
    }

    {:ok, _pid} = Game.start(npc, player)

    :ok
  end

  describe "round_message/1" do
    test "game started message" do
      messages =
        capture_io(fn ->
          assert :ok == Status.round_message(Game.info())
        end)

      assert messages =~ "Game started!"
      assert messages =~ "status: :started"
      assert messages =~ "turn: :player"
    end

    test "in game message player's turn" do
      game_info = %{Game.info() | status: :continue, turn: :player}

      messages =
        capture_io(fn ->
          assert :ok == Status.round_message(game_info)
        end)

      assert messages =~ "It is PLAYER's turn!"
      assert messages =~ "status: :continue"
      assert messages =~ "turn: :player"
    end

    test "in game message NPC's turn" do
      game_info = %{Game.info() | status: :continue, turn: :npc}

      messages =
        capture_io(fn ->
          assert :ok == Status.round_message(game_info)
        end)

      assert messages =~ "It is NPC's turn!"
      assert messages =~ "status: :continue"
      assert messages =~ "turn: :npc"
    end

    test "game over message" do
      game_info = %{Game.info() | status: :game_over}

      messages =
        capture_io(fn ->
          assert :ok == Status.round_message(game_info)
        end)

      assert messages =~ "GAME OVER"
      assert messages =~ "status: :game_over"
    end
  end

  describe "move_message/3" do
    test "when is a player attack move message" do
      messages =
        capture_io(fn ->
          assert :ok == Status.move_message(:npc, :attack, 18)
        end)

      assert messages =~ "NPC was attacked and take 18 of damage"
    end

    test "when is a NPC attack move message" do
      messages =
        capture_io(fn ->
          assert :ok == Status.move_message(:player, :attack, 18)
        end)

      assert messages =~ "PLAYER was attacked and take 18 of damage"
    end

    test "when is a healing move message" do
      messages =
        capture_io(fn ->
          assert :ok == Status.move_message(:player, :heal, 18)
        end)

      assert messages =~ "PLAYER has healed 18 life points"
    end

    test "when is a UNKNOWN move message" do
      messages =
        capture_io(fn ->
          assert :ok == Status.move_message(:player, :unknown, :iron_tail)
        end)

      assert messages =~ "Invalid move: iron_tail"
    end
  end
end
