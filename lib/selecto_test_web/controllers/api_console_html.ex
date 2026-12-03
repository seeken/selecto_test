defmodule SelectoTestWeb.ApiConsoleHTML do
  use SelectoTestWeb, :html

  def show(assigns) do
    ~H"""
    <div class="mb-4 flex flex-wrap items-center justify-between gap-3">
      <div>
        <p class="text-xs font-semibold uppercase tracking-wide text-gray-500">
          Canonical Selecto API
        </p>
        <h1 class="text-2xl font-semibold text-gray-900">{@label} API Console</h1>
        <p class="text-sm text-gray-500">
          Requests go to <code>{@api_base}</code> on this site. The demo has no sign-in, so the
          API is read-only.
        </p>
      </div>
      <nav class="flex gap-2" aria-label="API domains">
        <a
          :for={{id, label} <- @domains}
          href={~p"/api-console/#{id}"}
          aria-current={if id == @domain_id, do: "page"}
          class={[
            "rounded-lg border px-3 py-1.5 text-sm font-medium",
            if(id == @domain_id,
              do: "border-blue-600 bg-blue-600 text-white",
              else: "border-gray-300 text-gray-700 hover:border-blue-500"
            )
          ]}
        >
          {label}
        </a>
      </nav>
    </div>
    <SelectoViews.APIConsole.console
      api_base={@api_base}
      title={"#{@label} API"}
      curl_auth="none"
    />
    """
  end
end
