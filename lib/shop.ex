defmodule Shop do
  alias Shop.Repo

  @type table :: %{columns: [String.t()], rows: [list()]}
  @type result :: {:ok, table()} | {:error, String.t()}
  @type outcome :: {:ok, term()} | {:error, String.t()}

  @sql_dir "priv/sql"
  @files %{
    products: "queries/q1_products.sql",
    account_orders: "queries/q2_account_orders.sql",
    sales_top: "queries/q3_sales_top.sql",
    unshipped_orders: "queries/q4_unshipped.sql",
    accounts: "panel/accounts.sql",
    catalog_names: "panel/catalog_names.sql",
    orders: "panel/orders.sql",
    sign_up: "actions/sign_up.sql",
    close_account: "actions/close_account.sql",
    register_product: "actions/register_product.sql",
    add_wish: "actions/add_wish.sql",
    place_order: "actions/place_order.sql",
    approve_payment: "actions/approve_payment.sql",
    prepare_shipment: "actions/prepare_shipment.sql",
    ship_order: "actions/ship_order.sql",
    deliver_order: "actions/deliver_order.sql",
    cancel_order: "actions/cancel_order.sql"
  }

  for {_name, file} <- @files, do: @external_resource(Path.join(@sql_dir, file))
  @sql Map.new(@files, fn {name, file} -> {name, File.read!(Path.join(@sql_dir, file))} end)

  @doc "Q1 카테고리·판매자·상품명으로 상품 검색 (빈 문자열이면 그 조건 없음)"
  @spec products(String.t(), String.t(), String.t()) :: result()
  def products(category, seller, keyword), do: read(:products, [category, seller, keyword])

  @doc "Q2 계정(닉네임)별 주문 상세: 상품·수량·총액"
  @spec account_orders(String.t()) :: result()
  def account_orders(nickname), do: read(:account_orders, [nickname])

  @doc "Q3 기간별 판매자·상품 매출 TOP N (종료일 포함)"
  @spec sales_top(Date.t(), Date.t(), pos_integer()) :: result()
  def sales_top(%Date{} = from, %Date{} = to, n) when is_integer(n) and n > 0,
    do: read(:sales_top, [from, to, n])

  @doc "Q4 결제 완료 후 아직 발송하지 않은 주문"
  @spec unshipped_orders() :: result()
  def unshipped_orders, do: read(:unshipped_orders, [])

  @doc "계정 목록 (상태, 주문 수)"
  @spec accounts() :: result()
  def accounts, do: read(:accounts, [])

  @doc "지금 있는 판매자·카테고리 이름 (자동 완성용)"
  @spec catalog_names() :: result()
  def catalog_names, do: read(:catalog_names, [])

  @doc "주문 목록 (항목 요약, 총액, 지금 상태)"
  @spec orders() :: result()
  def orders, do: read(:orders, [])

  @doc "가입: 계정 id를 돌려준다"
  @spec sign_up(String.t()) :: outcome()
  def sign_up(nickname), do: write(:sign_up, [nickname])

  @doc "탈퇴: 행은 남기고 closed_at을 찍는다"
  @spec close_account(integer()) :: outcome()
  def close_account(account_id), do: write(:close_account, [account_id])

  @doc "상품 등록 (판매자·카테고리는 이름으로, 없으면 새로 만든다)"
  @spec register_product(String.t(), String.t(), String.t(), integer(), integer()) :: outcome()
  def register_product(seller, category, name, price, stock),
    do: write(:register_product, [seller, category, name, price, stock])

  @doc "찜하기"
  @spec add_wish(String.t(), integer()) :: outcome()
  def add_wish(nickname, product_id),
    do: write(:add_wish, [nickname, product_id], "account_closed")

  @doc "주문하기: 항목은 `{상품 id, 수량}` 목록, 결제 수단은 card·transfer·easy_pay"
  @spec place_order(String.t(), [{integer(), integer()}], String.t()) :: outcome()
  def place_order(nickname, items, method) do
    items =
      Enum.map(items, fn {product_id, quantity} ->
        %{product_id: product_id, quantity: quantity}
      end)

    write(:place_order, [nickname, items, method])
  end

  @doc "결제 승인"
  @spec approve_payment(integer()) :: outcome()
  def approve_payment(order_id), do: write(:approve_payment, [order_id])

  @doc "배송 준비 (받는 주소)"
  @spec prepare_shipment(integer(), String.t()) :: outcome()
  def prepare_shipment(order_id, address), do: write(:prepare_shipment, [order_id, address])

  @doc "발송 (송장 번호, 비어 있으면 nil)"
  @spec ship_order(integer(), String.t() | nil) :: outcome()
  def ship_order(order_id, tracking_no), do: write(:ship_order, [order_id, tracking_no])

  @doc "배송 완료"
  @spec deliver_order(integer()) :: outcome()
  def deliver_order(order_id), do: write(:deliver_order, [order_id])

  @doc "취소 (발송 뒤면 반품)"
  @spec cancel_order(integer()) :: outcome()
  def cancel_order(order_id), do: write(:cancel_order, [order_id])

  defp read(name, params) do
    case Repo.query(Map.fetch!(@sql, name), params) do
      {:ok, %Postgrex.Result{columns: columns, rows: rows}} ->
        {:ok, %{columns: columns, rows: rows}}

      {:error, error} ->
        {:error, reason(error)}
    end
  end

  defp write(name, params, none \\ "state_changed") do
    case Repo.query(Map.fetch!(@sql, name), params) do
      {:ok, %Postgrex.Result{rows: [[value | _] | _]}} -> {:ok, value}
      {:ok, %Postgrex.Result{}} -> {:error, none}
      {:error, error} -> {:error, reason(error)}
    end
  end

  defp reason(%Postgrex.Error{postgres: %{constraint: constraint}}) when is_binary(constraint),
    do: constraint

  defp reason(%Postgrex.Error{postgres: %{message: message}}), do: message
  defp reason(error), do: Exception.message(error)
end
