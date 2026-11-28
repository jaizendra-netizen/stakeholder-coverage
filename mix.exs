defmodule StakeholderCoverage.MixProject do
  use Mix.Project

  def project do
    [
      app: :stakeholder_coverage,
      version: "1.0.0",
      elixir: "~> 1.14",
      start_permanent: false,
      deps: [{:ex_doc, "~> 0.34", only: :dev, runtime: false}],
      docs: [main: "readme", extras: ["README.md"], source_url: "https://github.com/jaizendra-netizen/stakeholder-coverage", homepage_url: "https://www.onegtmlab.dev/glossary/stakeholder-mapping"],
      description: "Elixir library and Mix task that checks stakeholder coverage per account from a contacts CSV: which buying roles are covered, which are missing, and which accounts are single-threaded.",
      package: [
        licenses: ["MIT"],
        files: ~w(lib test mix.exs README.md LICENSE),
        links: %{
          "GitHub" => "https://github.com/jaizendra-netizen/stakeholder-coverage",
          "Website" => "https://www.onegtmlab.dev/glossary/stakeholder-mapping"
        }
      ]
    ]
  end

  def application, do: [extra_applications: [:logger]]
end
