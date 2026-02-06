defmodule ExMonTest do
  @moduledoc false
  use ExUnit.Case

  import ExUnit.CaptureIO

  alias ExMon.Game
  alias ExMon.Player

  doctest ExMon

  test "greets the world" do
    assert ExMon.hello() == :world
  end

  describe "create_player/4" do
    test "returns a player" do
      expected = %Player{
        life: 100,
        moves: %{move_avg: :quick_attack, move_heal: :lightning_rod, move_rnd: :thunder_shock},
        name: "Pikachu"
      }

      assert expected ==
               ExMon.create_player("Pikachu", :quick_attack, :thunder_shock, :lightning_rod)
    end
  end

  describe "start_game/1" do
    test "when starting the game display message" do
      player = %Player{
        life: 100,
        moves: %{move_avg: :spin_dash, move_heal: :heal, move_rnd: :boost},
        name: "Sonic"
      }

      messages =
        capture_io(fn ->
          assert :ok == ExMon.start_game(player)
        end)

      assert messages =~ "====== Game started! ======"
      assert messages =~ "status: :started"
      assert messages =~ "turn: :player"
    end
  end

  describe "make_move/1" do
    setup do
      player = %Player{
        life: 100,
        moves: %{move_avg: :spin_dash, move_heal: :heal, move_rnd: :boost},
        name: "Sonic"
      }

      {:ok, player: player}
    end

    test "when move (key) is valid, do the move and also NPC moves", %{player: player} do
      # Avoid printing messages
      capture_io(fn -> ExMon.start_game(player) end)

      messages =
        capture_io(fn ->
          assert :ok == ExMon.make_move(:spin_dash)
        end)

      assert messages =~ "NPC was attacked"
      assert messages =~ "====== It is NPC's turn! ======"
      assert messages =~ "====== It is PLAYER's turn! ======"
    end

    test "when move (key) is invalid, do the move and also NPC moves", %{player: player} do
      # Avoid printing messages
      capture_io(fn -> ExMon.start_game(player) end)

      messages =
        capture_io(fn ->
          assert :ok == ExMon.make_move(:thunder_shock)
        end)

      assert messages =~ "====== Invalid move: thunder_shock ======"
    end

    test "when game is already over, the move does not take any effect", %{player: player} do
      # Avoid printing messages
      capture_io(fn -> ExMon.start_game(player) end)

      Game.info()
      |> Map.put(:player, %{player | life: 0})
      |> Game.update()

      messages =
        capture_io(fn ->
          assert :ok == ExMon.make_move(:spin_dash)
        end)

      assert messages =~ "====== GAME OVER ======"
    end
  end
end
