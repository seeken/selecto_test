defmodule SelectoTestWeb.ApiConsoleControllerTest do
  use SelectoTestWeb.ConnCase

  test "GET /api-console opens the films console", %{conn: conn} do
    assert redirected_to(get(conn, ~p"/api-console")) == "/api-console/films"
  end

  test "mounts the console over the domain's canonical API", %{conn: conn} do
    for {id, base} <- [
          {"films", "/api/selecto/canonical/films"},
          {"actors", "/api/selecto/canonical/actors"}
        ] do
      html = conn |> get(~p"/api-console/#{id}") |> html_response(200)

      assert html =~ ~s(data-selecto-api-console)
      assert html =~ ~s(data-api-base="#{base}")
      assert html =~ ~s(data-curl-auth="none")
      assert html =~ ~s(src="/selecto-api-console/selecto-api-console.js")
    end
  end

  test "an unknown domain is not found", %{conn: conn} do
    assert conn |> get(~p"/api-console/staff") |> html_response(404)
  end

  test "serves the console assets from selecto_views", %{conn: conn} do
    for asset <- ~w(selecto-api-console.js selecto-api-console.css) do
      conn = get(conn, "/selecto-api-console/" <> asset)
      assert conn.status == 200
      assert byte_size(conn.resp_body) > 1_000
    end

    assert get(conn, "/selecto-api-console/index.html").status == 404
  end
end
