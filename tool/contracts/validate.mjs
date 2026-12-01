// Validates every JSON Schema under contracts/ and every example listed in
// contracts/examples/manifest.json. Valid examples must pass; invalid examples
// must fail. Fails with a non-zero exit code on any mismatch.
import { readFileSync, readdirSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import Ajv2020 from 'ajv/dist/2020.js';

const here = dirname(fileURLToPath(import.meta.url));
const repoRoot = join(here, '..', '..');
const contractsDir = join(repoRoot, 'contracts');
const examplesDir = join(contractsDir, 'examples');

const errors = [];

function fail(message) {
  errors.push(message);
}

function readJson(path) {
  try {
    return JSON.parse(readFileSync(path, 'utf8'));
  } catch (error) {
    fail(`Cannot parse ${path}: ${error instanceof Error ? error.message : String(error)}`);
    return undefined;
  }
}

const versionsPath = join(contractsDir, 'versions.json');
const versions = readJson(versionsPath);
if (versions) {
  for (const key of ['schemaVersion', 'protocolVersion', 'strokeFormatVersion', 'layoutVersion']) {
    if (!Number.isInteger(versions[key]) || versions[key] < 1) {
      fail(`versions.json: ${key} must be a positive integer`);
    }
  }
}

const ajv = new Ajv2020({ allErrors: true, strict: true });
const schemaIds = new Map();
const schemaFiles = readdirSync(contractsDir)
  .filter((name) => name.endsWith('.schema.json'))
  .sort();

if (schemaFiles.length === 0) {
  fail('No schema files found under contracts/');
}

for (const fileName of schemaFiles) {
  const path = join(contractsDir, fileName);
  const schema = readJson(path);
  if (!schema) continue;
  if (typeof schema.$id !== 'string' || !schema.$id.endsWith(`/${fileName}`)) {
    fail(`${fileName}: $id must end with /${fileName} (found ${String(schema.$id)})`);
    continue;
  }
  if (schemaIds.has(schema.$id)) {
    fail(`${fileName}: duplicate $id ${schema.$id}`);
    continue;
  }
  schemaIds.set(schema.$id, fileName);
  try {
    ajv.addSchema(schema);
  } catch (error) {
    fail(`${fileName}: schema compile failed: ${error instanceof Error ? error.message : String(error)}`);
  }
}

const manifestPath = join(examplesDir, 'manifest.json');
const exampleManifest = readJson(manifestPath);
if (!exampleManifest) {
  console.error('Cannot continue without contracts/examples/manifest.json');
  process.exit(1);
}

function schemaIdFor(fileName) {
  const target = schemaFiles.find((name) => name === fileName);
  if (!target) return undefined;
  for (const [id, file] of schemaIds) {
    if (file === fileName) return id;
  }
  return undefined;
}

function validateOne(entry, expectValid) {
  const examplePath = join(examplesDir, entry.file);
  const example = readJson(examplePath);
  if (!example) return;
  const id = schemaIdFor(entry.schema);
  if (!id) {
    fail(`${entry.file}: unknown schema ${entry.schema}`);
    return;
  }
  const validate = ajv.getSchema(id);
  if (!validate) {
    fail(`${entry.file}: schema ${entry.schema} is not compiled`);
    return;
  }
  const actual = validate(example);
  const label = expectValid ? 'valid' : 'invalid';
  if (actual === expectValid) {
    console.log(`PASS ${label} ${entry.file}`);
    return;
  }
  const details = (validate.errors ?? [])
    .map((error) => `  ${error.instancePath || '/'} ${error.message ?? 'failed'}`)
    .join('\n');
  fail(`${entry.file}: expected ${label} but validation ${actual ? 'passed' : 'failed'}\n${details}`);
}

for (const entry of exampleManifest.valid ?? []) validateOne(entry, true);
for (const entry of exampleManifest.invalid ?? []) validateOne(entry, false);

const listed = new Set([
  ...(exampleManifest.valid ?? []).map((entry) => entry.file),
  ...(exampleManifest.invalid ?? []).map((entry) => entry.file),
]);
const allExampleFiles = readdirSync(examplesDir, { recursive: true })
  .map((value) => String(value).replaceAll('\\', '/'))
  .filter((value) => value.endsWith('.json') && value !== 'manifest.json');
for (const file of allExampleFiles) {
  if (!listed.has(file)) fail(`${file}: example is not listed in examples/manifest.json`);
}

console.log(`\nSchemas: ${schemaFiles.length}; examples: ${listed.size}`);
if (errors.length > 0) {
  console.error(`\nContract validation FAILED (${errors.length} problem(s)):`);
  for (const error of errors) console.error(`- ${error}`);
  process.exit(1);
}
console.log('Contract validation PASSED');
