#!/usr/bin/env node

const parser = require('@solidity-parser/parser');
const fs = require('fs');
const path = require('path');

// Palavras-chave Solidity que NÃO devem ser renomeadas
const SOLIDITY_KEYWORDS = new Set([
    // tipos primitivos
    'uint', 'uint8', 'uint16', 'uint32', 'uint64', 'uint128', 'uint256',
    'int', 'int8', 'int16', 'int32', 'int64', 'int128', 'int256',
    'bool', 'string', 'bytes', 'byte',
    'bytes1', 'bytes2', 'bytes4', 'bytes8', 'bytes16', 'bytes32',
    'address', 'mapping', 'struct', 'enum',

    // palavras-chave de linguagem
    'if', 'else', 'for', 'while', 'do', 'break', 'continue',
    'return', 'function', 'contract', 'library', 'interface',
    'modifier', 'event', 'indexed', 'using', 'import', 'pragma',
    'assembly', 'throw', 'revert', 'require', 'assert',

    // visibilidade e modificadores
    'public', 'private', 'internal', 'external', 'constant',
    'payable', 'view', 'pure', 'abstract', 'virtual', 'override',
    'immutable', 'fallback',

    // built-ins globais
    'msg', 'block', 'tx', 'now', 'this', 'super', 'selfdestruct',
    'suicide',

    // outros
    'new', 'delete', 'in', 'is', 'as', 'from', 'to', 'wei', 'finney',
    'szabo', 'gwei', 'ether', 'seconds', 'minutes', 'hours', 'days',
    'weeks', 'years',

    // built-in functions/members
    'sender', 'value', 'data', 'sig', 'coinbase', 'difficulty',
    'gaslimit', 'number', 'timestamp', 'gasprice', 'origin',
    'balance', 'code', 'codehash', 'codesize',
    'length', 'push', 'pop', 'keccak256', 'sha256', 'sha3', 'ripemd160',
    'ecrecover', 'addmod', 'mulmod', 'call', 'delegatecall',
    'staticcall', 'create', 'create2',
]);

/**
 * Extrai identificadores renomeáveis do AST do contrato
 */
function extractIdentifiers(sourceCode) {
    const identifiers = new Set();

    try {
        const ast = parser.parse(sourceCode);

        // Visitor recursivo para coletar identificadores
        const visitor = {
            ContractDefinition: (node) => {
                if (node.name) identifiers.add(node.name);
            },
            FunctionDefinition: (node) => {
                if (node.name) identifiers.add(node.name);
                if (node.params) {
                    node.params.forEach(param => {
                        if (param.name) identifiers.add(param.name);
                    });
                }
            },
            StructDefinition: (node) => {
                if (node.name) identifiers.add(node.name);
                if (node.members) {
                    node.members.forEach(member => {
                        if (member.name) identifiers.add(member.name);
                    });
                }
            },
            EnumDefinition: (node) => {
                if (node.name) identifiers.add(node.name);
                if (node.members) {
                    node.members.forEach(member => {
                        if (typeof member === 'string') identifiers.add(member);
                        else if (member.name) identifiers.add(member.name);
                    });
                }
            },
            EventDefinition: (node) => {
                if (node.name) identifiers.add(node.name);
                if (node.params) {
                    node.params.forEach(param => {
                        if (param.name) identifiers.add(param.name);
                    });
                }
            },
            ModifierDefinition: (node) => {
                if (node.name) identifiers.add(node.name);
                if (node.params) {
                    node.params.forEach(param => {
                        if (param.name) identifiers.add(param.name);
                    });
                }
            },
            StateVariableDeclaration: (node) => {
                if (node.variables) {
                    node.variables.forEach(variable => {
                        if (variable.name) identifiers.add(variable.name);
                    });
                }
            },
            VariableDeclaration: (node) => {
                if (node.name) identifiers.add(node.name);
            },
            Identifier: (node) => {
                if (node.name) identifiers.add(node.name);
            },
        };

        parser.visit(ast, visitor);

    } catch (error) {
        console.error(`  AVISO: Erro ao parsear AST (usando fallback regex): ${error.message}`);
        // Fallback: extrair identificadores usando regex simples
        extractIdentifiersRegex(sourceCode, identifiers);
    }

    return identifiers;
}

/**
 * Fallback: extrai identificadores usando regex (menos preciso mas funciona em casos problemáticos)
 */
function extractIdentifiersRegex(sourceCode, identifiers) {
    // Padrão para identificadores Solidity válidos
    const identifierPattern = /\b([a-zA-Z_][a-zA-Z0-9_]*)\b/g;
    let match;

    while ((match = identifierPattern.exec(sourceCode)) !== null) {
        const identifier = match[1];
        if (!SOLIDITY_KEYWORDS.has(identifier)) {
            identifiers.add(identifier);
        }
    }
}

