#!/usr/bin/env node

const fs = require('fs');
const path = require('path');
const { renameContract } = require('./rename_contracts');

// Testa com 3 contratos
const testContracts = [
    'smartbugs_arithmetic_10',
    'smartbugs_access_control_01',
    'smartbugs_reentrancy_01',
];

const contractsPath = path.join(__dirname, '../../dataset/smartbugs_curated_no_comments_renamed/contracts');

console.log('\nTeste de Renomeação\n');

testContracts.forEach(contractName => {
    const sourcePath = path.join(contractsPath, contractName, 'source.sol');

    if (!fs.existsSync(sourcePath)) {
        console.log(`AVISO: ${contractName}: arquivo não encontrado\n`);
        return;
    }

    const originalCode = fs.readFileSync(sourcePath, 'utf-8');
    const lineCountBefore = originalCode.split('\n').length;

    const { renamed, mapping, identifierCount } = renameContract(originalCode);
    const lineCountAfter = renamed.split('\n').length;

    console.log(`${contractName}`);
    console.log(`   Linhas antes: ${lineCountBefore}`);
    console.log(`   Linhas depois: ${lineCountAfter}`);
    console.log(`   Identificadores renomeados: ${identifierCount}`);

    if (lineCountBefore === lineCountAfter) {
        console.log(`   Linhas preservadas!\n`);

        // Mostrar algumas substituições
        console.log(`   Mapeamento (primeiros 5):`);
        Object.entries(mapping).slice(0, 5).forEach(([old, newName]) => {
            console.log(`     ${old} → ${newName}`);
        });
        console.log();

    } else {
        console.log(`   ERRO: número de linhas mudou!\n`);
    }
});
