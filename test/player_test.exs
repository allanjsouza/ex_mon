defmodule ExMon.PlayerTest do
  @moduledoc false
  use ExUnit.Case

  alias ExMon.Player

  describe "build/4" do
    test "builds a player (struct) with given params" do
      expected = %Player{
        name: "Player 1",
        life: 100,
        moves: %{move_avg: :regular, move_rnd: :risky, move_heal: :healing}
      }

      assert expected == Player.build("Player 1", :regular, :risky, :healing)
    end
  end
end
