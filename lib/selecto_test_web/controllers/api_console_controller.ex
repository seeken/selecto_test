defmodule SelectoTestWeb.ApiConsoleController do
  @moduledoc """
  Mounts the shared Selecto API Console (`SelectoViews.APIConsole`) over the
  canonical API that `SelectoTest.CanonicalApi` serves for each Pagila domain.
  """

  use SelectoTestWeb, :controller

  alias SelectoTest.CanonicalApi

  def index(conn, _params) do
    redirect(conn, to: ~p"/api-console/films")
  end

  def show(conn, %{"domain" => id}) do
    case List.keyfind(CanonicalApi.domains(), id, 0) do
      {id, label, _domain} ->
        render(conn, :show,
          page_title: "#{label} API Console",
          domain_id: id,
          label: label,
          api_base: CanonicalApi.base_path() <> "/" <> id,
          domains: Enum.map(CanonicalApi.domains(), fn {id, label, _} -> {id, label} end)
        )

      nil ->
        conn
        |> put_status(:not_found)
        |> put_view(html: SelectoTestWeb.ErrorHTML)
        |> render(:"404")
    end
  end
end
