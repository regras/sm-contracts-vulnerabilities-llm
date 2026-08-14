import argparse
import csv
import json
import math

from analysis.scripts import aggregate_experiment_runs as aggregate_script
from analysis.scripts import run_experiment
from analysis.scripts.aggregate_experiment_runs import aggregate_experiment_runs
from analysis.scripts.experiment_runs import (
    count_runs,
    expected_output_filename,
    missing_contract_ids,
    next_run_dir,
)
from analysis.scripts.migrate_legacy_outputs import migrate_legacy_outputs
from analysis.scripts.run_experiment import find_incomplete_run


def write_json(path, data):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(data), encoding="utf-8")


def test_expand_datasets_all_and_single():
    assert run_experiment.expand_datasets("all") == [
        "curated",
        "no_comments",
        "smartbugs_curated_no_comments_renamed",
        "smartbugs_curated_renamed",
        "smartbugs_curated_adversarial",
    ]
    assert run_experiment.expand_datasets("smartbugs_curated_no_comments_renamed") == ["smartbugs_curated_no_comments_renamed"]


def parsed_args(dataset="all"):
    return argparse.Namespace(
        version="baseline",
        dataset=dataset,
        model="deepseek-r1:7b",
        target_runs=3,
        outputs_dir="analysis/outputs",
        tools=None,
        limit=None,
        retry_missing=True,
        retry_rounds=1,
        retry_cooldown_s=30.0,
    )


def aggregate_parsed_args(dataset="all"):
    return argparse.Namespace(
        version="baseline",
        dataset=dataset,
        model="deepseek-r1_7b",
        outputs_dir="analysis/outputs",
        dataset_root="dataset",
        margin=0,
        match_type=True,
        exclude_legacy=False,
    )


def test_discover_experiment_combinations_from_runs_dirs(tmp_path):
    outputs_dir = tmp_path / "outputs"
    (outputs_dir / "baseline" / "m1" / "curated" / "runs").mkdir(parents=True)
    (outputs_dir / "baseline" / "m1" / "smartbugs_curated_no_comments_renamed" / "runs").mkdir(parents=True)
    (outputs_dir / "prefix" / "m2" / "no_comments" / "runs").mkdir(parents=True)
    (outputs_dir / "prefix" / "m2" / "not_a_dataset" / "runs").mkdir(parents=True)

    assert aggregate_script.discover_experiment_combinations(
        outputs_dir, "all", "all", "all"
    ) == [
        ("baseline", "m1", "curated"),
        ("baseline", "m1", "smartbugs_curated_no_comments_renamed"),
        ("prefix", "m2", "no_comments"),
    ]
    assert aggregate_script.discover_experiment_combinations(
        outputs_dir, "baseline", "m1", "smartbugs_curated_no_comments_renamed"
    ) == [("baseline", "m1", "smartbugs_curated_no_comments_renamed")]


def test_main_with_dataset_all_runs_each_dataset_in_order(monkeypatch):
    calls = []

    monkeypatch.setattr(run_experiment, "parse_args", lambda: parsed_args("all"))

    def fake_run_until_target(**kwargs):
        calls.append(kwargs["dataset"])
        return [{"falha": 0}]

    monkeypatch.setattr(run_experiment, "run_until_target", fake_run_until_target)

    assert run_experiment.main() == 0
    assert calls == ["curated", "no_comments", "smartbugs_curated_no_comments_renamed", "smartbugs_curated_renamed", "smartbugs_curated_adversarial"]


def test_main_dataset_all_continues_after_dataset_exception(monkeypatch):
    calls = []

    monkeypatch.setattr(run_experiment, "parse_args", lambda: parsed_args("all"))

    def fake_run_until_target(**kwargs):
        dataset = kwargs["dataset"]
        calls.append(dataset)
        if dataset == "no_comments":
            raise RuntimeError("boom")
        return []

    monkeypatch.setattr(run_experiment, "run_until_target", fake_run_until_target)

    assert run_experiment.main() == 1
    assert calls == ["curated", "no_comments", "smartbugs_curated_no_comments_renamed", "smartbugs_curated_renamed", "smartbugs_curated_adversarial"]


