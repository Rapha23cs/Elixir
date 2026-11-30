defmodule TodoListWeb.TodoLiveTest do
  use TodoListWeb.ConnCase, async: true

  import Phoenix.LiveViewTest

  test "renders TodoLive proof of life on root route", %{conn: conn} do
    {:ok, view, html} = live(conn, ~p"/")

    assert html =~ "Todo List"
    assert html =~ "LiveView ativo"
    assert has_element?(view, "[data-testid='ping-count']", "0")

    view
    |> element("button", "Testar reatividade")
    |> render_click()

    assert has_element?(view, "[data-testid='ping-count']", "1")
  end
end
