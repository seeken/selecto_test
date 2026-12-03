defmodule SelectoTestWeb.Endpoint do
  use Phoenix.Endpoint, otp_app: :selecto_test

  # The session will be stored in the cookie and signed,
  # this means its contents can be read but not tampered with.
  # Set :encryption_salt if you would also like to encrypt it.
  @session_options [
    store: :cookie,
    key: "_selecto_test_key",
    signing_salt: "0/c3FSt4",
    same_site: "Lax"
  ]

  socket "/live", Phoenix.LiveView.Socket, websocket: [connect_info: [session: @session_options]]

  # Serve at "/" the static files from "priv/static" directory.
  #
  # You should set gzip to true if you are running phx.digest
  # when deploying your static files in production.
  plug Plug.Static,
    at: "/",
    from: :selecto_test,
    gzip: false,
    only: SelectoTestWeb.static_paths(),
    # mix phx.digest renames root files (demo-theme-<hash>.css), and ~p links
    # point at those digested names in production, so allow them by prefix too.
    only_matching: ~w(favicon robots demo-theme)

  plug Plug.Static,
    at: "/selecto-views",
    from: :selecto_views,
    gzip: false,
    only: ~w(selecto-views.css)

  # The shared Selecto API Console ships verified browser assets in
  # selecto_views; serve them from the pinned dependency, like the Explorer CSS.
  plug Plug.Static,
    at: "/selecto-api-console",
    from: {:selecto_views, "priv/static/selecto-api-console"},
    gzip: false,
    only: ~w(selecto-api-console.css selecto-api-console.js manifest.json LICENSE)

  if Code.ensure_loaded?(Tidewave) do
    plug Tidewave
  end

  # Code reloading can be explicitly enabled under the
  # :code_reloader configuration of your endpoint.
  if code_reloading? do
    socket "/phoenix/live_reload/socket", Phoenix.LiveReloader.Socket
    plug Phoenix.LiveReloader
    plug Phoenix.CodeReloader
    plug Phoenix.Ecto.CheckRepoStatus, otp_app: :selecto_test
  end

  plug Phoenix.LiveDashboard.RequestLogger,
    param_key: "request_logger",
    cookie_key: "request_logger"

  plug Plug.RequestId
  plug Plug.Telemetry, event_prefix: [:phoenix, :endpoint]

  plug Plug.Parsers,
    parsers: [:urlencoded, :multipart, :json],
    pass: ["*/*"],
    json_decoder: Phoenix.json_library()

  plug Plug.MethodOverride
  plug Plug.Head
  plug Plug.Session, @session_options
  plug SelectoTestWeb.Router
end