def test_main_returns_failure_when_any_dataset_has_run_failures(monkeypatch):
    monkeypatch.setattr(run_experiment, "parse_args", lambda: parsed_args("all"))

    def fake_run_until_target(**kwargs):
        if kwargs["dataset"] == "smartbugs_curated_no_comments_renamed":
            return [{"falha": 2}]
        return [{"falha": 0}]

    monkeypatch.setattr(run_experiment, "run_until_target", fake_run_until_target)

    assert run_experiment.main() == 1


def test_aggregate_expand_datasets_all_and_single():
    assert aggregate_script.expand_datasets("all") == [
        "curated",
        "no_comments",
        "smartbugs_curated_no_comments_renamed",
        "smartbugs_curated_renamed",
        "smartbugs_curated_adversarial",
    ]
    assert aggregate_script.expand_datasets("smartbugs_curated_no_comments_renamed") == ["smartbugs_curated_no_comments_renamed"]


def test_aggregate_main_with_dataset_all_runs_each_dataset_in_order(monkeypatch):
    calls = []
    csv_calls = []

    monkeypatch.setattr(
        aggregate_script, "parse_args", lambda: aggregate_parsed_args("all")
    )
    monkeypatch.setattr(
        aggregate_script,
        "discover_experiment_combinations",
        lambda outputs_dir, version, model, dataset: [
            ("baseline", "deepseek-r1_7b", "curated"),
            ("baseline", "deepseek-r1_7b", "no_comments"),
            ("baseline", "deepseek-r1_7b", "smartbugs_curated_no_comments_renamed"),
        ],
    )
    monkeypatch.setattr(
        aggregate_script,
        "write_metrics_total_csv",
        lambda outputs_dir: (
            csv_calls.append(outputs_dir) or "metrics_total.csv",
            0,
            [],
        ),
    )

    def fake_aggregate_experiment_runs(**kwargs):
        calls.append(kwargs["dataset"])
        return {
            "outputs_dir": f"analysis/outputs/baseline/deepseek-r1_7b/{kwargs['dataset']}",
            "runs": [{"run": "r000"}],
        }

    monkeypatch.setattr(
        aggregate_script,
        "aggregate_experiment_runs",
        fake_aggregate_experiment_runs,
    )

    assert aggregate_script.main() == 0
    assert calls == ["curated", "no_comments", "smartbugs_curated_no_comments_renamed"]
    assert csv_calls == ["analysis/outputs"]


def test_aggregate_main_dataset_all_continues_after_dataset_exception(monkeypatch):
    calls = []
    csv_calls = []

    monkeypatch.setattr(
        aggregate_script, "parse_args", lambda: aggregate_parsed_args("all")
    )
    monkeypatch.setattr(
        aggregate_script,
        "discover_experiment_combinations",
        lambda outputs_dir, version, model, dataset: [
            ("baseline", "deepseek-r1_7b", "curated"),
            ("baseline", "deepseek-r1_7b", "no_comments"),
            ("baseline", "deepseek-r1_7b", "smartbugs_curated_no_comments_renamed"),
        ],
    )
    monkeypatch.setattr(
        aggregate_script,
        "write_metrics_total_csv",
        lambda outputs_dir: (
            csv_calls.append(outputs_dir) or "metrics_total.csv",
            0,
            [],
        ),
    )

    def fake_aggregate_experiment_runs(**kwargs):
        dataset = kwargs["dataset"]
        calls.append(dataset)
        if dataset == "no_comments":
            raise RuntimeError("boom")
        return {
            "outputs_dir": f"analysis/outputs/baseline/deepseek-r1_7b/{dataset}",
            "runs": [],
        }

    monkeypatch.setattr(
        aggregate_script,
        "aggregate_experiment_runs",
        fake_aggregate_experiment_runs,
    )

    assert aggregate_script.main() == 1
    assert calls == ["curated", "no_comments", "smartbugs_curated_no_comments_renamed"]
    assert csv_calls == ["analysis/outputs"]


