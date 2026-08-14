#!/usr/bin/env python3
"""SmartIA — Benchmark Dashboard for AI-powered Vulnerability Detection.

Usage:
    streamlit run app.py
"""

from __future__ import annotations

import json
from datetime import datetime
from pathlib import Path

import plotly.graph_objects as go
import streamlit as st
from plotly.subplots import make_subplots

OUTPUTS_DIR = Path(__file__).parent / "analysis" / "outputs"

VULN_TYPE_LABELS = {
    "access_control": "Access Control",
    "arithmetic": "Arithmetic",
    "bad_randomness": "Bad Randomness",
    "denial_of_service": "Denial of Service",
    "front_running": "Front Running",
    "other": "Other",
    "reentrancy": "Reentrancy",
    "reentrância": "Reentrancy (PT)",
    "short_addresses": "Short Addresses",
    "time_manipulation": "Time Manipulation",
    "unchecked_low_level_calls": "Unchecked Low-Level Calls",
    "vulnerabilidade_de_reentrância": "Reentrancy (PT)",
    "vulnerabilidade_de_execução_remota": "Remote Execution (PT)",
}

VULN_COLORS = {
    "access_control": "#6366f1",
    "arithmetic": "#f59e0b",
    "bad_randomness": "#8b5cf6",
    "denial_of_service": "#ef4444",
    "front_running": "#ec4899",
    "other": "#6b7280",
    "reentrancy": "#10b981",
    "reentrância": "#10b981",
    "short_addresses": "#14b8a6",
    "time_manipulation": "#f97316",
    "unchecked_low_level_calls": "#06b6d4",
    "vulnerabilidade_de_reentrância": "#10b981",
    "vulnerabilidade_de_execução_remota": "#a855f7",
}


# ---------------------------------------------------------------------------
# Data loading helpers
# ---------------------------------------------------------------------------

@st.cache_data
def discover_results() -> dict:
    """Scan outputs dir and return {version: {model: {dataset: agg_path}}}."""
    tree: dict[str, dict[str, dict[str, Path]]] = {}
    if not OUTPUTS_DIR.exists():
        return tree
    for version_dir in sorted(OUTPUTS_DIR.iterdir()):
        if not version_dir.is_dir():
            continue
        tree[version_dir.name] = {}
        for model_dir in sorted(version_dir.iterdir()):
            if not model_dir.is_dir():
                continue
            tree[version_dir.name][model_dir.name] = {}
            for dataset_dir in sorted(model_dir.iterdir()):
                if not dataset_dir.is_dir():
                    continue
                agg = dataset_dir / "aggregate_metrics.json"
                if agg.exists():
                    tree[version_dir.name][model_dir.name][dataset_dir.name] = agg
    return tree


@st.cache_data
def load_aggregate(path: str) -> dict:
    return json.loads(Path(path).read_text(encoding="utf-8"))


@st.cache_data
def load_run_summaries(dataset_path: str) -> list[dict]:
    runs_dir = Path(dataset_path) / "runs"
    if not runs_dir.exists():
        return []
    summaries = []
    for run_dir in sorted(runs_dir.iterdir()):
        sf = run_dir / "summary.json"
        if sf.exists():
            summaries.append(json.loads(sf.read_text(encoding="utf-8")))
    return summaries


@st.cache_data
def load_run_details(dataset_path: str, run_name: str) -> dict:
    ms = Path(dataset_path) / "runs" / run_name / "metrics_summary.json"
    if ms.exists():
        return json.loads(ms.read_text(encoding="utf-8"))
    return {}


def fmt(val, decimals: int = 3) -> str:
    if val is None:
        return "-"
    return f"{val:.{decimals}f}"


def fmt_pm(mean, stddev, decimals: int = 3) -> str:
    if mean is None:
        return "-"
    if stddev is None or stddev == 0:
        return f"{mean:.{decimals}f}"
    return f"{mean:.{decimals}f} ± {stddev:.{decimals}f}"


def fmt_pct(mean, stddev) -> str:
    if mean is None:
        return "-"
    m, s = mean * 100, (stddev or 0) * 100
    if s == 0:
        return f"{m:.1f}%"
    return f"{m:.1f}% ± {s:.1f}%"


# ---------------------------------------------------------------------------
# Sidebar
# ---------------------------------------------------------------------------

st.set_page_config(page_title="SmartIA Dashboard", layout="wide")
st.title("SmartIA — Benchmark Dashboard")

results_tree = discover_results()

if not results_tree:
    st.warning("Nenhum resultado encontrado em `analysis/outputs/`. Execute um benchmark primeiro.")
    st.stop()

