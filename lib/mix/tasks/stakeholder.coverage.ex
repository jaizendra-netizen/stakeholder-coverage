defmodule Mix.Tasks.Stakeholder.Coverage do
  @shortdoc "Check stakeholder coverage per account from a contacts CSV"
  @moduledoc """
  mix stakeholder.coverage contacts.csv [--roles champion,economic_buyer]

  CSV columns: account, role. More: https://www.onegtmlab.dev/glossary/stakeholder-mapping
  """
  use Mix.Task

  @impl true
  def run(args) do
    {opts, files, _} = OptionParser.parse(args, strict: [roles: :string])

    case files do
      [file] ->
        roles = if opts[:roles], do: String.split(opts[:roles], ","), else: StakeholderCoverage.default_roles()
        file |> File.read!() |> StakeholderCoverage.parse_csv() |> StakeholderCoverage.check(roles) |> StakeholderCoverage.render() |> Mix.shell().info()

      _ ->
        Mix.raise("usage: mix stakeholder.coverage contacts.csv [--roles champion,economic_buyer]")
    end
  end
end