def test_aggregate_main_single_dataset_only(monkeypatch):
    calls = []
    csv_calls = []

    monkeypatch.setattr(
        aggregate_script, "parse_args", lambda: aggregate_parsed_args("smartbugs_curated_no_comments_renamed")
    )
    monkeypatch.setattr(
        aggregate_script,
        "discover_experiment_combinations",
        lambda outputs_dir, version, model, dataset: [
            ("baseline", "deepseek-r1_7b", "smartbugs_curated_no_comments_renamed")
        ],
    )
    monkeypatch.setattr(
        aggregate_script,
        "write_metrics_total_csv",
        lambda outputs_dir: (
            csv_calls.append(outputs_dir) or "metrics_total.csv",
            0,
            [],
        ),
    )

    def fake_aggregate_experiment_runs(**kwargs):
        calls.append(kwargs["dataset"])
        return {
            "outputs_dir": "analysis/outputs/baseline/deepseek-r1_7b/renamed",
            "runs": [],
        }

    monkeypatch.setattr(
        aggregate_script,
        "aggregate_experiment_runs",
        fake_aggregate_experiment_runs,
    )

    assert aggregate_script.main() == 0
    assert calls == ["smartbugs_curated_no_comments_renamed"]
    assert csv_calls == ["analysis/outputs"]


def test_write_metrics_total_csv_from_aggregate_json(tmp_path):
    outputs_dir = tmp_path / "outputs"
    aggregate_file = (
        outputs_dir / "baseline" / "deepseek-r1_7b" / "smartbugs_curated_no_comments_renamed" / "aggregate_metrics.json"
    )
    write_json(
        aggregate_file,
        {
            "runs": [{"run": "r000"}, {"run": "r001"}],
            "aggregate": {
                "total": {
                    "tp": {"mean": 1.5, "stddev": 0.5},
                    "fp": {"mean": 2.0, "stddev": 1.0},
                    "fn": {"mean": 3.0, "stddev": 1.5},
                    "precision": {"mean": 0.25, "stddev": 0.05},
                    "recall": {"mean": 0.5, "stddev": 0.1},
                    "f1": {"mean": 0.3333333333, "stddev": None},
                    "accuracy": {"mean": 0.5, "stddev": 0.1},
                },
                "execution": {
                    "error_count": {"mean": 1.5, "stddev": 0.5},
                },
            },
        },
    )

    csv_path, row_count, warnings = aggregate_script.write_metrics_total_csv(
        outputs_dir
    )

    assert csv_path == outputs_dir.resolve() / "metrics_total.csv"
    assert row_count == 1
    assert warnings == []

    with csv_path.open(encoding="utf-8", newline="") as handle:
        reader = csv.DictReader(handle, delimiter=";")
        rows = list(reader)

    assert "total_ground_truth" not in reader.fieldnames
    assert "run_count" in reader.fieldnames
    assert "error_count_mean" in reader.fieldnames
    assert "error_count_stddev" in reader.fieldnames

    row = rows[0]
    assert row["Modelo"] == "deepseek-r1_7b"
    assert row["Versão"] == "Baseline"
    assert row["Dataset"] == "smartbugs_curated_no_comments_renamed"
    assert row["run_count"] == "2"
    assert row["tp_mean"] == "1,5"
    assert row["tp_stddev"] == "0,5"
    assert row["f1_stddev"] == ""
    assert row["error_count_mean"] == "1,5"
    assert row["error_count_stddev"] == "0,5"


