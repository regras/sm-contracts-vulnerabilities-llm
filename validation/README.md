# Validation - Validação de Resultados

Sistema para validar resultados da análise contra metadados do dataset.

## Objetivo

Comparar e validar:
- Vulnerabilidades **encontradas** (Frente 2: Analysis) vs
- Vulnerabilidades **esperadas** (Frente 1: Dataset metadata)

## Estrutura

```
validation/
├── scripts/
│   ├── compare_results.py     (Compara análise vs metadata)
│   └── metrics.py              (Calcula métricas de acurácia)
├── outputs/                    (Relatórios e resultados)
└── README.md
```

## Uso (Futura Implementação)

```bash
# Comparar resultados de análise contra metadata
python scripts/compare_results.py \
  --analysis-dir ../analysis/outputs \
  --dataset smartbugs_obfuscated

# Gerar relatório com métricas
python scripts/metrics.py \
  --validation-results validation/outputs/comparison.json
```

## Funcionalidades Planejadas

### `compare_results.py`
- [x] Arquitetura planejada
- [ ] Leitura de resultados de análise (JSON)
- [ ] Leitura de metadata do dataset
- [ ] Comparação linha-por-linha
- [ ] Detecção de falsos positivos e falsos negativos
- [ ] Geração de relatório detalhado

### `metrics.py`
- [ ] Cálculo de Precision
- [ ] Cálculo de Recall
- [ ] Cálculo de F1-Score
- [ ] Geração de gráficos
- [ ] Análise por tipo de vulnerabilidade

## 📈 Métricas a Calcular

```
Precision = TP / (TP + FP)
Recall = TP / (TP + FN)
F1 = 2 * (Precision * Recall) / (Precision + Recall)

Onde:
- TP (True Positive): Vulnerabilidade corretamente identificada
- FP (False Positive): Falsa vulnerabilidade reportada
- FN (False Negative): Vulnerabilidade não encontrada
```

## 🔗 Integração com Frentes

**Entrada:**
- Resultados de análise: `analysis/outputs/*.json`
- Metadata esperada: `dataset/smartbugs_obfuscated/metadata/`

**Saída:**
- Relatório de validação: `validation/outputs/report.json`
- Métricas agregadas: `validation/outputs/metrics.json`

## Formato de Saída

```json
{
  "dataset": "smartbugs_obfuscated",
  "timestamp": "2024-05-01T10:30:00",
  "total_contracts": 143,
  "validation_results": {
    "contract_id": "smartbugs_arithmetic_10",
    "metadata_vulnerabilities": [
      {"type": "arithmetic", "lines": [15]}
    ],
    "found_vulnerabilities": [
      {"type": "arithmetic_overflow", "linha": 15}
    ],
    "true_positives": 1,
    "false_positives": 0,
    "false_negatives": 0
  },
  "aggregated_metrics": {
    "precision": 0.95,
    "recall": 0.90,
    "f1_score": 0.92
  }
}
```

## 🔮 Próximos Passos

1. [ ] Implementar `compare_results.py`
2. [ ] Implementar `metrics.py`
3. [ ] Integração com Pipeline de CI/CD
4. [ ] Visualizações em Dash/Plotly
5. [ ] Relatórios comparativos entre variantes do dataset
