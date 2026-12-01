defmodule TodoList.TaskTest do
  use TodoList.DataCase

  alias TodoList.Task

  describe "changeset/2" do
    test "é válido com título preenchido e completed padrão false" do
      changeset = Task.changeset(%Task{}, %{title: "  Comprar leite  "})

      assert changeset.valid?
      assert get_change(changeset, :title) == "Comprar leite"
      assert get_field(changeset, :completed) == false
    end

    test "é inválido sem título ou com título em branco" do
      changeset_missing = Task.changeset(%Task{}, %{})
      refute changeset_missing.valid?
      assert "can't be blank" in errors_on(changeset_missing).title

      changeset_blank = Task.changeset(%Task{}, %{title: "   "})
      refute changeset_blank.valid?
      assert "can't be blank" in errors_on(changeset_blank).title
    end
  end

  describe "persistência com Repo" do
    test "insere e consulta uma tarefa no SQLite" do
      {:ok, task} =
        %Task{}
        |> Task.changeset(%{title: "Configurar Ecto"})
        |> Repo.insert()

      assert task.id
      assert task.title == "Configurar Ecto"
      assert task.completed == false
      assert [%Task{title: "Configurar Ecto"}] = Repo.all(Task)
    end
  end
end
