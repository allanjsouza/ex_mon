defmodule ExMon.Game.ActionsTest do
  @moduledoc false
  use ExUnit.Case

  import ExUnit.CaptureIO

  alias ExMon.Game
  alias ExMon.Game.Actions
  alias ExMon.Player

  setup do
    npc = %Player{
      life: 40,
      moves: %{move_avg: :quick_attack, move_heal: :protect, move_rnd: :hidden_power},
      name: "Eevee"
    }

    player = %Player{
      life: 80,
      moves: %{move_avg: :quick_attack, move_heal: :lightning_rod, move_rnd: :thunder_shock},
      name: "Pikachu"
    }

    {:ok, _pid} = Game.start(npc, player)

    {:ok, player: player, npc: npc}
  end

  describe "fetch_move/1" do
    test "when the move exists returns the move" do
      assert {:ok, :move_avg} == Actions.fetch_move(:quick_attack)
      assert {:ok, :move_rnd} == Actions.fetch_move(:thunder_shock)
      assert {:ok, :move_heal} == Actions.fetch_move(:lightning_rod)
    end

    test "when the move does not exists returns error" do
      assert {:error, :iron_tail} == Actions.fetch_move(:iron_tail)
    end

    test "when the move exists but it is not players' turn returns error" do
      assert {:error, :hidden_power} == Actions.fetch_move(:hidden_power)
    end
  end

  describe "attack/1" do
    test "perform the attack according to player's turn", %{npc: npc} do
      capture_io(fn ->
        :ok = Actions.attack(:move_avg)
      end)

      assert %Player{life: npc_life} = Map.get(Game.info(), :npc)
      assert npc_life < npc.life
    end

    test "perform the attack according to player's turn (NPC)", %{player: player} do
      :ok = Game.info() |> Game.update()

      capture_io(fn ->
        :ok = Actions.attack(:move_avg)
      end)

      assert %Player{life: player_life} = Map.get(Game.info(), :player)
      assert player_life < player.life
    end
  end

  describe "heal/0" do
    test "perform the heal according to player's turn", %{player: player} do
      capture_io(fn ->
        :ok = Actions.heal()
      end)

      assert %Player{life: player_life} = Map.get(Game.info(), :player)
      assert player_life > player.life
    end

    test "perform the heal according to player's turn (NPC)", %{npc: npc} do
      :ok = Game.info() |> Game.update()

      capture_io(fn ->
        :ok = Actions.heal()
      end)

      assert %Player{life: npc_life} = Map.get(Game.info(), :npc)
      assert npc_life > npc.life
    end
  end
end
