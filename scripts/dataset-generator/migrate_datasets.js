#!/usr/bin/env node

const fs = require("fs");
const path = require("path");

// Assume repository layout where a sibling folder 'smartbugs-curated' may exist
const ROOT = path.resolve(__dirname, '..', '..');
const SOURCE_ROOT = path.join(ROOT, '..', 'smartbugs-curated');
const SOURCE_DATASET_DIR = path.join(SOURCE_ROOT, 'dataset');
const SOURCE_VULNS_JSON = path.join(SOURCE_ROOT, 'vulnerabilities.json');

const TARGET_ROOT = ROOT;
const TARGET_DATASET_ROOT = path.join(TARGET_ROOT, 'dataset', 'smartbugs_curated');
const TARGET_METADATA_DIR = path.join(TARGET_DATASET_ROOT, 'metadata');
const TARGET_CONTRACTS_DIR = path.join(TARGET_DATASET_ROOT, 'contracts');

const DATASET_NAME = 'smartbugs_curated';

// Overrides de decisao manual para divergencias conhecidas entre fontes.
// Neste caso, priorizamos as linhas do vulnerabilities.json.
const LINE_DECISION_OVERRIDES = new Map([
    ['dataset/other/name_registrar.sol', 'prefer_json'],
]);

const TYPE_DESCRIPTIONS = {
    access_control: 'Falha de controle de acesso que permite acao indevida.',
    arithmetic: 'Erro aritmetico (overflow/underflow) com impacto no estado ou valores.',
    bad_randomness: 'Uso de fonte previsivel de aleatoriedade em logica sensivel.',
    denial_of_service: 'Condicao que pode bloquear execucao ou progresso do contrato.',
    front_running: 'Dependencia de ordem de transacao exploravel por observacao do mempool.',
    other: 'Padrao vulneravel diverso documentado no dataset original.',
    reentrancy: 'Reentrada por chamada externa antes de atualizar estado critico.',
    short_addresses: 'Validacao insuficiente de argumentos permitindo short address attack.',
    time_manipulation: 'Uso inseguro de timestamp/bloco em logica critica.',
    unchecked_low_level_calls: 'Retorno de chamada low-level nao verificado corretamente.',
};

function listSolFilesRecursively(dir) {
    const entries = fs.readdirSync(dir, { withFileTypes: true });
    const files = [];

    for (const entry of entries) {
        const fullPath = path.join(dir, entry.name);
        if (entry.isDirectory()) {
            files.push(...listSolFilesRecursively(fullPath));
            continue;
        }
        if (entry.isFile() && entry.name.endsWith('.sol')) {
            files.push(fullPath);
        }
    }

    return files;
}

function normalizeLines(lines) {
    if (!Array.isArray(lines)) {
        return null;
    }

    const normalized = [...new Set(lines
        .map((value) => Number(value))
        .filter((value) => Number.isInteger(value) && value > 0))]
        .sort((a, b) => a - b);

    return normalized;
}

function parseCommentLines(content) {
    const firstChunk = content.split('\n').slice(0, 80).join('\n');
    const match = firstChunk.match(/@vulnerable_at_lines\s*:\s*([^\n\r*]+)/i);
    if (!match) {
        return null;
    }

    const maybeNumbers = match[1]
        .split(',')
        .map((part) => part.trim())
        .filter(Boolean)
        .map((part) => Number(part))
        .filter((value) => Number.isInteger(value) && value > 0);

    if (maybeNumbers.length === 0) {
        return null;
    }

    return [...new Set(maybeNumbers)].sort((a, b) => a - b);
}

function arraysEqual(a, b) {
    if (!Array.isArray(a) || !Array.isArray(b)) {
        return false;
    }
    if (a.length !== b.length) {
        return false;
    }
    for (let i = 0; i < a.length; i += 1) {
        if (a[i] !== b[i]) {
            return false;
        }
    }
    return true;
}

function ensureCleanTarget() {
    fs.rmSync(TARGET_DATASET_ROOT, { recursive: true, force: true });
    fs.mkdirSync(TARGET_METADATA_DIR, { recursive: true });
    fs.mkdirSync(TARGET_CONTRACTS_DIR, { recursive: true });
}

function padCounter(value) {
    return String(value).padStart(2, '0');
}

function descriptionForType(type) {
    return TYPE_DESCRIPTIONS[type] || 'Vulnerabilidade catalogada no dataset smartbugs_curated.';
}