versions = sorted(results_tree.keys())
version_labels = {
    "baseline": "Baseline",
    "prefix": "Prefixo",
    "prefix_slither": "Prefixo + Slither",
    "slither": "Slither",
    "adversarial": "Adversarial",
}

with st.sidebar:
    st.header("Configurações")
    mode = st.radio("Modo", ["Resultados", "Comparação"], horizontal=True)

    if mode == "Resultados":
        sel_version = st.selectbox(
            "Versão",
            versions,
            format_func=lambda v: version_labels.get(v, v),
        )
        models_in_version = sorted(results_tree.get(sel_version, {}).keys())
        sel_model = st.selectbox("Modelo", models_in_version)
        datasets_in_model = sorted(results_tree[sel_version][sel_model].keys())
        sel_dataset = st.selectbox("Dataset", datasets_in_model)
        agg_path = results_tree[sel_version][sel_model][sel_dataset]
        agg = load_aggregate(str(agg_path))

        has_slither_runs = any(
            r.get("tools") and "slither" in r["tools"]
            for r in agg.get("runs", [])
        )
        filter_slither = st.checkbox(
            "Apenas runs com Slither",
            value=False,
            disabled=not has_slither_runs,
        )
    else:
        sel_version_cmp = st.selectbox(
            "Versão (comparação)",
            versions,
            format_func=lambda v: version_labels.get(v, v),
            key="cmp_version",
        )
        models_cmp = sorted(results_tree.get(sel_version_cmp, {}).keys())
        sel_models_cmp = st.multiselect(
            "Modelos para comparar",
            models_cmp,
            default=models_cmp[: min(3, len(models_cmp))],
            key="cmp_models",
        )
        all_datasets_cmp = set()
        for m in sel_models_cmp:
            all_datasets_cmp.update(results_tree[sel_version_cmp][m].keys())
        sel_dataset_cmp = st.selectbox(
            "Dataset (comparação)",
            sorted(all_datasets_cmp),
            key="cmp_dataset",
        )


# ---------------------------------------------------------------------------
# Helper: filter runs by slither
# ---------------------------------------------------------------------------

def filter_runs(agg: dict, slither_only: bool) -> dict:
    if not slither_only:
        return agg
    runs = [r for r in agg.get("runs", []) if r.get("tools") and "slither" in r["tools"]]
    if not runs:
        return agg
    filtered = copy.deepcopy(agg)
    filtered["runs"] = runs
    return filtered


def recompute_aggregate(agg_filtered: dict) -> dict:
    """Recompute aggregate stats from filtered runs."""
    import statistics

    runs = agg_filtered.get("runs", [])
    if not runs:
        return agg_filtered

    all_types = set()
    for r in runs:
        all_types.update(r.get("metrics", {}).get("per_type", {}).keys())

    def _stats(values):
        clean = [v for v in values if v is not None]
        if not clean:
            return {"count": len(values), "mean": None, "stddev": None, "min": None, "max": None}
        return {
            "count": len(values),
            "mean": statistics.mean(clean),
            "stddev": statistics.stdev(clean) if len(clean) > 1 else 0.0,
            "min": min(clean),
            "max": max(clean),
        }

    agg_out = copy.deepcopy(agg_filtered)
    agg_out["aggregate"] = {
        "total": {},
        "per_type": {},
        "execution": {},
    }

    for metric in ["precision", "recall", "f1", "accuracy", "tp", "fp", "fn"]:
        vals = [r["metrics"]["total"].get(metric) for r in runs]
        agg_out["aggregate"]["total"][metric] = _stats(vals)

    for t in all_types:
        agg_out["aggregate"]["per_type"][t] = {}
        for metric in ["precision", "recall", "f1", "tp", "fp", "fn"]:
            vals = [r["metrics"].get("per_type", {}).get(t, {}).get(metric) for r in runs]
            agg_out["aggregate"]["per_type"][t][metric] = _stats(vals)

    for metric in ["expected_contracts", "generated_contracts", "missing_contracts", "error_count"]:
        vals = [r.get("execution", {}).get(metric) for r in runs]
        agg_out["aggregate"]["execution"][metric] = _stats(vals)

    return agg_out


import copy


# ---------------------------------------------------------------------------
# Mode: Results
# ---------------------------------------------------------------------------