/**
 * Gera mapeamento de identificadores antigos → nomes renomeados
 */
function generateMapping(identifiers) {
    const mapping = {};
    let counter = 1;

    // Ordena identificadores para consistência reprodutível
    const sortedIdentifiers = Array.from(identifiers).sort();

    for (const identifier of sortedIdentifiers) {
        if (!SOLIDITY_KEYWORDS.has(identifier)) {
            mapping[identifier] = `x${String(counter).padStart(3, '0')}`;
            counter++;
        }
    }

    return mapping;
}

/**
 * Aplica renomeações preservando a estrutura de linhas
 */
function applyRenames(sourceCode, mapping) {
    let result = sourceCode;

    // Ordena mapeamento por comprimento (maior primeiro) para evitar substituições parciais
    const sortedEntries = Object.entries(mapping).sort((a, b) => b[0].length - a[0].length);

    for (const [oldName, newName] of sortedEntries) {
        // Regex com word boundaries para não substituir substrings
        const regex = new RegExp(`\\b${escapeRegExp(oldName)}\\b`, 'g');
        result = result.replace(regex, newName);
    }

    return result;
}

/**
 * Escapa caracteres especiais de regex
 */
function escapeRegExp(string) {
    return string.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
}

/**
 * Renomeia variáveis em um contrato Solidity único
 */
function renameContract(sourceCode) {
    const lines = sourceCode.split('\n');
    const lineCountBefore = lines.length;

    // Extrai identificadores
    const identifiers = extractIdentifiers(sourceCode);

    // Gera mapeamento
    const mapping = generateMapping(identifiers);

    // Aplica renomeações
    const renamed = applyRenames(sourceCode, mapping);

    // Validação: verificar que o número de linhas se mantém
    const lineCountAfter = renamed.split('\n').length;
    if (lineCountBefore !== lineCountAfter) {
        console.warn(`    AVISO: número de linhas mudou (${lineCountBefore} → ${lineCountAfter})`);
    }

    return {
        renamed,
        mapping,
        identifierCount: Object.keys(mapping).length,
        lineCount: lineCountAfter
    };
}

/**
 * Processa um único contrato no disco
 */
function processContract(contractPath) {
    try {
        // Ler arquivo source.sol
        const sourcePath = path.join(contractPath, 'source.sol');

        if (!fs.existsSync(sourcePath)) {
            console.log(`  Arquivo não encontrado: ${sourcePath}`);
            return false;
        }

        const sourceCode = fs.readFileSync(sourcePath, 'utf-8');

        // Renomear
        const { renamed, mapping, identifierCount } = renameContract(sourceCode);

        // Escrever de volta
        fs.writeFileSync(sourcePath, renamed, 'utf-8');

        console.log(`  ✓ ${path.basename(contractPath)}: ${identifierCount} identificadores renomeados`);
        return true;

    } catch (error) {
        console.error(`  Erro ao processar: ${error.message}`);
        return false;
    }
}

/**
 * Processa todos os contratos do dataset
 */
function processAllContracts(datasetPath) {
    const contractsPath = path.join(datasetPath, 'contracts');

    if (!fs.existsSync(contractsPath)) {
        console.error(`Diretório não encontrado: ${contractsPath}`);
        process.exit(1);
    }

    const contractDirs = fs.readdirSync(contractsPath)
        .filter(dir => dir.startsWith('smartbugs_'))
        .sort();

    console.log(`\nProcessando ${contractDirs.length} contratos...\n`);

    let successCount = 0;
    let failureCount = 0;

    for (const contractDir of contractDirs) {
        const contractPath = path.join(contractsPath, contractDir);
        const success = processContract(contractPath);

        if (success) {
            successCount++;
        } else {
            failureCount++;
        }
    }

    console.log(`\nResumo:`);
    console.log(`   Sucesso: ${successCount}`);
    console.log(`   Falha: ${failureCount}`);
    console.log(`   Total: ${contractDirs.length}\n`);

    return failureCount === 0;
}

// Main
if (require.main === module) {
    const datasetPath = process.argv[2] ||
        path.join(__dirname, '../../dataset/smartbugs_curated_no_comments_renamed');

    console.log(`\nRenomeiador de Variáveis Solidity`);
    console.log(`   Dataset: ${datasetPath}\n`);

    const success = processAllContracts(datasetPath);
    process.exit(success ? 0 : 1);
}

module.exports = {
    renameContract,
    extractIdentifiers,
    generateMapping,
    applyRenames,
};
