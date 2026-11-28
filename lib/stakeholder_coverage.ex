defmodule StakeholderCoverage do
  @moduledoc """
  Stakeholder coverage per account (see https://www.onegtmlab.dev/glossary/stakeholder-mapping).

  Input rows are maps with "account" and "role". Each account is checked against the roles you
  require (default: champion, economic_buyer, technical_evaluator). An account with only one
  contact is flagged as single-threaded.
  """

  @default_roles ~w(champion economic_buyer technical_evaluator)

  @type result :: %{account: String.t(), contacts: non_neg_integer(), covered: [String.t()], missing: [String.t()], single_threaded: boolean()}

  @doc "Roles required by default."
  def default_roles, do: @default_roles

  @doc "Check rows (list of maps with \"account\" and \"role\") against the required roles."
  @spec check([map()], [String.t()]) :: [result()]
  def check(rows, required \\ @default_roles) do
    required = Enum.map(required, &norm/1)

    rows
    |> Enum.group_by(&(&1["account"] |> to_string() |> String.trim()))
    |> Enum.reject(fn {acct, _} -> acct == "" end)
    |> Enum.map(fn {acct, rs} ->
      roles = rs |> Enum.map(&norm(&1["role"])) |> Enum.reject(&(&1 == "")) |> Enum.uniq()
      covered = Enum.filter(required, &(&1 in roles))

      %{
        account: acct,
        contacts: length(rs),
        covered: covered,
        missing: required -- covered,
        single_threaded: length(rs) == 1
      }
    end)
    |> Enum.sort_by(&{length(&1.missing) * -1, &1.account})
  end

  @doc "Parse CSV text (header row, optional double quotes) into maps."
  def parse_csv(text) do
    case text |> String.split(~r/\r?\n/, trim: true) |> Enum.map(&split_line/1) do
      [] -> []
      [head | rows] -> Enum.map(rows, fn r -> head |> Enum.map(&String.trim/1) |> Enum.zip(r ++ List.duplicate("", max(length(head) - length(r), 0))) |> Map.new() end)
    end
  end

  defp split_line(line) do
    Regex.scan(~r/("([^"]*)"|[^,]*)(,|$)/, line, capture: :all_but_first)
    |> Enum.map(fn [f | _] -> f |> String.trim() |> String.trim("\"") end)
    |> then(fn l -> if List.last(l) == "" and String.ends_with?(line, ",") == false, do: Enum.drop(l, -1), else: l end)
  end

  @doc "Render results as plain text."
  def render(results) do
    Enum.map_join(results, "\n", fn r ->
      flag = if r.single_threaded, do: "  SINGLE-THREADED", else: ""
      miss = if r.missing == [], do: "all roles covered", else: "missing " <> Enum.join(r.missing, ", ")
      "#{r.account}: #{r.contacts} contacts, #{miss}#{flag}"
    end) <> "\n"
  end

  defp norm(nil), do: ""
  defp norm(s), do: s |> to_string() |> String.trim() |> String.downcase() |> String.replace(~r/[\s-]+/, "_")
end
