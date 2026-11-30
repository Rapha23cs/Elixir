defmodule TodoListWeb.TodoLive do
  use TodoListWeb, :live_view

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     assign(socket,
       page_title: "Todo List",
       pings: 0
     )}
  end

  @impl true
  def handle_event("ping", _params, socket) do
    {:noreply, update(socket, :pings, &(&1 + 1))}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <div class="space-y-6">
        <div class="flex items-center justify-between">
          <div>
            <h1 class="text-3xl font-bold tracking-tight">Todo List</h1>
            <p class="text-sm text-base-content/70 mt-1">
              Prova de vida do Phoenix LiveView com estado no servidor.
            </p>
          </div>
          <span class="badge badge-success badge-soft gap-1.5">
            <.icon name="hero-check-circle" class="size-4" /> LiveView ativo
          </span>
        </div>

        <div class="card bg-base-200 border border-base-300 shadow-sm">
          <div class="card-body gap-4">
            <div class="flex items-center justify-between">
              <div>
                <h2 class="card-title text-lg">Conexão em Tempo Real</h2>
                <p class="text-sm text-base-content/70">
                  Clique abaixo para validar o ciclo de eventos via WebSocket no servidor.
                </p>
              </div>
              <div class="badge badge-primary badge-lg font-mono" data-testid="ping-count">
                {@pings}
              </div>
            </div>

            <div class="card-actions justify-end">
              <.button phx-click="ping" variant="primary">
                <.icon name="hero-bolt" class="size-4" /> Testar reatividade
              </.button>
            </div>
          </div>
        </div>
      </div>
    </Layouts.app>
    """
  end
end
