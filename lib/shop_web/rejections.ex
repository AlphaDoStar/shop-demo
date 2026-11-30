defmodule ShopWeb.Rejections do
  @messages %{
    "nickname_taken" => "이미 사용 중인 닉네임입니다.",
    "account_closed" => "존재하지 않거나 탈퇴한 계정입니다.",
    "product_name_taken" => "이미 이 판매자에게 같은 이름의 상품이 있습니다.",
    "price_invalid" => "가격은 0보다 커야 합니다.",
    "stock_insufficient" => "재고는 0보다 작을 수 없습니다.",
    "order_empty" => "상품을 하나 이상 선택해 주세요.",
    "product_missing" => "존재하지 않는 상품입니다.",
    "quantity_invalid" => "수량은 1 이상이어야 합니다.",
    "order_item_duplicated" => "상품이 중복되었습니다.",
    "wishlist_duplicated" => "이미 찜한 상품입니다.",
    "payment_method_invalid" => "존재하지 않는 결제 수단입니다.",
    "payment_not_approved" => "결제가 승인된 주문만 배송할 수 있습니다.",
    "shipments_pkey" => "이미 배송이 시작된 주문입니다.",
    "tracking_missing" => "송장 번호 없이는 발송할 수 없습니다.",
    "order_missing" => "존재하지 않는 주문입니다.",
    "order_already_cancelled" => "이미 취소된 주문입니다.",
    "state_changed" => "현재 상태에서는 처리할 수 없습니다. 새로고침을 해 주세요."
  }

  @spec explain(String.t()) :: String.t()
  def explain(reason) do
    case Map.fetch(@messages, reason) do
      {:ok, message} -> "#{message} (#{reason})"
      :error -> reason
    end
  end
end
