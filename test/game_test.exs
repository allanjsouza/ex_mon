defmodule ExMon.GameTest do
  @moduledoc false
  use ExUnit.Case

  alias ExMon.{Game, Player}

  setup do
    player = %Player{name: "P1", life: 100, moves: %{}}
    npc = %Player{name: "Boss", life: 100, moves: %{}}

    {:ok, player: player, npc: npc}
  end

  describe "start/2" do
    test "starts the game state", %{player: player, npc: npc} do
      assert {:ok, _pid} = Game.start(npc, player)
    end
  end

  describe "info/0" do
    test "returns the current game state", %{player: player, npc: npc} do
      Game.start(npc, player)

      expected = %{
        npc: %ExMon.Player{life: 100, moves: %{}, name: "Boss"},
        player: %ExMon.Player{life: 100, moves: %{}, name: "P1"},
        status: :started,
        turn: :player
      }

      assert expected == Game.info()
    end
  end

  describe "update/1" do
    test "updates the game state", %{player: player, npc: npc} do
      Game.start(npc, player)

      new_state = %{
        npc: %ExMon.Player{life: 99, moves: %{}, name: "Boss"},
        player: %ExMon.Player{life: 65, moves: %{}, name: "P1"},
        status: :started,
        turn: :player
      }

      assert :ok == Game.update(new_state)

      expected = %{
        npc: %ExMon.Player{life: 99, moves: %{}, name: "Boss"},
        player: %ExMon.Player{life: 65, moves: %{}, name: "P1"},
        status: :continue,
        turn: :npc
      }

      assert expected == Game.info()
    end
  end

  describe "turn/0" do
    test "returns the current turn from game state", %{player: player, npc: npc} do
      Game.start(npc, player)

      assert :player == Game.turn()
    end
  end

  describe "fetch_player/1" do
    test "returns the player from game state", %{player: player, npc: npc} do
      Game.start(npc, player)

      assert player == Game.fetch_player(:player)
    end

    test "returns the player (NPC) from game state", %{player: player, npc: npc} do
      Game.start(npc, player)

      assert npc == Game.fetch_player(:npc)
    end
  end
end