if mode == "Resultados":
    agg_display = filter_runs(agg, filter_slither) if filter_slither else agg
    if filter_slither:
        agg_display = recompute_aggregate(agg_display)
    agg_data = agg_display.get("aggregate", {})
    total = agg_data.get("total", {})
    per_type = agg_data.get("per_type", {})
    runs_list = agg_display.get("runs", [])

    st.subheader(f"{version_labels.get(sel_version, sel_version)} — {sel_model}")
    st.caption(f"Dataset: {sel_dataset} · {len(runs_list)} run(s)")

    tabs = st.tabs(["Visão Geral", "Por Tipo", "Por Contrato", "Tempo"])

    # --- Tab: Overview ---
    with tabs[0]:
        c1, c2, c3, c4 = st.columns(4)
        c1.metric("Precision", fmt_pct(total.get("precision", {}).get("mean"), total.get("precision", {}).get("stddev")))
        c2.metric("Recall", fmt_pct(total.get("recall", {}).get("mean"), total.get("recall", {}).get("stddev")))
        c3.metric("F1-Score", fmt_pct(total.get("f1", {}).get("mean"), total.get("f1", {}).get("stddev")))
        c4.metric("Accuracy", fmt_pct(total.get("accuracy", {}).get("mean"), total.get("accuracy", {}).get("stddev")))

        c5, c6, c7, c8 = st.columns(4)
        c5.metric("TP (mean)", fmt_pm(total.get("tp", {}).get("mean"), total.get("tp", {}).get("stddev"), 1))
        c6.metric("FP (mean)", fmt_pm(total.get("fp", {}).get("mean"), total.get("fp", {}).get("stddev"), 1))
        c7.metric("FN (mean)", fmt_pm(total.get("fn", {}).get("mean"), total.get("fn", {}).get("stddev"), 1))
        gt = total.get("tp", {}).get("mean", 0) or 0
        fn = total.get("fn", {}).get("mean", 0) or 0
        total_gt = gt + fn
        c8.metric("Ground Truth", f"{total_gt:.0f}")

        st.divider()

        if runs_list:
            st.markdown("**Tempo total por run:**")
            time_rows = []
            for r in runs_list:
                meta = load_run_summaries(str(agg_path.parent))
                sm = next((s for s in meta if s.get("run") == r["run"]), {})
                t0 = sm.get("timestamp_start") or sm.get("timestamp")
                t1 = sm.get("timestamp_end")
                if t0 and t1:
                    try:
                        d0 = datetime.fromisoformat(t0)
                        d1 = datetime.fromisoformat(t1)
                        dur = (d1 - d0).total_seconds()
                        time_rows.append({"Run": r["run"], "Tempo (s)": f"{dur:.1f}"})
                    except Exception:
                        pass
            if time_rows:
                st.dataframe(time_rows, use_container_width=True, hide_index=True)

    # --- Tab: By Type ---
    with tabs[1]:
        if not per_type:
            st.info("Sem dados por tipo.")
        else:
            sorted_types = sorted(per_type.keys(), key=lambda t: per_type[t].get("f1", {}).get("mean") or -1, reverse=True)

            st.markdown("**Métricas por tipo de vulnerabilidade:**")
            rows = []
            for t in sorted_types:
                tp_m = per_type[t].get("tp", {}).get("mean")
                fp_m = per_type[t].get("fp", {}).get("mean")
                fn_m = per_type[t].get("fn", {}).get("mean")
                rows.append({
                    "Tipo": VULN_TYPE_LABELS.get(t, t),
                    "TP": fmt_pm(tp_m, per_type[t].get("tp", {}).get("stddev"), 1),
                    "FP": fmt_pm(fp_m, per_type[t].get("fp", {}).get("stddev"), 1),
                    "FN": fmt_pm(fn_m, per_type[t].get("fn", {}).get("stddev"), 1),
                    "Precision": fmt_pct(per_type[t].get("precision", {}).get("mean"), per_type[t].get("precision", {}).get("stddev")),
                    "Recall": fmt_pct(per_type[t].get("recall", {}).get("mean"), per_type[t].get("recall", {}).get("stddev")),
                    "F1": fmt_pct(per_type[t].get("f1", {}).get("mean"), per_type[t].get("f1", {}).get("stddev")),
                })
            st.dataframe(rows, use_container_width=True, hide_index=True)

            st.divider()

            # Bar chart: TP/FP/FN per type
            fig_bar = go.Figure()
            for metric, color, label in [("tp", "#10b981", "TP"), ("fp", "#ef4444", "FP"), ("fn", "#f59e0b", "FN")]:
                means = [per_type[t].get(metric, {}).get("mean") or 0 for t in sorted_types]
                stddevs = [per_type[t].get(metric, {}).get("stddev") or 0 for t in sorted_types]
                labels = [VULN_TYPE_LABELS.get(t, t) for t in sorted_types]
                fig_bar.add_trace(go.Bar(
                    name=label, x=labels, y=means, marker_color=color,
                    error_y=dict(type="data", array=stddevs, visible=True) if any(s > 0 for s in stddevs) else None,
                ))
            fig_bar.update_layout(
                barmode="group",
                title="TP / FP / FN por tipo de vulnerabilidade",
                xaxis_title="Tipo",
                yaxis_title="Quantidade",
                legend=dict(orientation="h", yanchor="bottom", y=1.02, xanchor="right", x=1),
            )
            st.plotly_chart(fig_bar, use_container_width=True)

            # Radar chart: F1 per type
            f1_vals = [per_type[t].get("f1", {}).get("mean") or 0 for t in sorted_types]
            f1_labels = [VULN_TYPE_LABELS.get(t, t) for t in sorted_types]
            fig_radar = go.Figure()
            fig_radar.add_trace(go.Scatterpolar(
                r=f1_vals + [f1_vals[0]],
                theta=f1_labels + [f1_labels[0]],
                fill="toself",
                name="F1-Score",
                line_color="#6366f1",
            ))
            fig_radar.update_layout(
                polar=dict(radialaxis=dict(visible=True, range=[0, 1])),
                title="F1-Score por tipo (radar)",
                showlegend=False,
            )
            st.plotly_chart(fig_radar, use_container_width=True)

    # --- Tab: By Contract ---
    with tabs[2]:
        if not runs_list:
            st.info("Sem runs disponíveis.")
        else:
            run_names = [r["run"] for r in runs_list]
            sel_run = st.selectbox("Selecionar run", run_names)
            run_detail = load_run_details(str(agg_path.parent), sel_run)
            details = run_detail.get("details", {})

            if not details:
                st.info("Sem detalhes por contrato para esta run.")
            else:
                show_only_errors = st.checkbox("Mostrar apenas contratos com erros", value=False)

                rows = []
                for cid in sorted(details.keys()):
                    d = details[cid]
                    tp, fp, fn = d.get("tp", 0), d.get("fp", 0), d.get("fn", 0)
                    if show_only_errors and fp == 0 and fn == 0:
                        continue
                    preds = d.get("predictions", [])
                    pred_str = "; ".join(
                        f"{p.get('type', p.get('tipo', '?'))} L{p.get('line', p.get('linha', '?'))}" for p in preds[:5]
                    )
                    if len(preds) > 5:
                        pred_str += f" (+{len(preds) - 5})"
                    rows.append({
                        "Contrato": cid,
                        "GT": d.get("ground_truth_count", "?"),
                        "TP": tp,
                        "FP": fp,
                        "FN": fn,
                        "Status": "OK" if fp == 0 and fn == 0 else f"{'FP' if fp else ''}{'FN' if fn else ''}".strip(),
                        "Previsões": pred_str,
                    })

                st.dataframe(rows, use_container_width=True, hide_index=True)

                if rows:
                    st.caption(f"{len(rows)} contrato(s) exibido(s)")

    # --- Tab: Time ---
    with tabs[3]:
        st.markdown("**Tempos de execução (computados a partir dos timestamps dos runs)**")
        time_data = []
        all_contract_durations = []
        meta = load_run_summaries(str(agg_path.parent))
        for r in runs_list:
            sm = next((s for s in meta if s.get("run") == r["run"]), {})
            t0 = sm.get("timestamp_start") or sm.get("timestamp")
            t1 = sm.get("timestamp_end")
            if t0 and t1:
                try:
                    d0 = datetime.fromisoformat(t0)
                    d1 = datetime.fromisoformat(t1)
                    total_secs = (d1 - d0).total_seconds()
                    n_contracts = r.get("execution", {}).get("generated_contracts", 143) or 143
                    avg_per = total_secs / n_contracts
                    time_data.append({
                        "Run": r["run"],
                        "Total (s)": f"{total_secs:.1f}",
                        "Média/contrato (s)": f"{avg_per:.2f}",
                        "Contratos": n_contracts,
                    })
                    all_contract_durations.append(avg_per)
                except Exception:
                    pass

        if time_data:
            st.dataframe(time_data, use_container_width=True, hide_index=True)

            if len(all_contract_durations) > 1:
                import statistics
                mean_t = statistics.mean(all_contract_durations)
                std_t = statistics.stdev(all_contract_durations)
                st.metric("Tempo médio por contrato (across runs)", f"{mean_t:.2f}s ± {std_t:.2f}s")
            elif all_contract_durations:
                st.metric("Tempo médio por contrato", f"{all_contract_durations[0]:.2f}s")

            # Bar chart of time per run
            fig_time = go.Figure()
            fig_time.add_trace(go.Bar(
                x=[d["Run"] for d in time_data],
                y=[float(d["Total (s)"]) for d in time_data],
                marker_color="#6366f1",
                text=[d["Total (s)"] for d in time_data],
                textposition="auto",
            ))
            fig_time.update_layout(title="Tempo total por run", xaxis_title="Run", yaxis_title="Tempo (s)")
            st.plotly_chart(fig_time, use_container_width=True)
        else:
            st.info("Dados de tempo não disponíveis para runs legadas (sem timestamp_start/end).")


