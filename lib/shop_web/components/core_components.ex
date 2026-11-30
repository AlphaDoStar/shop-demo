defmodule ShopWeb.CoreComponents do
  use Phoenix.Component

  attr :table, :map, required: true
  slot :action

  def result_table(assigns) do
    shown =
      for {name, i} <- Enum.with_index(assigns.table.columns), not hidden?(name), do: {name, i}

    assigns =
      assigns
      |> assign(:shown, shown)
      |> assign(:numeric, numeric_columns(assigns.table))

    ~H"""
    <p :if={@table.rows == []} class="empty">결과가 없습니다</p>
    <div :if={@table.rows != []} class="table-box">
      <table>
        <thead>
          <tr>
            <th :for={{name, i} <- @shown} class={i in @numeric && "n"}>{name}</th>
            <th :if={@action != []}></th>
          </tr>
        </thead>
        <tbody>
          <tr :for={row <- @table.rows}>
            <td :for={{_name, i} <- @shown} class={i in @numeric && "n"}>
              {cell(Enum.at(row, i))}
            </td>
            <td :if={@action != []} class="act">
              {render_slot(@action, Map.new(Enum.zip(@table.columns, row)))}
            </td>
          </tr>
        </tbody>
      </table>
    </div>
    <p :if={@table.rows != []} class="count">{length(@table.rows)}행</p>
    """
  end

  defp hidden?(name), do: String.starts_with?(name, "_")

  defp numeric_columns(%{columns: columns, rows: rows}) do
    for i <- 0..(length(columns) - 1)//1,
        Enum.any?(rows, &is_integer(Enum.at(&1, i))),
        do: i
  end

  defp cell(nil), do: ""
  defp cell(value) when is_integer(value), do: group_digits(value)
  defp cell(%Date{} = date), do: Date.to_iso8601(date)

  defp cell(%DateTime{} = at),
    do: at |> DateTime.add(9 * 3600) |> Calendar.strftime("%Y-%m-%d %H:%M")

  defp cell(value), do: to_string(value)

  defp group_digits(n) when n < 0, do: "-" <> group_digits(-n)

  defp group_digits(n) do
    n
    |> Integer.to_string()
    |> String.reverse()
    |> String.replace(~r/(\d{3})(?=\d)/, "\\1,")
    |> String.reverse()
  end

  attr :id, :string, default: nil, doc: "한 화면에 같은 name의 칸이 둘 이상이면 직접 준다"
  attr :name, :string, required: true
  attr :label, :string, required: true
  attr :value, :any, default: nil
  attr :type, :string, default: "text"
  attr :options, :list, default: nil, doc: "[{보이는 글자, 값}]"
  attr :list, :list, default: nil, doc: "자동 완성 후보 글자들"
  attr :class, :string, default: nil

  def field(assigns) do
    assigns =
      assign(assigns, :id, assigns.id || "f-" <> String.replace(assigns.name, ~r/\W/, "-"))

    ~H"""
    <div class={["field", @class]}>
      <label for={@id}>{@label}</label>
      <select :if={@options} id={@id} name={@name}>
        <option
          :for={{text, value} <- @options}
          value={value}
          selected={to_string(value) == to_string(@value)}
        >
          {text}
        </option>
      </select>
      <input
        :if={!@options}
        id={@id}
        name={@name}
        value={@value}
        type={@type}
        list={@list && @id <> "-list"}
        autocomplete="off"
      />
      <datalist :if={@list} id={@id <> "-list"}>
        <option :for={text <- @list} value={text} />
      </datalist>
    </div>
    """
  end
end
