defmodule ShopWeb.Layouts do
  use ShopWeb, :html

  embed_templates "layouts/*"

  attr :current, :atom, default: nil, doc: "현재 화면 (메뉴에 표시)"
  attr :flash, :map, default: %{}, doc: "관리 화면이 행동 결과를 담아 보내는 알림"
  slot :inner_block, required: true

  def app(assigns) do
    assigns = assign(assigns, :nav, nav())

    ~H"""
    <div class="page">
      <header class="top">
        <a href={~p"/"} class="brand">쇼핑몰 DB</a>
        <nav>
          <div :for={{group, links} <- @nav} class="group">
            <span class="tag">{group}</span>
            <a :for={{key, label, path} <- links} href={path} class={@current == key && "on"}>
              {label}
            </a>
          </div>
        </nav>
      </header>
      <main>
        <div id="flash">
          <p :if={text = Phoenix.Flash.get(@flash, :info)} class="flash">{text}</p>
          <p :if={text = Phoenix.Flash.get(@flash, :error)} class="flash error">{text}</p>
        </div>
        {render_slot(@inner_block)}
      </main>
    </div>
    """
  end

  defp nav do
    [
      {"검색",
       [
         {:products, "상품", ~p"/products"},
         {:account_orders, "계정별 주문", ~p"/account-orders"},
         {:sales, "기간 매출", ~p"/sales"},
         {:unshipped, "미배송", ~p"/unshipped"}
       ]},
      {"관리",
       [
         {:members, "회원", ~p"/manage/members"},
         {:catalog, "상품", ~p"/manage/catalog"},
         {:orders, "주문", ~p"/manage/orders"}
       ]}
    ]
  end
end
