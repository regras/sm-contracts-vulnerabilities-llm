#!/usr/bin/env node

const fs = require("fs");
const path = require("path");

const ROOT = path.resolve(__dirname, '..', '..');

// CLI: --source <datasetDir> --target <datasetDir>
// Backward compatible: defaults to smartbugs_curated -> smartbugs_curated_no_comments.
function parseArgs(argv) {
    const args = { source: null, target: null };
    for (let i = 2; i < argv.length; i += 1) {
        const a = argv[i];
        if (a === '--source') { args.source = argv[++i]; }
        else if (a === '--target') { args.target = argv[++i]; }
    }
    return args;
}

const CLI = parseArgs(process.argv);
const SOURCE_DATASET = CLI.source
    ? path.resolve(CLI.source)
    : path.join(ROOT, 'dataset', 'smartbugs_curated');
const TARGET_DATASET = CLI.target
    ? path.resolve(CLI.target)
    : path.join(ROOT, 'dataset', 'smartbugs_curated_no_comments');

const SOURCE_CONTRACTS = path.join(SOURCE_DATASET, "contracts");
const SOURCE_METADATA = path.join(SOURCE_DATASET, "metadata");

const TARGET_CONTRACTS = path.join(TARGET_DATASET, "contracts");
const TARGET_METADATA = path.join(TARGET_DATASET, "metadata");

const TARGET_DATASET_NAME = path.basename(TARGET_DATASET);
const MAPPING_DETAILS = "Line mapping affected by comment removal";

function listContractDirs(contractsRoot) {
    return fs
        .readdirSync(contractsRoot, { withFileTypes: true })
        .filter((entry) => entry.isDirectory())
        .map((entry) => entry.name)
        .sort();
}

function ensureCleanTarget() {
    fs.rmSync(TARGET_DATASET, { recursive: true, force: true });
    fs.mkdirSync(TARGET_CONTRACTS, { recursive: true });
    fs.mkdirSync(TARGET_METADATA, { recursive: true });
}

function isWhitespace(ch) {
    return ch === " " || ch === "\t" || ch === "\r" || ch === "\n" || ch === "\f" || ch === "\v";
}

function stripCommentsWithLineAnalysis(source) {
    let state = "normal";
    let output = "";
    let i = 0;

    const lineHasCode = [];
    let currentLine = 1;
    lineHasCode[1] = false;

    const totalLines = source.split("\n").length;

    function markCode(ch) {
        if (ch === "\n") {
            currentLine += 1;
            if (lineHasCode[currentLine] === undefined) {
                lineHasCode[currentLine] = false;
            }
            return;
        }

        if (!isWhitespace(ch)) {
            lineHasCode[currentLine] = true;
        }
    }

    function emit(ch) {
        output += ch;
        if (ch === "\n") {
            currentLine += 1;
            if (lineHasCode[currentLine] === undefined) {
                lineHasCode[currentLine] = false;
            }
        }
    }

    while (i < source.length) {
        const ch = source[i];
        const next = i + 1 < source.length ? source[i + 1] : "";

        if (state === "normal") {
            if (ch === '"') {
                markCode(ch);
                emit(ch);
                state = "double_string";
                i += 1;
                continue;
            }

            if (ch === "'") {
                markCode(ch);
                emit(ch);
                state = "single_string";
                i += 1;
                continue;
            }

            if (ch === "/" && next === "/") {
                state = "line_comment";
                i += 2;
                continue;
            }

            if (ch === "/" && next === "*") {
                const prevOutputChar = output.length > 0 ? output[output.length - 1] : "";
                const nextAfterComment = i + 2 < source.length ? source[i + 2] : "";
                const shouldInsertSpacer =
                    prevOutputChar !== "" &&
                    !isWhitespace(prevOutputChar) &&
                    nextAfterComment !== "" &&
                    nextAfterComment !== "\n" &&
                    !isWhitespace(nextAfterComment);

                if (shouldInsertSpacer) {
                    emit(" ");
                }

                state = "block_comment";
                i += 2;
                continue;
            }

            markCode(ch);
            emit(ch);
            i += 1;
            continue;
        }

        if (state === "line_comment") {
            if (ch === "\n") {
                emit("\n");
                state = "normal";
            }
            i += 1;
            continue;
        }

        if (state === "block_comment") {
            if (ch === "*" && next === "/") {
                i += 2;
                state = "normal";
                continue;
            }

            if (ch === "\n") {
                emit("\n");
            }

            i += 1;
            continue;
        }

        if (state === "single_string") {
            markCode(ch);
            emit(ch);

            if (ch === "\\" && next !== "") {
                markCode(next);
                emit(next);
                i += 2;
                continue;
            }

            if (ch === "'") {
                state = "normal";
            }

            i += 1;
            continue;
        }

        if (state === "double_string") {
            markCode(ch);
            emit(ch);

            if (ch === "\\" && next !== "") {
                markCode(next);
                emit(next);
                i += 2;
                continue;
            }

            if (ch === '"') {
                state = "normal";
            }

            i += 1;
            continue;
        }
    }

    while (lineHasCode.length <= totalLines) {
        lineHasCode.push(false);
    }

    const lineMap = [];
    for (let line = 1; line <= totalLines; line += 1) {
        // A transformação preserva quebras de linha; portanto o mapeamento correto
        // é por posição de linha original -> nova, sem depender de conter código.
        lineMap[line] = line;
    }

    return {
        transformedSource: output,
        lineHasCode,
        lineMap
    };
}

function processAll() {
    const contracts = listContractDirs(SOURCE_CONTRACTS);

    ensureCleanTarget();

    for (const c of contracts) {
        const sourcePath = path.join(SOURCE_CONTRACTS, c, 'source.sol');
        const targetDir = path.join(TARGET_CONTRACTS, c);

        const content = fs.readFileSync(sourcePath, 'utf8');
        const { transformedSource, lineMap } = stripCommentsWithLineAnalysis(content);

        fs.mkdirSync(targetDir, { recursive: true });
        fs.writeFileSync(path.join(targetDir, 'source.sol'), transformedSource);

        // Locate metadata: prefer <dataset>/metadata/<id>.json, fall back to
        // <dataset>/contracts/<id>/metadata.json (SolidiFI-style layout).
        const metaCandidates = [
            path.join(SOURCE_METADATA, c, 'metadata.json'),
            path.join(SOURCE_METADATA, c + '.json'),
            path.join(SOURCE_CONTRACTS, c, 'metadata.json'),
        ];
        const metaSrc = metaCandidates.find((p) => fs.existsSync(p));
        if (metaSrc) {
            const meta = JSON.parse(fs.readFileSync(metaSrc, 'utf8'));
            // annotate transformation
            meta.transformation = meta.transformation || {};
            meta.transformation.type = 'remove_comments';
            meta.transformation.description = 'All Solidity comments were removed';
            const serialized = JSON.stringify(meta, null, 2);
            // Write both layouts so downstream tooling always finds it.
            fs.writeFileSync(path.join(TARGET_METADATA, c + '.json'), serialized);
            fs.writeFileSync(path.join(targetDir, 'metadata.json'), serialized);
        }
    }
}

if (require.main === module) {
    processAll();
}
