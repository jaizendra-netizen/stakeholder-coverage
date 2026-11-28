defmodule StakeholderCoverageTest do
  use ExUnit.Case

  @csv "account,name,role\nAcme,Ann,Champion\nAcme,Bo,Economic Buyer\nAcme,Cy,\"Technical Evaluator\"\nGlobex,Di,champion\nInitech,Ed,end_user\nInitech,Flo,champion\n"

  test "parses quoted and unquoted cells" do
    rows = StakeholderCoverage.parse_csv(@csv)
    assert length(rows) == 6
    assert Enum.at(rows, 2)["role"] == "Technical Evaluator"
  end

  test "full coverage" do
    r = StakeholderCoverage.parse_csv(@csv) |> StakeholderCoverage.check() |> Enum.find(&(&1.account == "Acme"))
    assert r.missing == []
    refute r.single_threaded
    assert r.contacts == 3
  end

  test "missing roles and single thread" do
    r = StakeholderCoverage.parse_csv(@csv) |> StakeholderCoverage.check() |> Enum.find(&(&1.account == "Globex"))
    assert r.missing == ["economic_buyer", "technical_evaluator"]
    assert r.single_threaded
  end

  test "roles are normalised" do
    r = StakeholderCoverage.check([%{"account" => "A", "role" => " Economic-Buyer "}], ["economic_buyer"])
    assert hd(r).missing == []
  end

  test "worst gaps first" do
    accts = StakeholderCoverage.parse_csv(@csv) |> StakeholderCoverage.check() |> Enum.map(& &1.account)
    assert hd(accts) in ["Globex"]
    assert List.last(accts) == "Acme"
  end

  test "custom required roles" do
    r = StakeholderCoverage.check([%{"account" => "A", "role" => "champion"}], ["champion"])
    assert hd(r).missing == []
  end

  test "render mentions single-threaded" do
    out = StakeholderCoverage.parse_csv(@csv) |> StakeholderCoverage.check() |> StakeholderCoverage.render()
    assert out =~ "Globex: 1 contacts, missing economic_buyer, technical_evaluator  SINGLE-THREADED"
    assert out =~ "Acme: 3 contacts, all roles covered"
  end
end
