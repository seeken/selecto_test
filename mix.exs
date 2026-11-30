defmodule SelectoTest.MixProject do
  use Mix.Project

  def project do
    [
      app: :selecto_test,
      version: "0.3.2",
      elixir: "~> 1.18",
      compilers: [:phoenix_live_view] ++ Mix.compilers(),
      elixirc_paths: elixirc_paths(Mix.env()),
      start_permanent: Mix.env() == :prod,
      aliases: aliases(),
      deps: deps(),
      listeners: [Phoenix.CodeReloader],
      # Test configuration
      test_coverage: [tool: ExCoveralls]
    ]
  end

  def cli do
    [
      preferred_envs: [
        coveralls: :test,
        "coveralls.detail": :test,
        "coveralls.post": :test,
        "coveralls.html": :test
      ]
    ]
  end

  # Configuration for the OTP application.
  #
  # Type `mix help compile.app` for more information.
  def application do
    [
      mod: {SelectoTest.Application, []},
      extra_applications: [:logger, :runtime_tools]
    ]
  end

  # Specifies which paths to compile per environment.
  defp elixirc_paths(:test), do: ["lib", "test/support"]
  defp elixirc_paths(_), do: ["lib"]

  # Specifies your project dependencies.
  #
  # Type `mix help deps` for examples and options.
  defp deps do
    [
      {:phoenix, "~> 1.8.0", override: true},
      {:phoenix_ecto, "~> 4.6"},
      {:postgrex, ">= 0.0.0"},
      {:phoenix_html, "~> 4.0"},
      {:ecto_sql, "~> 3.12"},
      # {:phoenix_html_helpers, "~> 1.0"},

      {:phoenix_live_reload, "~> 1.6", only: :dev},
      {:phoenix_live_view, "~> 1.1.4", override: true},
      {:lazy_html, "~> 0.1.0"},
      {:heroicons, "~> 0.5", override: true},
      {:floki, ">= 0.30.0", only: :test},
      {:phoenix_live_dashboard, "~> 0.8.7"},
      {:esbuild, "~> 0.8", runtime: Mix.env() == :dev},
      {:tailwind, "~> 0.2.0", runtime: Mix.env() == :dev},
      {:swoosh, "~> 1.3"},
      {:finch, "~> 0.13"},
      {:telemetry_metrics, "~> 0.6"},
      {:telemetry_poller, "~> 1.0"},
      {:gettext, "~> 0.20"},
      {:jason, "~> 1.2"},
      {:bandit, "~> 1.5"},
      selecto_dep(),
      selecto_db_postgresql_dep(),
      selecto_views_dep(),
      selecto_api_dep(),
      selecto_mix_dep(),
      {:timex, "~> 3.7.9"},
      {:uuid, "~> 1.1"},
      {:kino, "~> 0.7.0"},
      {:tidewave, "~> 0.5.5", only: :dev},
      {:excoveralls, "~> 0.18", only: :test},
      {:earmark, "~> 1.4"}
    ]
    |> Kernel.++(selecto_postgis_deps())
  end

  defp selecto_dep do
    ecosystem_dep(:selecto, "selecto",
      ref: "535c2d16f8bfc447e12cb33f5aae7e95891d2722",
      override: true
    )
  end

  defp selecto_db_postgresql_dep do
    ecosystem_dep(:selecto_db_postgresql, "selecto_db_postgresql",
      ref: "2e053b2ff85439c212dc5c4887c3dda51db7d6fa",
      override: true
    )
  end

  defp selecto_postgis_deps do
    if enable_postgis?() do
      [selecto_postgis_dep()]
    else
      []
    end
  end

  defp selecto_postgis_dep do
    if use_local_ecosystem?() do
      {:selecto_db_postgresql_postgis, path: "../selecto_db_postgresql_postgis", override: true}
    else
      {:selecto_db_postgresql_postgis,
       github: "seeken/selecto_db_postgresql_postgis",
       ref: "1cbd712d8ab7056776e5a520d03d88528b0b48d4",
       override: true}
    end
  end

  defp enable_postgis? do
    use_local_ecosystem?() || truthy_env?(System.get_env("SELECTO_ENABLE_POSTGIS"))
  end

  defp selecto_views_dep do
    if use_local_ecosystem?() do
      {:selecto_views, path: "../selecto_views", override: true}
    else
      {:selecto_views,
       github: "seeken/selecto_views",
       ref: "4317b67439bb3314a98e907f92dfb90b1d2c1733",
       override: true}
    end
  end

  defp selecto_api_dep do
    ecosystem_dep(:selecto_api, "selecto_api",
      ref: "8e3b6de6b7125e6ec6fc6f262e5b3fa20e4f2eb4",
      override: true
    )
  end

  defp selecto_mix_dep do
    if use_local_ecosystem?() do
      {:selecto_mix, path: "../selecto_mix", only: [:dev, :test]}
    else
      {:selecto_mix,
       github: "seeken/selecto_mix",
       ref: "b49b2331fb3b05289c7d0e11e6f54bf5d804a004",
       only: [:dev, :test]}
    end
  end

  defp use_local_ecosystem? do
    case System.get_env("SELECTO_ECOSYSTEM_USE_LOCAL") do
      value when value in ["1", "true", "TRUE", "yes", "YES", "on", "ON"] ->
        true

      value when value in ["0", "false", "FALSE", "no", "NO", "off", "OFF"] ->
        false

      _ ->
        File.dir?(Path.expand("../selecto", __DIR__)) and
          File.dir?(Path.expand("../selecto_views", __DIR__)) and
          File.dir?(Path.expand("../selecto_api", __DIR__)) and
          File.dir?(Path.expand("../selecto_db_postgresql", __DIR__)) and
          File.dir?(Path.expand("../selecto_mix", __DIR__))
    end
  end

  defp truthy_env?(value) when value in ["1", "true", "TRUE", "yes", "YES", "on", "ON"],
    do: true

  defp truthy_env?(_), do: false

  # Aliases are shortcuts or tasks specific to the current project.
  # For example, to install project dependencies and perform other setup tasks, run:
  #
  #     $ mix setup
  #
  # See the documentation for `Mix` for more info on aliases.
  defp aliases do
    [
      setup: ["deps.get", "ecto.setup", "assets.setup", "assets.build"],
      "ecto.setup": ["ecto.create", "ecto.migrate", "run priv/repo/seeds.exs"],
      "ecto.reset": ["ecto.drop", "ecto.setup"],
      "test.setup": ["ecto.create --quiet", "ecto.migrate --quiet"],
      "test.full": ["test.setup", "test"],
      "assets.setup": ["tailwind.install --if-missing", "esbuild.install --if-missing"],
      "assets.build": ["compile", "tailwind default", "esbuild default"],
      "assets.deploy": [
        "compile",
        "tailwind default --minify",
        "esbuild default --minify",
        "phx.digest"
      ]
    ]
  end

  # --- Selecto ecosystem dependency resolution -------------------------------
  # Resolves a sibling Selecto package from a local checkout when one is
  # available and from its pinned GitHub commit otherwise.
  #
  #   SELECTO_LIVE_<SIBLING>       path to a checkout, overriding discovery
  #   SELECTO_ECOSYSTEM_USE_LOCAL  1/true forces siblings, 0/false forces git
  #   SELECTO_ECOSYSTEM_GIT_URL    "ssh" fetches over SSH instead of HTTPS
  #
  # A mix.exs cannot depend on a package to compute its own deps, so this block
  # is duplicated verbatim across the Selecto repos. Keep the copies identical.
  defp ecosystem_dep(name, sibling_name, opts) do
    {ref, dep_opts} = Keyword.pop!(opts, :ref)

    case ecosystem_sibling_path(sibling_name) do
      nil -> {name, Keyword.merge(ecosystem_git_source(sibling_name, ref), dep_opts)}
      path -> {name, Keyword.put(dep_opts, :path, path)}
    end
  end

  defp ecosystem_git_source(sibling_name, ref) do
    case System.get_env("SELECTO_ECOSYSTEM_GIT_URL") do
      value when value in ["ssh", "SSH"] ->
        [git: "git@github.com:seeken/#{sibling_name}.git", ref: ref]

      _value ->
        [github: "seeken/#{sibling_name}", ref: ref]
    end
  end

  defp ecosystem_sibling_path(sibling_name) do
    case System.get_env("SELECTO_LIVE_" <> String.upcase(sibling_name)) do
      path when is_binary(path) and path != "" ->
        Path.expand(path, __DIR__)

      _value ->
        sibling = Path.expand("../#{sibling_name}", __DIR__)

        case System.get_env("SELECTO_ECOSYSTEM_USE_LOCAL") do
          value when value in ["0", "false", "FALSE", "no", "NO", "off", "OFF"] -> nil
          value when value in ["1", "true", "TRUE", "yes", "YES", "on", "ON"] -> sibling
          _value -> if File.dir?(sibling), do: sibling
        end
    end
  end
end
