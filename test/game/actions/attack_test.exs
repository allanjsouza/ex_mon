defmodule ExMon.Game.Actions.AttackTest do
  @moduledoc false
  use ExUnit.Case

  import ExUnit.CaptureIO

  alias ExMon.Game
  alias ExMon.Game.Actions.Attack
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

  describe "attack/2" do
    test "when attacks with :move_avg life decreases in a range of 18~25" do
      capture_io(fn ->
        :ok == Attack.attack(:npc, :move_avg)
      end)

      assert %Player{life: npc_life} = Map.get(Game.info(), :npc)
      assert npc_life in 15..22
    end

    test "when attacks with :move_rnd life decreases in a range of 10~35" do
      capture_io(fn ->
        :ok == Attack.attack(:npc, :move_rnd)
      end)

      assert %Player{life: npc_life} = Map.get(Game.info(), :npc)
      assert npc_life in 5..30
    end

    test "when player attacks it displays some message" do
      messages =
        capture_io(fn ->
          :ok == Attack.attack(:npc, :move_avg)
        end)

      assert messages =~ ~r/NPC was attacked and take \d+ of damage/
    end

    test "when NPC attacks player's life decreases" do
      capture_io(fn ->
        :ok == Attack.attack(:player, :move_avg)
      end)

      assert %Player{life: player_life} = Map.get(Game.info(), :player)
      assert player_life in 75..82
    end

    test "when NPC attacks it displays some message" do
      messages =
        capture_io(fn ->
          :ok == Attack.attack(:player, :move_avg)
        end)

      assert messages =~ ~r/PLAYER was attacked and take \d+ of damage/
    end
  end
end
