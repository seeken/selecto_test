defmodule SelectoTestWeb.DocsLiveTest do
  use SelectoTestWeb.ConnCase

  import Phoenix.LiveViewTest

  test "renders a page from docs/selecto-system", %{conn: conn} do
    {:ok, _view, html} = live(conn, "/docs/selecto-system/index")

    refute html =~ "Documentation Not Found"
  end

  test "refuses paths that climb out of docs/selecto-system", %{conn: conn} do
    # README.md exists at the project root, two levels above the docs folder.
    assert File.exists?("README.md")

    for path <- ["/docs/selecto-system/../../README", "/docs/selecto-system/%2E%2E/%2E%2E/README"] do
      {:ok, _view, html} = live(conn, path)

      assert html =~ "Documentation Not Found"
      refute html =~ File.cwd!()
    end
  end
end