def test_run_detection_and_missing_contracts(tmp_path):
    base_dir = tmp_path / "outputs" / "v9" / "llama3.1_8b" / "smartbugs_curated_no_comments_renamed"
    r000 = base_dir / "runs" / "r000"
    r001 = base_dir / "runs" / "r001"
    r000.mkdir(parents=True)
    r001.mkdir(parents=True)

    write_json(
        r001 / expected_output_filename("smartbugs_curated_no_comments_renamed", "smartbugs_a_01"),
        {"contract_id": "smartbugs_a_01", "vulnerabilities": []},
    )

    expected = ["smartbugs_a_01", "smartbugs_a_02"]

    assert next_run_dir(base_dir).name == "r002"
    assert missing_contract_ids(r001, expected, "smartbugs_curated_no_comments_renamed") == ["smartbugs_a_02"]
    assert find_incomplete_run(base_dir, expected, "smartbugs_curated_no_comments_renamed") == r000
    assert count_runs(base_dir) == 2


def patch_experiment_runner(monkeypatch, tmp_path, output_policy=None):
    contract_dir = tmp_path / "dataset" / "contracts" / "smartbugs_a_01"
    contract_dir.mkdir(parents=True)
    calls = []

    monkeypatch.setattr(
        run_experiment,
        "configure_runtime",
        lambda model, tools: "llama3.1:8b",
    )
    monkeypatch.setattr(
        run_experiment,
        "get_contract_dirs",
        lambda dataset, limit=None: [contract_dir],
    )

    def fake_run_single_repetition(run_dir, contracts, dataset, model, version, tools):
        calls.append(run_dir.name)
        run_dir.mkdir(parents=True, exist_ok=True)
        should_write = True if output_policy is None else output_policy(run_dir.name)
        if should_write:
            write_json(
                run_dir / expected_output_filename(dataset, "smartbugs_a_01"),
                {"contract_id": "smartbugs_a_01", "vulnerabilities": []},
            )
        return {
            "run": run_dir.name,
            "falha": 0 if should_write else 1,
            "complete": should_write,
        }

    monkeypatch.setattr(
        run_experiment,
        "run_single_repetition",
        fake_run_single_repetition,
    )
    return calls


def test_target_runs_counts_r000_and_creates_only_missing_total(monkeypatch, tmp_path):
    calls = patch_experiment_runner(monkeypatch, tmp_path)
    outputs_dir = tmp_path / "outputs"
    base_dir = outputs_dir / "slither" / "llama3.1_8b" / "smartbugs_curated_no_comments_renamed"
    (base_dir / "runs" / "r000").mkdir(parents=True)

    summaries = run_experiment.run_until_target(
        version="slither",
        dataset="smartbugs_curated_no_comments_renamed",
        model="llama3.1:8b",
        target_runs=2,
        outputs_dir=str(outputs_dir),
    )

    assert [summary["run"] for summary in summaries] == ["r001"]
    assert calls == ["r001"]
    assert count_runs(base_dir) == 2


def test_existing_incomplete_runs_are_not_retried_without_flag(monkeypatch, tmp_path):
    calls = patch_experiment_runner(monkeypatch, tmp_path)
    outputs_dir = tmp_path / "outputs"
    base_dir = outputs_dir / "slither" / "llama3.1_8b" / "smartbugs_curated_no_comments_renamed"
    (base_dir / "runs" / "r000").mkdir(parents=True)
    (base_dir / "runs" / "r001").mkdir(parents=True)

    run_experiment.run_until_target(
        version="slither",
        dataset="smartbugs_curated_no_comments_renamed",
        model="llama3.1:8b",
        target_runs=3,
        outputs_dir=str(outputs_dir),
    )

    assert calls == ["r002"]


