defmodule ShopWeb.Router do
  use ShopWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_flash
    plug :put_root_layout, html: {ShopWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  scope "/", ShopWeb do
    pipe_through :browser

    get "/", PageController, :home
    get "/products", SearchController, :products
    get "/account-orders", SearchController, :account_orders
    get "/sales", SearchController, :sales
    get "/unshipped", SearchController, :unshipped
  end

  scope "/manage", ShopWeb do
    pipe_through :browser

    live "/members", MembersLive
    live "/catalog", CatalogLive
    live "/orders", OrdersLive
  end
end