# ---------------------------------------------------------------------------
# Mode: Comparison
# ---------------------------------------------------------------------------

else:
    st.subheader(f"Comparação de Modelos — {version_labels.get(sel_version_cmp, sel_version_cmp)}")

    if not sel_models_cmp:
        st.warning("Selecione ao menos um modelo na sidebar.")
        st.stop()

    agg_list = []
    for m in sel_models_cmp:
        p = results_tree.get(sel_version_cmp, {}).get(m, {}).get(sel_dataset_cmp)
        if p:
            a = load_aggregate(str(p))
            a["_model"] = m
            agg_list.append(a)

    if not agg_list:
        st.warning("Sem resultados para a combinação selecionada.")
        st.stop()

    # Overview comparison table
    rows = []
    for a in agg_list:
        t = a.get("aggregate", {}).get("total", {})
        rows.append({
            "Modelo": a["_model"],
            "Precision": fmt_pct(t.get("precision", {}).get("mean"), t.get("precision", {}).get("stddev")),
            "Recall": fmt_pct(t.get("recall", {}).get("mean"), t.get("recall", {}).get("stddev")),
            "F1": fmt_pct(t.get("f1", {}).get("mean"), t.get("f1", {}).get("stddev")),
            "Accuracy": fmt_pct(t.get("accuracy", {}).get("mean"), t.get("accuracy", {}).get("stddev")),
            "TP": fmt_pm(t.get("tp", {}).get("mean"), t.get("tp", {}).get("stddev"), 1),
            "FP": fmt_pm(t.get("fp", {}).get("mean"), t.get("fp", {}).get("stddev"), 1),
            "FN": fmt_pm(t.get("fn", {}).get("mean"), t.get("fn", {}).get("stddev"), 1),
        })
    st.dataframe(rows, use_container_width=True, hide_index=True)

    st.divider()

    # F1 comparison bar chart per type
    all_types = set()
    for a in agg_list:
        all_types.update(a.get("aggregate", {}).get("per_type", {}).keys())
    sorted_types = sorted(all_types)

    fig_cmp = go.Figure()
    colors = ["#6366f1", "#10b981", "#f59e0b", "#ef4444", "#ec4899", "#8b5cf6", "#06b6d4"]
    for i, a in enumerate(agg_list):
        per_t = a.get("aggregate", {}).get("per_type", {})
        f1_vals = [per_t.get(t, {}).get("f1", {}).get("mean") or 0 for t in sorted_types]
        fig_cmp.add_trace(go.Bar(
            name=a["_model"],
            x=[VULN_TYPE_LABELS.get(t, t) for t in sorted_types],
            y=f1_vals,
            marker_color=colors[i % len(colors)],
        ))
    fig_cmp.update_layout(
        barmode="group",
        title="F1-Score por tipo × modelo",
        xaxis_title="Tipo de Vulnerabilidade",
        yaxis_title="F1-Score",
        yaxis=dict(range=[0, 1]),
        legend=dict(orientation="h", yanchor="bottom", y=1.02, xanchor="right", x=1),
    )
    st.plotly_chart(fig_cmp, use_container_width=True)

    # Radar comparison
    fig_radar_cmp = go.Figure()
    for i, a in enumerate(agg_list):
        per_t = a.get("aggregate", {}).get("per_type", {})
        f1_vals = [per_t.get(t, {}).get("f1", {}).get("mean") or 0 for t in sorted_types]
        f1_labels = [VULN_TYPE_LABELS.get(t, t) for t in sorted_types]
        fig_radar_cmp.add_trace(go.Scatterpolar(
            r=f1_vals + [f1_vals[0]],
            theta=f1_labels + [f1_labels[0]],
            fill="toself",
            name=a["_model"],
            line_color=colors[i % len(colors)],
        ))
    fig_radar_cmp.update_layout(
        polar=dict(radialaxis=dict(visible=True, range=[0, 1])),
        title="F1-Score por tipo (radar comparativo)",
    )
    st.plotly_chart(fig_radar_cmp, use_container_width=True)
