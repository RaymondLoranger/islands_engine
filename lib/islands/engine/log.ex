defmodule Islands.Engine.Log do
  use File.Only.Logger

  alias Islands.Engine.GameServer

  error :terminating, {reason, game, env} do
    """
    \nTerminating game...
    • Server: #{GameServer.via(game.name) |> inspect() |> maybe_break(10)}
    • Server PID: #{inspect(self())}
    • 'handle_call' request: #{inspect(game.request) |> maybe_break(25)}
    • 'terminate' reason: #{inspect(reason) |> maybe_break(22)}
    • Game being terminated: #{inspect(game) |> maybe_break(25)}
    #{from(env, __MODULE__)}\
    """
  end

  info :terminating, {reason, game, env} do
    """
    \nTerminating game...
    • Server: #{GameServer.via(game.name) |> inspect() |> maybe_break(10)}
    • Server PID: #{inspect(self())}
    • 'handle_call' request: #{inspect(game.request) |> maybe_break(25)}
    • 'terminate' reason: #{inspect(reason) |> maybe_break(22)}
    • Game being terminated: #{inspect(game) |> maybe_break(25)}
    #{from(env, __MODULE__)}\
    """
  end

  info :save, {game, env} do
    """
    \nSaving game...
    • Server: #{GameServer.via(game.name) |> inspect() |> maybe_break(10)}
    • Server PID: #{inspect(self())}
    • 'handle_call' request: #{inspect(game.request) |> maybe_break(25)}
    • Game being saved: #{inspect(game) |> maybe_break(20)}
    #{from(env, __MODULE__)}\
    """
  end

  info :spawning, {game_name, player1_name, env} do
    """
    \nSpawning game server process...
    • Game name: #{game_name}
    • Player 1 name: #{player1_name}
    • Server PID: #{inspect(self())}
    #{from(env, __MODULE__)}\
    """
  end

  info :restarted, {game_name, player1_name, env} do
    """
    \nRestarted game server process...
    • Game name: #{game_name}
    • Player 1 name: #{player1_name}
    • Server PID: #{inspect(self())}
    #{from(env, __MODULE__)}\
    """
  end

  info :timeout, {timeout, game, env} do
    """
    \nGame server process timed out...
    • Game name: #{game.name}
    • Timeout: #{round(timeout / 1000 / 60)} min
    • Server PID: #{inspect(self())}
    #{from(env, __MODULE__)}\
    """
  end
end
