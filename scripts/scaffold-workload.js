#!/usr/bin/env node
const fs = require('fs');
const assert = require('assert');

function validateCatalog() {
  const cat = fs.readFileSync('catalog-info.yaml', 'utf8');
  const tpl = fs.readFileSync('templates/azure-workload/template.yaml', 'utf8');
  assert(cat.includes('kind: Component'), 'catalog-info.yaml must define Backstage Component');
  assert(tpl.includes('kind: Template'), 'template.yaml must define Backstage Scaffolder Template');
  console.log('[PASS] Backstage IDP catalog & Golden Path template verified.');
}

function generateTfvars(workload, env, owner, costCenter) {
  return [
    `workload_name = "${workload}"`,
    `environment   = "${env}"`,
    `owner         = "${owner}"`,
    `cost_center   = "${costCenter}"`
  ].join('\n') + '\n';
}

if (require.main === module) {
  const mode = process.argv[2] || 'validate';
  if (mode === 'validate') {
    validateCatalog();
  } else if (mode === 'scaffold') {
    const [, , , w = 'orders', e = 'dev', o = 'team-orders', c = 'CC-2002'] = process.argv;
    console.log(generateTfvars(w, e, o, c));
  }
}

module.exports = { validateCatalog, generateTfvars };
