import json
import os
import tempfile

from analysis.scripts.compute_metrics import compute_metrics_from_dirs


def write_json(path, data):
    with open(path, "w", encoding="utf-8") as f:
        json.dump(data, f)


def test_margin_and_type_matching(tmp_path):
    outputs_dir = tmp_path / "outputs"
    dataset_root = tmp_path / "dataset"
    outputs_dir.mkdir()
    (dataset_root / "contracts" / "c1").mkdir(parents=True)

    # ground-truth: one vuln at line 10 type 'arithmetic'
    meta = {
        "contract_id": "c1",
        "vulnerabilities": [{"type": "arithmetic", "lines": [10]}],
    }
    write_json(dataset_root / "contracts" / "c1" / "metadata.json", meta)

    # prediction: same type but at line 12 (within margin 2)
    out = {
        "contract_id": "c1",
        "vulnerabilities": [{"type": "arithmetic", "line": 12}],
    }
    write_json(outputs_dir / "c1.json", out)

    metrics = compute_metrics_from_dirs(
        str(outputs_dir), str(dataset_root), margin=2, match_type=True
    )
    assert metrics["total"]["tp"] == 1
    assert metrics["total"]["fn"] == 0
