defmodule ShopWeb.Manage do
  import Phoenix.LiveView, only: [put_flash: 3, clear_flash: 1, push_event: 3]

  alias ShopWeb.Rejections

  def report(socket, result, form_id \\ nil)

  def report(socket, {:ok, message}, form_id) do
    socket =
      socket
      |> clear_flash()
      |> put_flash(:info, message)

    if form_id, do: push_event(socket, "reset", %{id: form_id}), else: socket
  end

  def report(socket, {:error, reason}, _form_id) do
    socket
    |> clear_flash()
    |> put_flash(:error, Rejections.explain(reason))
  end

  def table!({:ok, table}), do: table

  def open_nicknames do
    for a <- rows_as_maps(table!(Shop.accounts())), a["state"] == "사용 중", do: a["nickname"]
  end

  def product_options do
    for p <- rows_as_maps(table!(Shop.products("", "", ""))) do
      {"#{p["product"]} · #{p["seller"]} · #{p["price"]}원 · 재고 #{p["stock"]}", p["id"]}
    end
  end

  defp rows_as_maps(%{columns: columns, rows: rows}),
    do: Enum.map(rows, &Map.new(Enum.zip(columns, &1)))

  def input(params, key), do: params |> Map.get(key, "") |> to_string() |> String.trim()

  def required(params, key, label) do
    case input(params, key) do
      "" -> {:error, "#{label}#{particle(label, "을", "를")} 입력해 주세요."}
      value -> {:ok, value}
    end
  end

  def integer(params, key, label) do
    case Integer.parse(input(params, key)) do
      {n, ""} -> {:ok, n}
      _ -> {:error, "#{label}#{particle(label, "은", "는")} 정수로 입력해 주세요."}
    end
  end

  defp particle(word, with_final, without_final) do
    <<last::utf8>> = String.last(word)
    if last in 0xAC00..0xD7A3 and rem(last - 0xAC00, 28) != 0, do: with_final, else: without_final
  end
end