def test_retry_missing_attempts_existing_runs_once_then_creates_new(
    monkeypatch, tmp_path
):
    calls = patch_experiment_runner(monkeypatch, tmp_path)
    outputs_dir = tmp_path / "outputs"
    base_dir = outputs_dir / "slither" / "llama3.1_8b" / "smartbugs_curated_no_comments_renamed"
    (base_dir / "runs" / "r000").mkdir(parents=True)
    (base_dir / "runs" / "r001").mkdir(parents=True)
    (base_dir / "runs" / "r003").mkdir(parents=True)

    run_experiment.run_until_target(
        version="slither",
        dataset="smartbugs_curated_no_comments_renamed",
        model="llama3.1:8b",
        target_runs=4,
        outputs_dir=str(outputs_dir),
        retry_missing=True,
    )

    assert calls == ["r000", "r001", "r003", "r004"]


def test_retry_rounds_sweeps_again_until_resolved_or_out_of_rounds(monkeypatch, tmp_path):
    attempts = {"r000": 0}

    def output_policy(run_name):
        attempts[run_name] += 1
        # r000 only succeeds on its second attempt (simulates a transient
        # provider error that clears up on the next retry round).
        return attempts[run_name] >= 2

    calls = patch_experiment_runner(monkeypatch, tmp_path, output_policy=output_policy)
    outputs_dir = tmp_path / "outputs"
    base_dir = outputs_dir / "slither" / "llama3.1_8b" / "smartbugs_curated_no_comments_renamed"
    (base_dir / "runs" / "r000").mkdir(parents=True)

    sleeps = []
    monkeypatch.setattr(run_experiment.time, "sleep", lambda s: sleeps.append(s))

    summaries = run_experiment.run_until_target(
        version="slither",
        dataset="smartbugs_curated_no_comments_renamed",
        model="llama3.1:8b",
        target_runs=1,
        outputs_dir=str(outputs_dir),
        retry_missing=True,
        retry_rounds=3,
        retry_cooldown_s=10.0,
    )

    # Stops as soon as nothing is missing anymore -- does not burn all 3 rounds.
    assert calls == ["r000", "r000"]
    assert sleeps == [10.0]
    assert [summary["falha"] for summary in summaries] == [1, 0]


def test_retry_rounds_gives_up_after_exhausting_rounds(monkeypatch, tmp_path):
    calls = patch_experiment_runner(
        monkeypatch, tmp_path, output_policy=lambda run_name: False
    )
    outputs_dir = tmp_path / "outputs"
    base_dir = outputs_dir / "slither" / "llama3.1_8b" / "smartbugs_curated_no_comments_renamed"
    (base_dir / "runs" / "r000").mkdir(parents=True)

    monkeypatch.setattr(run_experiment.time, "sleep", lambda s: None)

    run_experiment.run_until_target(
        version="slither",
        dataset="smartbugs_curated_no_comments_renamed",
        model="llama3.1:8b",
        target_runs=1,
        outputs_dir=str(outputs_dir),
        retry_missing=True,
        retry_rounds=3,
        retry_cooldown_s=1.0,
    )

    assert calls == ["r000", "r000", "r000"]


def test_persistent_retry_failure_does_not_block_new_runs(monkeypatch, tmp_path):
    calls = patch_experiment_runner(
        monkeypatch,
        tmp_path,
        output_policy=lambda run_name: run_name != "r000",
    )
    outputs_dir = tmp_path / "outputs"
    base_dir = outputs_dir / "slither" / "llama3.1_8b" / "smartbugs_curated_no_comments_renamed"
    (base_dir / "runs" / "r000").mkdir(parents=True)

    summaries = run_experiment.run_until_target(
        version="slither",
        dataset="smartbugs_curated_no_comments_renamed",
        model="llama3.1:8b",
        target_runs=2,
        outputs_dir=str(outputs_dir),
        retry_missing=True,
    )

    assert calls == ["r000", "r001"]
    assert [summary["falha"] for summary in summaries] == [1, 0]


