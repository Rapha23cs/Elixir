defmodule TodoListWeb.TodoLive do
  use TodoListWeb, :live_view

  import Ecto.Query

  alias TodoList.Repo
  alias TodoList.Task

  @impl true
  def mount(_params, _session, socket) do
    changeset = Task.changeset(%Task{}, %{})

    {:ok,
     assign(socket,
       page_title: "Minha Lista de Tarefas",
       tasks: list_tasks(),
       form: to_form(changeset)
     )}
  end

  @impl true
  def handle_event("validate", %{"task" => task_params}, socket) do
    changeset = Task.changeset(%Task{}, task_params)
    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  @impl true
  def handle_event("save_task", %{"task" => task_params}, socket) do
    changeset = Task.changeset(%Task{}, task_params)

    socket =
      case Repo.insert(changeset) do
        {:ok, _new_task} ->
          empty_changeset = Task.changeset(%Task{}, %{})

          socket
          |> assign(:tasks, list_tasks())
          |> assign(:form, to_form(empty_changeset))
          |> put_flash(:info, "Tarefa salva com sucesso!")

        {:error, failed_changeset} ->
          assign(socket, form: to_form(failed_changeset))
      end

    {:noreply, socket}
  end

  @impl true
  def handle_event("toggle_complete", %{"id" => id}, socket) do
    socket =
      with_task(socket, id, fn task ->
        task
        |> Task.changeset(%{completed: !task.completed})
        |> Repo.update()
        |> case do
          {:ok, _updated_task} ->
            assign(socket, :tasks, list_tasks())

          {:error, _changeset} ->
            put_flash(socket, :error, "Não foi possível atualizar a tarefa.")
        end
      end)

    {:noreply, socket}
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    socket =
      with_task(socket, id, fn task ->
        case Repo.delete(task) do
          {:ok, _deleted_task} ->
            socket
            |> assign(:tasks, list_tasks())
            |> put_flash(:info, "Tarefa removida com sucesso!")

          {:error, _changeset} ->
            put_flash(socket, :error, "Não foi possível remover a tarefa.")
        end
      end)

    {:noreply, socket}
  end

  defp list_tasks do
    Task
    |> order_by([t], asc: t.id)
    |> Repo.all()
  end

  defp with_task(socket, id, fun) do
    case fetch_task(id) do
      nil ->
        socket
        |> assign(:tasks, list_tasks())
        |> put_flash(:error, "Tarefa não encontrada.")

      task ->
        fun.(task)
    end
  end

  defp fetch_task(id) when is_binary(id) do
    case Integer.parse(id) do
      {int_id, ""} -> Repo.get(Task, int_id)
      _ -> nil
    end
  end

  defp fetch_task(id) when is_integer(id), do: Repo.get(Task, id)

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <div class="card bg-base-200 border border-base-300 shadow-lg">
        <div class="card-body gap-6">
          <div class="flex flex-wrap items-center justify-between gap-3">
            <div>
              <h1 class="card-title text-2xl sm:text-3xl font-bold">
                Minha Lista de Tarefas (com DB!)
              </h1>
              <p class="text-sm text-base-content/70 mt-1">
                Gerencie suas tarefas em tempo real com Phoenix LiveView e SQLite.
              </p>
            </div>
            <div class="flex items-center gap-2">
              <span class="badge badge-primary badge-soft font-mono">
                {Enum.count(@tasks, & &1.completed)}/{length(@tasks)} concluídas
              </span>
            </div>
          </div>

          <.form
            for={@form}
            id="task-form"
            phx-change="validate"
            phx-submit="save_task"
            class="space-y-3"
          >
            <.input
              field={@form[:title]}
              type="text"
              label="Nova Tarefa"
              placeholder="O que precisa ser feito?"
            />
            <div class="flex justify-end">
              <.button variant="primary" phx-disable-with="Salvando...">
                <.icon name="hero-plus" class="size-4" /> Adicionar Tarefa
              </.button>
            </div>
          </.form>

          <div class="divider my-0">Tarefas</div>

          <div :if={@tasks == []} id="empty-state" class="text-center py-8 text-base-content/60">
            <.icon name="hero-clipboard-document-list" class="size-10 mx-auto mb-2 opacity-50" />
            <p class="text-sm">Nenhuma tarefa cadastrada ainda. Adicione uma acima!</p>
          </div>

          <ul :if={@tasks != []} id="task-list" class="divide-y divide-base-300">
            <li
              :for={task <- @tasks}
              id={"task-#{task.id}"}
              class="flex items-center justify-between gap-3 py-3 px-2 rounded-lg hover:bg-base-100/60 transition-colors"
            >
              <label class="flex items-center gap-3 flex-1 cursor-pointer min-w-0">
                <input
                  id={"toggle-task-#{task.id}"}
                  type="checkbox"
                  class="checkbox checkbox-primary"
                  checked={task.completed}
                  phx-click="toggle_complete"
                  phx-value-id={task.id}
                />
                <span class={[
                  "truncate transition-all",
                  task.completed && "line-through text-base-content/50",
                  !task.completed && "text-base-content font-medium"
                ]}>
                  {task.title}
                </span>
              </label>

              <div class="flex items-center gap-2 shrink-0">
                <span :if={task.completed} class="badge badge-success badge-soft badge-sm">
                  Concluída
                </span>
                <button
                  id={"delete-task-#{task.id}"}
                  type="button"
                  phx-click="delete"
                  phx-value-id={task.id}
                  class="btn btn-ghost btn-sm text-error hover:bg-error/10"
                  aria-label={"Excluir #{task.title}"}
                >
                  <.icon name="hero-trash" class="size-4" />
                </button>
              </div>
            </li>
          </ul>
        </div>
      </div>
    </Layouts.app>
    """
  end
end
