defmodule ExMon.Game.Actions.HealTest do
  @moduledoc false
  use ExUnit.Case

  import ExUnit.CaptureIO

  alias ExMon.Game
  alias ExMon.Game.Actions.Heal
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

    {:ok, player: player}
  end

  describe "heal/1" do
    test "when player has no damage life does not increase" do
      messages =
        capture_io(fn ->
          assert :ok == Heal.heal(:player)
        end)

      assert messages =~ ~r/PLAYER has healed \d+ life points/
      assert %Player{life: 100} = Map.get(Game.info(), :player)
    end

    test "when player has been damaged life increase according to range", %{player: player} do
      Game.info()
      |> Map.put(:player, %{player | life: 40})
      |> Game.update()

      messages =
        capture_io(fn ->
          assert :ok == Heal.heal(:player)
        end)

      assert messages =~ ~r/PLAYER has healed \d+ life points/
      assert %Player{life: healed_life} = Map.get(Game.info(), :player)
      assert healed_life in 58..65
    end

    test "when player has little damage life does not pass its max", %{player: player} do
      Game.info()
      |> Map.put(:player, %{player | life: 99})
      |> Game.update()

      messages =
        capture_io(fn ->
          assert :ok == Heal.heal(:player)
        end)

      assert messages =~ ~r/PLAYER has healed \d+ life points/
      assert %Player{life: 100} = Map.get(Game.info(), :player)
    end

    test "the NPC can also heal" do
      messages =
        capture_io(fn ->
          assert :ok == Heal.heal(:npc)
        end)

      assert messages =~ ~r/NPC has healed \d+ life points/
      assert %Player{life: healed_life} = Map.get(Game.info(), :npc)
      assert healed_life in 58..65
    end
  end
end