def test_migrate_legacy_outputs_copies_to_r000_and_preserves_original(tmp_path):
    outputs_dir = tmp_path / "outputs"
    dataset_dir = outputs_dir / "slither" / "llama3.1_8b" / "smartbugs_curated_no_comments_renamed"
    legacy_file = dataset_dir / expected_output_filename("smartbugs_curated_no_comments_renamed", "smartbugs_a_01")
    payload = {"contract_id": "smartbugs_a_01", "vulnerabilities": []}
    write_json(legacy_file, payload)

    results = migrate_legacy_outputs(
        str(outputs_dir), versions=["slither"], models=["llama3.1_8b"], datasets=["smartbugs_curated_no_comments_renamed"]
    )

    migrated_file = dataset_dir / "runs" / "r000" / legacy_file.name
    assert results[0]["status"] == "migrated"
    assert json.loads(legacy_file.read_text(encoding="utf-8")) == payload
    assert json.loads(migrated_file.read_text(encoding="utf-8")) == payload

    second = migrate_legacy_outputs(
        str(outputs_dir), versions=["slither"], models=["llama3.1_8b"], datasets=["smartbugs_curated_no_comments_renamed"]
    )
    assert second[0]["status"] == "skipped_r000_exists"


def test_aggregate_experiment_runs_mean_stddev_and_execution_errors(tmp_path):
    dataset_root = tmp_path / "dataset"
    metadata_dir_1 = dataset_root / "contracts" / "smartbugs_a_01"
    metadata_dir_2 = dataset_root / "contracts" / "smartbugs_a_02"
    write_json(
        metadata_dir_1 / "metadata.json",
        {
            "contract_id": "smartbugs_a_01",
            "vulnerabilities": [{"type": "arithmetic", "lines": [10]}],
        },
    )
    write_json(
        metadata_dir_2 / "metadata.json",
        {"contract_id": "smartbugs_a_02", "vulnerabilities": []},
    )

    outputs_dir = tmp_path / "outputs"
    base_dir = outputs_dir / "slither" / "llama3.1_8b" / "smartbugs_curated_no_comments_renamed"
    write_json(
        base_dir
        / "runs"
        / "r000"
        / expected_output_filename("smartbugs_curated_no_comments_renamed", "smartbugs_a_01"),
        {
            "contract_id": "smartbugs_a_01",
            "vulnerabilities": [{"type": "arithmetic", "line": 10}],
        },
    )
    write_json(
        base_dir
        / "runs"
        / "r001"
        / expected_output_filename("smartbugs_curated_no_comments_renamed", "smartbugs_a_01"),
        {
            "contract_id": "smartbugs_a_01",
            "vulnerabilities": [{"type": "arithmetic", "line": 99}],
        },
    )
    write_json(
        base_dir
        / "runs"
        / "r001"
        / expected_output_filename("smartbugs_curated_no_comments_renamed", "smartbugs_a_02"),
        {"contract_id": "smartbugs_a_02", "vulnerabilities": []},
    )

    result = aggregate_experiment_runs(
        version="slither",
        dataset="smartbugs_curated_no_comments_renamed",
        model="llama3.1_8b",
        outputs_dir=str(outputs_dir),
        dataset_root=str(dataset_root),
        margin=0,
        match_type=True,
    )

    total_tp = result["aggregate"]["total"]["tp"]
    arithmetic_tp = result["aggregate"]["per_type"]["arithmetic"]["tp"]
    error_count = result["aggregate"]["execution"]["error_count"]
    complete = result["aggregate"]["execution"]["complete"]

    assert [run["run"] for run in result["runs"]] == ["r000", "r001"]
    assert result["runs"][0]["execution"]["error_count"] == 1
    assert result["runs"][1]["execution"]["error_count"] == 0
    assert total_tp["count"] == 2
    assert total_tp["mean"] == 0.5
    assert math.isclose(total_tp["stddev"], math.sqrt(0.5))
    assert arithmetic_tp["mean"] == 0.5
    assert error_count["mean"] == 0.5
    assert complete["mean"] == 0.5
    assert (base_dir / "aggregate_metrics.json").exists()
    assert (base_dir / "aggregate_metrics.csv").exists()
    assert (base_dir / "runs" / "r000" / "metrics_summary.json").exists()
