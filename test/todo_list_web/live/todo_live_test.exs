defmodule TodoListWeb.TodoLiveTest do
  use TodoListWeb.ConnCase, async: true

  import Phoenix.LiveViewTest

  test "mostra as tarefas iniciais na rota raiz", %{conn: conn} do
    {:ok, _view, html} = live(conn, ~p"/")

    assert html =~ "Minha Lista de Tarefas"
    assert html =~ "Comprar leite"
    assert html =~ "Aprender LiveView"
  end

  test "adiciona uma tarefa em memória e limpa o campo", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/")

    view |> form("#task-form", %{"title" => "Estudar Elixir"}) |> render_change()

    view |> form("#task-form", %{"title" => "Estudar Elixir"}) |> render_submit()

    assert has_element?(view, "#task-list li", "Estudar Elixir")
    assert has_element?(view, "input[name='title'][value='']")
  end

  test "ignora tarefa com título vazio", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/")

    view |> form("#task-form", %{"title" => "   "}) |> render_submit()

    assert view |> element("#task-list") |> render() |> String.split("<li") |> length() == 3
  end
end
