defmodule ExMon.Game.Status do
  def round_message(%{status: :started} = info) do
    display_info("\n====== Game started! ======\n", info)
  end

  def round_message(%{status: :continue, turn: player} = info) do
    display_info("\n====== It is #{display(player)}'s turn! ======\n", info)
  end

  def round_message(%{status: :game_over} = info) do
    display_info("\n====== GAME OVER ======\n", info)
  end

  def move_message(opponent, :attack, damage) do
    IO.puts("\n====== #{display(opponent)} was attacked and take #{damage} of damage ======\n")
  end

  def move_message(player, :heal, healing) do
    IO.puts("\n====== #{display(player)} has healed #{healing} life points ======\n")
  end

  def move_message(_player, :unknown, key) do
    IO.puts("\n====== Invalid move: #{key} ======\n")
  end

  defp display_info(round_msg, game_info) do
    IO.puts(round_msg)
    IO.puts("#{inspect(game_info, pretty: true)}")
    IO.puts("-------------------------------")
  end

  defp display(player) do
    player
    |> to_string()
    |> String.upcase()
  end
end
