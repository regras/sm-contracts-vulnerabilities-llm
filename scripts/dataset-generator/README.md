Dataset generator utilities moved from tools/ to scripts/.

Scripts disponíveis:

- `rename_contracts.js`: renomeia variaveis, funcoes e contratos de forma deterministica.
- `test_rename.js`: smoke test para a renomeacao.
- `validate_rename.js`: valida a consistencia da renomeacao.
- `create_no_comments.js`: remove comentarios preservando a estrutura de linhas.
- `migrate_datasets.js`: migra dados externos para o formato normalizado.

Uso:

```bash
node rename_contracts.js [dataset_path]
node test_rename.js
node validate_rename.js
node create_no_comments.js
node migrate_datasets.js
```

Notas:

- Os caminhos agora sao relativos ao repositorio.
- Atualize qualquer CI ou script que ainda aponte para `tools/dataset-generator/*`.