function buildInconsistency(found, details) {
    return {
        found,
        details: found ? details : null,
    };
}

function main() {
    const vulnerabilitiesData = JSON.parse(fs.readFileSync(SOURCE_VULNS_JSON, 'utf8'));
    const vulnByPath = new Map(vulnerabilitiesData.map((item) => [item.path, item]));

    const solFiles = listSolFilesRecursively(SOURCE_DATASET_DIR)
        .map((filePath) => path.relative(SOURCE_ROOT, filePath).split(path.sep).join("/"))
        .sort();

    ensureCleanTarget();

    const countersByType = {};
    const indexContracts = [];

    let inconsistencies = 0;
    let linesFilled = 0;
    let linesNull = 0;

    for (const relativeSolPath of solFiles) {
        const pathParts = relativeSolPath.split('/');
        const folderType = pathParts[1] || 'other';

        countersByType[folderType] = (countersByType[folderType] || 0) + 1;
        const contractId = `smartbugs_${folderType}_${padCounter(countersByType[folderType])}`;

        const sourceAbsPath = path.join(SOURCE_ROOT, relativeSolPath);
        const sourceContent = fs.readFileSync(sourceAbsPath, 'utf8');

        const jsonEntry = vulnByPath.get(relativeSolPath) || null;
        const jsonVulnerabilities = Array.isArray(jsonEntry?.vulnerabilities) ? jsonEntry.vulnerabilities : [];

        let commentLines = parseCommentLines(sourceContent);
        const jsonAllLines = normalizeLines(jsonVulnerabilities.flatMap((v) => Array.isArray(v.lines) ? v.lines : []));
        const lineDecisionOverride = LINE_DECISION_OVERRIDES.get(relativeSolPath) || null;

        if (lineDecisionOverride === 'prefer_json' && Array.isArray(jsonAllLines)) {
            commentLines = jsonAllLines;
        }

        let inconsistency = buildInconsistency(false, null);
        let canUseLines = false;

        if (!jsonEntry) {
            inconsistency = buildInconsistency(true, `Contrato sem entrada em vulnerabilities.json: ${relativeSolPath}`);
        } else if (!commentLines && !jsonAllLines) {
            inconsistency = buildInconsistency(true, 'Nenhuma das fontes possui linhas vulneraveis parseaveis (JSON e comentario).');
        } else if (!commentLines || !jsonAllLines) {
            inconsistency = buildInconsistency(true, `Apenas uma fonte possui linhas: json=${JSON.stringify(jsonAllLines)} comentario=${JSON.stringify(commentLines)}`);
        } else if (!arraysEqual(jsonAllLines, commentLines)) {
            inconsistency = buildInconsistency(true, `Divergencia nas linhas vulneraveis: json=${JSON.stringify(jsonAllLines)} comentario=${JSON.stringify(commentLines)}`);
        } else {
            canUseLines = true;
        }

        if (inconsistency.found) {
            inconsistencies += 1;
        }

        let vulnerabilities = [];

        if (jsonVulnerabilities.length > 0) {
            vulnerabilities = jsonVulnerabilities.map((v) => {
                const type = v.category || folderType;
                const normalizedEntryLines = normalizeLines(v.lines);
                const lines = canUseLines ? normalizedEntryLines : null;

                if (lines === null) {
                    linesNull += 1;
                } else {
                    linesFilled += 1;
                }

                return {
                    type,
                    lines,
                    function: null,
                    description: descriptionForType(type),
                };
            });
        }

        // write contract
        const contractDir = path.join(TARGET_CONTRACTS_DIR, contractId);
        fs.mkdirSync(contractDir, { recursive: true });
        fs.writeFileSync(path.join(contractDir, 'source.sol'), sourceContent);

        const metadata = {
            contract_id: contractId,
            dataset: DATASET_NAME,
            original_path: relativeSolPath,
            vulnerabilities,
            num_vulnerabilities: vulnerabilities.length,
            inconsistency: inconsistency,
            transformation: {
                type: 'migrated',
                description: 'Normalized from smartbugs-curated reference',
            },
        };

        fs.writeFileSync(path.join(TARGET_METADATA_DIR, `${contractId}.json`), JSON.stringify(metadata, null, 2));
        indexContracts.push({ contract_id: contractId, path: contractDir });
    }

    // write index.json
    fs.writeFileSync(path.join(TARGET_METADATA_DIR, 'index.json'), JSON.stringify(indexContracts, null, 2));

    console.log('Migration complete.');
}

if (require.main === module) {
    main();
}
