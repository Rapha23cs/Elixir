defmodule TodoList.Task do
  @moduledoc """
  Schema e validações para tarefas persistidas no banco de dados.
  """

  use Ecto.Schema
  import Ecto.Changeset

  schema "tasks" do
    field :title, :string
    field :completed, :boolean, default: false

    timestamps(type: :utc_datetime)
  end

  @doc """
  Cria um changeset para criação ou atualização de uma tarefa.
  """
  def changeset(task, attrs) do
    task
    |> cast(attrs, [:title, :completed])
    |> update_change(:title, &trim_if_binary/1)
    |> validate_required([:title])
    |> validate_length(:title, min: 1, max: 255)
  end

  defp trim_if_binary(value) when is_binary(value), do: String.trim(value)
  defp trim_if_binary(value), do: value
end
