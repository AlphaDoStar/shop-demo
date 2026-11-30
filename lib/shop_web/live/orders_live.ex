defmodule ShopWeb.OrdersLive do
  use ShopWeb, :live_view
  import ShopWeb.Manage

  def mount(_params, _session, socket) do
    {:ok, socket |> assign(page_title: "주문 관리") |> load()}
  end

  def handle_event("place_order", params, socket) do
    result =
      with {:ok, nickname} <- required(params, "nickname", "닉네임"),
           {:ok, items} <- order_items(Map.get(params, "items", %{})),
           {:ok, order_id} <- Shop.place_order(nickname, items, Map.get(params, "method", "")),
           do: {:ok, "#{order_id}번 주문을 등록했습니다. 결제 대기 상태입니다."}

    {:noreply, socket |> report(result, "place-order") |> load()}
  end

  def handle_event("approve_payment", %{"order_id" => id}, socket),
    do: step(socket, Shop.approve_payment(String.to_integer(id)), "결제를 승인했습니다.")

  def handle_event("prepare_shipment", %{"order_id" => id} = params, socket) do
    result =
      with {:ok, address} <- required(params, "address", "주소"),
           do: Shop.prepare_shipment(String.to_integer(id), address)

    step(socket, result, "배송 준비 상태로 변경했습니다.")
  end

  def handle_event("ship_order", %{"order_id" => id} = params, socket) do
    tracking_no = with "" <- input(params, "tracking_no"), do: nil
    step(socket, Shop.ship_order(String.to_integer(id), tracking_no), "발송했습니다.")
  end

  def handle_event("deliver_order", %{"order_id" => id}, socket),
    do: step(socket, Shop.deliver_order(String.to_integer(id)), "배송 완료 상태로 변경했습니다.")

  def handle_event("cancel_order", %{"order_id" => id}, socket),
    do: step(socket, Shop.cancel_order(String.to_integer(id)), "주문을 취소했습니다. (발송 후라면 반품 처리)")

  defp step(socket, {:ok, _}, message), do: {:noreply, socket |> report({:ok, message}) |> load()}
  defp step(socket, error, _message), do: {:noreply, socket |> report(error) |> load()}

  defp load(socket) do
    assign(socket,
      orders: table!(Shop.orders()),
      product_options: [{"고르지 않음", ""} | product_options()],
      nicknames: open_nicknames()
    )
  end

  @doc "결제 수단 고르기 칸의 선택지"
  def payment_methods, do: [{"카드", "card"}, {"계좌이체", "transfer"}, {"간편결제", "easy_pay"}]

  defp order_items(rows) do
    rows
    |> Enum.sort_by(fn {index, _row} -> index end)
    |> Enum.map(fn {_index, row} -> row end)
    |> Enum.reject(&(input(&1, "product_id") == ""))
    |> Enum.reduce_while({:ok, []}, fn row, {:ok, items} ->
      with {:ok, product_id} <- integer(row, "product_id", "상품"),
           {:ok, quantity} <- integer(row, "quantity", "수량") do
        {:cont, {:ok, items ++ [{product_id, quantity}]}}
      else
        error -> {:halt, error}
      end
    end)
  end
end
