defmodule ShopWeb.SearchController do
  use ShopWeb, :controller

  def products(conn, params) do
    [category, seller, keyword] = take(params, ~w(category seller q))

    render_search(conn, :products, "Q1", "상품 검색",
      fields: [
        field("category", "카테고리", category),
        field("seller", "판매자", seller),
        field("q", "상품명", keyword)
      ],
      result: Shop.products(category, seller, keyword)
    )
  end

  def account_orders(conn, params) do
    [nickname] = take(params, ~w(nickname))

    render_search(conn, :account_orders, "Q2", "계정별 주문 상세",
      fields: [field("nickname", "닉네임", nickname)],
      result: if(nickname != "", do: Shop.account_orders(nickname))
    )
  end

  def sales(conn, params) do
    today = DateTime.utc_now() |> DateTime.add(9 * 3600) |> DateTime.to_date()
    [from, to, n] = take(params, ~w(from to n))
    from = if from == "", do: Date.to_iso8601(Date.beginning_of_month(today)), else: from
    to = if to == "", do: Date.to_iso8601(today), else: to
    n = if n == "", do: "5", else: n

    result =
      with {:ok, from_date} <- parse_date(from, "시작일"),
           {:ok, to_date} <- parse_date(to, "종료일"),
           {:ok, count} <- parse_count(n) do
        Shop.sales_top(from_date, to_date, count)
      end

    render_search(conn, :sales, "Q3", "기간별 매출 TOP N",
      fields: [
        field("from", "시작일", from, "date"),
        field("to", "종료일", to, "date"),
        field("n", "N", n, "number")
      ],
      result: result
    )
  end

  def unshipped(conn, _params) do
    render_search(conn, :unshipped, "Q4", "결제 완료 후 미배송 주문",
      fields: [],
      result: Shop.unshipped_orders()
    )
  end

  defp render_search(conn, current, query, title, opts) do
    {table, error} =
      case Keyword.fetch!(opts, :result) do
        {:ok, table} -> {table, nil}
        {:error, message} -> {nil, message}
        nil -> {nil, nil}
      end

    render(conn, :search,
      current: current,
      query: query,
      title: title,
      page_title: title,
      fields: Keyword.fetch!(opts, :fields),
      table: table,
      error: error
    )
  end

  defp take(params, keys), do: Enum.map(keys, &String.trim(Map.get(params, &1, "")))

  defp field(name, label, value, type \\ "text"),
    do: %{name: name, label: label, value: value, type: type}

  defp parse_date(text, label) do
    case Date.from_iso8601(text) do
      {:ok, date} -> {:ok, date}
      {:error, _} -> {:error, "#{label}은 2026-11-30 형식으로 입력해 주세요."}
    end
  end

  defp parse_count(text) do
    case Integer.parse(text) do
      {n, ""} when n > 0 -> {:ok, n}
      _ -> {:error, "N은 1 이상의 정수여야 합니다."}
    end
  end
end
