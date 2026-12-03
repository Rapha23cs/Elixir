defmodule TodoListWeb.TodoLiveTest do
  use TodoListWeb.ConnCase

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

  test "alterna o status de conclusão de uma tarefa (toggle_complete)", %{conn: conn} do
    task = Repo.insert!(%Task{title: "Estudar DaisyUI", completed: false})

    {:ok, view, _html} = live(conn, ~p"/")

    assert has_element?(view, "#task-#{task.id}")
    refute has_element?(view, "#task-#{task.id} .badge", "Concluída")

    view
    |> element("#toggle-task-#{task.id}")
    |> render_click()

    assert Repo.get!(Task, task.id).completed == true
    assert has_element?(view, "#task-#{task.id} span.line-through", "Estudar DaisyUI")
    assert has_element?(view, "#task-#{task.id} .badge", "Concluída")

    view
    |> element("#toggle-task-#{task.id}")
    |> render_click()

    assert Repo.get!(Task, task.id).completed == false
    refute has_element?(view, "#task-#{task.id} .badge", "Concluída")
  end

  test "exclui uma tarefa do banco e da lista (delete)", %{conn: conn} do
    task = Repo.insert!(%Task{title: "Tarefa temporária"})

    {:ok, view, _html} = live(conn, ~p"/")

    assert has_element?(view, "#task-#{task.id}")

    html =
      view
      |> element("#delete-task-#{task.id}")
      |> render_click()

    assert html =~ "Tarefa removida com sucesso!"
    assert Repo.get(Task, task.id) == nil
    refute has_element?(view, "#task-#{task.id}")
    assert has_element?(view, "#empty-state")
  end

  test "trata tentativa de atualizar tarefa já removida do banco", %{conn: conn} do
    task = Repo.insert!(%Task{title: "Tarefa removida externamente"})

    {:ok, view, _html} = live(conn, ~p"/")

    Repo.delete!(task)

    html =
      view
      |> element("#toggle-task-#{task.id}")
      |> render_click()

    assert html =~ "Tarefa não encontrada."
    refute has_element?(view, "#task-#{task.id}")
  end
end
