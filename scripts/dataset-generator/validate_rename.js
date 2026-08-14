#!/usr/bin/env node

const fs = require('fs');
const path = require('path');

const contractsPath = path.join(__dirname, '../../dataset/smartbugs_curated_no_comments_renamed/contracts');

// Contratos para validação
const validationContracts = [
    'smartbugs_arithmetic_10',
    'smartbugs_access_control_01',
    'smartbugs_reentrancy_01',
    'smartbugs_front_running_01',
    'smartbugs_bad_randomness_02',
];

console.log('\nValidação de Renomeação\n');

let allValid = true;

validationContracts.forEach(contractName => {
    const sourcePath = path.join(contractsPath, contractName, 'source.sol');

    if (!fs.existsSync(sourcePath)) {
        console.log(`AVISO: ${contractName}: arquivo não encontrado\n`);
        return;
    }

    const code = fs.readFileSync(sourcePath, 'utf-8');
    const lines = code.split('\n');

    console.log(`${contractName}`);
    console.log(`   Linhas: ${lines.length}`);

    // Contar identificadores renomeados (xNNN)
    const renamedPattern = /\bx\d{3}\b/g;
    const renamedMatches = code.match(renamedPattern) || [];
    const uniqueRenamed = new Set(renamedMatches);

    console.log(`   Identificadores renomeados únicos: ${uniqueRenamed.size}`);
    console.log(`   Ocorrências totais de xNNN: ${renamedMatches.length}`);

    if (uniqueRenamed.size > 0) {
        console.log(`   Exemplos: ${Array.from(uniqueRenamed).slice(0, 3).join(', ')}`);
    }

    // Validação: verificar que não há variáveis originais comuns
    const commonVarPattern = /\b(withdraw|send|transfer|balance|owner|contract|function|event)\b/g;
    const commonMatches = code.match(commonVarPattern) || [];

    // Filtrar apenas os que não são palavras-chave Solidity reais
    const keywords = new Set(['function', 'event', 'contract', 'return', 'if', 'else']);
    const suspiciousMatches = commonMatches.filter(m => !keywords.has(m));

    if (suspiciousMatches.length === 0) {
        console.log(`   Nenhuma variável comum detectada (bem renomeado!)`);
    } else {
        console.log(`   AVISO: Encontradas variáveis comuns: ${suspiciousMatches.slice(0, 3).join(', ')}`);
    }

    console.log();
});

// Spot check: validar consistência em um contrato
console.log('Spot Check: Consistência de Nomes\n');

const spotCheckContract = 'smartbugs_access_control_01';
const spotCheckPath = path.join(contractsPath, spotCheckContract, 'source.sol');
const spotCheckCode = fs.readFileSync(spotCheckPath, 'utf-8');

// Encontrar primeiro identificador renomeado e contar ocorrências
const firstMatch = spotCheckCode.match(/\bx\d{3}\b/);
if (firstMatch) {
    const firstRenamed = firstMatch[0];
    const regex = new RegExp(`\\b${firstRenamed}\\b`, 'g');
    const occurrences = spotCheckCode.match(regex) || [];

    console.log(`${spotCheckContract}`);
    console.log(`   Primeiro identificador renomeado: ${firstRenamed}`);
    console.log(`   Ocorrências no código: ${occurrences.length}`);

    // Mostrar contexto
    const lines = spotCheckCode.split('\n');
    const linesWithId = lines
        .map((line, idx) => ({
            lineNum: idx + 1,
            line,
            hasId: line.includes(firstRenamed)
        }))
        .filter(item => item.hasId)
        .slice(0, 3);

    console.log(`\n   Linhas contendo "${firstRenamed}":`);
    linesWithId.forEach(item => {
        console.log(`     Linha ${item.lineNum}: ${item.line.trim().substring(0, 70)}...`);
    });
}

console.log('\nValidação concluída!\n');
