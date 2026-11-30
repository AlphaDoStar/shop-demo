defmodule ShopWeb.MembersLive do
  use ShopWeb, :live_view
  import ShopWeb.Manage

  def mount(_params, _session, socket) do
    {:ok, socket |> assign(page_title: "회원 관리") |> load()}
  end

  def handle_event("sign_up", params, socket) do
    result =
      with {:ok, nickname} <- required(params, "nickname", "닉네임"),
           {:ok, _account_id} <- Shop.sign_up(nickname),
           do: {:ok, "#{nickname} 계정을 생성했습니다."}

    {:noreply, socket |> report(result, "sign-up") |> load()}
  end

  def handle_event("close_account", %{"account_id" => id}, socket) do
    result =
      with {:ok, _account_id} <- Shop.close_account(String.to_integer(id)),
           do: {:ok, "계정이 탈퇴 처리되었습니다. 주문 기록은 그대로 보존됩니다."}

    {:noreply, socket |> report(result) |> load()}
  end

  defp load(socket) do
    assign(socket, accounts: table!(Shop.accounts()))
  end
end
