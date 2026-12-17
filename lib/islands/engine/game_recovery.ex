defmodule Islands.Engine.GameRecovery do
  @moduledoc """
  Makes processes under the top supervisor fault-tolerant.

  If any crashes (or is killed), it is immediately restarted and the system
  remains undisturbed.
  """

  use GenServer
  use PersistConfig

  alias __MODULE__
  alias Islands.Engine.{DynGameSup, GameServer}
  alias Islands.{Game, Player}

  @ets get_env(:ets_name)

  @spec start_link(term) :: GenServer.on_start()
  def start_link(_init_arg = :ok),
    do: GenServer.start_link(GameRecovery, :ok, name: GameRecovery)

  ## Callbacks

  @spec init(term) :: {:ok, term}
  def init(_init_arg = :ok), do: {:ok, restart_servers()}

  @spec handle_call(term, GenServer.from(), term) ::
          {:reply, [Game.overview()], term}
  def handle_call(:game_overviews, _from, :ok) do
    game_overviews =
      @ets
      |> :ets.match_object({{GameServer, :_}, :_})
      |> Enum.map(fn {{GameServer, _game_name}, game} ->
        Game.overview(game)
      end)
      |> Enum.sort()

    {:reply, game_overviews, :ok}
  end

  ## Private functions

  @spec restart_servers :: :ok
  defp restart_servers do
    @ets
    |> :ets.match_object({{GameServer, :_}, :_})
    |> Enum.each(fn {{GameServer, _game_name},
                     %Game{
                       name: name,
                       player1: %Player{name: who, gender: gender, pid: pid}
                     }} ->
      # Child may already be started...
      DynamicSupervisor.start_child(
        DynGameSup,
        {GameServer, {name, who, gender, pid}}
      )
    end)
  end
end
