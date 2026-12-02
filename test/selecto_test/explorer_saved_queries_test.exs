defmodule SelectoTest.ExplorerSavedQueriesTest do
  use SelectoTest.DataCase, async: true

  alias SelectoTest.ExplorerSavedQueries, as: Store

  test "saves, lists per explorer, overwrites by name and deletes" do
    assert {:ok, %{id: id, name: "PG films", query: "view=detail"}} =
             Store.save(nil, "pagila-films", %{name: "PG films", query: "view=detail"})

    assert {:ok, %{id: ^id, query: "view=aggregate"}} =
             Store.save(nil, "pagila-films", %{name: "PG films", query: "view=aggregate"})

    assert [%{id: ^id, name: "PG films", query: "view=aggregate"}] =
             Store.list(nil, "pagila-films")

    assert Store.list(nil, "pagila-index") == []
    assert {:error, _} = Store.delete(nil, "pagila-index", id)
    assert {:error, _} = Store.delete(nil, "pagila-films", "not-an-id")
    assert :ok = Store.delete(nil, "pagila-films", id)
    assert Store.list(nil, "pagila-films") == []
  end

  test "ignores legacy saved views without a query string" do
    SelectoTest.Repo.insert!(%SelectoTest.SavedView{
      name: "legacy",
      context: "explorer:pagila-films",
      params: %{"selected" => []}
    })

    assert Store.list(nil, "pagila-films") == []
  end
end
