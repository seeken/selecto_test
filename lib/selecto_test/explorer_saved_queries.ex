defmodule SelectoTest.ExplorerSavedQueries do
  @moduledoc """
  Saved queries for the demo Explorers, stored in the `saved_views` table.

  Each Explorer keeps its own list (the row's `context` is
  `"explorer:" <> explorer_id`) and stores the canonical query string from
  `SelectoViews.State.to_query/1` under `params["query"]`. The demo has no
  users, so every visitor sees the same list.
  """

  @behaviour SelectoViews.SavedQueries

  import Ecto.Query
  alias SelectoTest.{Repo, SavedView}

  @impl true
  def list(_context, explorer_id) do
    from(v in SavedView, where: v.context == ^scope(explorer_id), order_by: [asc: v.name])
    |> Repo.all()
    |> Enum.flat_map(&entry/1)
  end

  @impl true
  def save(_context, explorer_id, %{name: name, query: query}) do
    scope = scope(explorer_id)
    view = Repo.get_by(SavedView, name: name, context: scope) || %SavedView{}

    view
    |> SavedView.changeset(%{name: name, context: scope, params: %{"query" => query}})
    |> Repo.insert_or_update()
    |> case do
      {:ok, view} -> {:ok, hd(entry(view))}
      {:error, _changeset} -> {:error, "Could not save the query."}
    end
  end

  @impl true
  def delete(_context, explorer_id, id) do
    with {int_id, ""} <- Integer.parse(id),
         %SavedView{} = view <- Repo.get_by(SavedView, id: int_id, context: scope(explorer_id)),
         {:ok, _} <- Repo.delete(view) do
      :ok
    else
      _ -> {:error, "Saved query not found."}
    end
  end

  defp scope(explorer_id), do: "explorer:" <> explorer_id

  defp entry(%SavedView{id: id, name: name, params: %{"query" => query}}) when is_binary(query),
    do: [%{id: Integer.to_string(id), name: name, query: query}]

  defp entry(_view), do: []
end
