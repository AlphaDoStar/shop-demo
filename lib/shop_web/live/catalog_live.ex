defmodule ShopWeb.CatalogLive do
  use ShopWeb, :live_view
  import ShopWeb.Manage

  def mount(_params, _session, socket) do
    {:ok, socket |> assign(page_title: "상품 관리") |> load()}
  end

  def handle_event("register_product", params, socket) do
    result =
      with {:ok, seller} <- required(params, "seller", "판매자"),
           {:ok, category} <- required(params, "category", "카테고리"),
           {:ok, name} <- required(params, "name", "상품명"),
           {:ok, price} <- integer(params, "price", "가격"),
           {:ok, stock} <- integer(params, "stock", "재고"),
           {:ok, _product_id} <- Shop.register_product(seller, category, name, price, stock),
           do: {:ok, "#{name} 상품을 등록했습니다."}

    {:noreply, socket |> report(result, "register-product") |> load()}
  end

  def handle_event("add_wish", params, socket) do
    result =
      with {:ok, nickname} <- required(params, "nickname", "닉네임"),
           {:ok, product_id} <- integer(params, "product_id", "상품"),
           {:ok, _} <- Shop.add_wish(nickname, product_id),
           do: {:ok, "#{nickname} 계정으로 찜했습니다."}

    {:noreply, socket |> report(result, "add-wish") |> load()}
  end

  defp load(socket) do
    names = table!(Shop.catalog_names())

    assign(socket,
      products: table!(Shop.products("", "", "")),
      sellers: for([kind, name] <- names.rows, kind == "seller", do: name),
      categories: for([kind, name] <- names.rows, kind == "category", do: name),
      product_options: product_options(),
      nicknames: open_nicknames()
    )
  end
end
