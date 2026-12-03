defmodule TodoListWeb.TodoLiveTest do
  use TodoListWeb.ConnCase, async: true

  import Phoenix.LiveViewTest

  alias TodoList.Repo
  alias TodoList.Task

  test "lista as tarefas salvas no banco", %{conn: conn} do
    Repo.insert!(%Task{title: "Comprar leite"})
    Repo.insert!(%Task{title: "Aprender LiveView", completed: true})

    {:ok, _view, html} = live(conn, ~p"/")

    assert html =~ "Minha Lista de Tarefas (com DB!)"
    assert html =~ "Comprar leite"
    assert html =~ "Aprender LiveView"
  end

  test "salva uma tarefa no banco e mostra a mensagem de sucesso", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/")

    view |> form("#task-form", task: %{title: "Estudar Ecto"}) |> render_change()
    assert has_element?(view, "#task-form input[name='task[title]'][value='Estudar Ecto']")

    html =
      view
      |> form("#task-form", task: %{title: "Estudar Ecto"})
      |> render_submit()

    assert html =~ "Tarefa salva com sucesso!"
    assert has_element?(view, "#task-list li", "Estudar Ecto")
    assert [%Task{title: "Estudar Ecto", completed: false}] = Repo.all(Task)

    # o formulário volta vazio depois de salvar
    refute has_element?(view, "#task-form input[name='task[title]'][value='Estudar Ecto']")
  end

  test "mostra o erro de validação e não salva título em branco", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/")

    html =
      view
      |> form("#task-form", task: %{title: "   "})
      |> render_submit()

    assert html =~ "can&#39;t be blank"
    assert Repo.all(Task) == []
  end
end
