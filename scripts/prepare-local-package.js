#!/usr/bin/env node

const fs = require('node:fs');
const path = require('node:path');

const LOCAL_APP_NAME = 'CHMReaderLight Local';
const rootDir = path.resolve(__dirname, '..');

function prepareLocalPackage(outputDir) {
  fs.mkdirSync(outputDir, { recursive: true });
  for (const name of ['build', 'node_modules']) {
    fs.cpSync(path.join(rootDir, name), path.join(outputDir, name), { recursive: true });
  }
  for (const name of ['LICENSE', 'THIRD_PARTY_NOTICES.md']) {
    fs.copyFileSync(path.join(rootDir, name), path.join(outputDir, name));
  }
  const packageJson = JSON.parse(fs.readFileSync(path.join(rootDir, 'package.json'), 'utf8'));
  packageJson.name = 'chm-reader-light-local';
  packageJson.productName = LOCAL_APP_NAME;
  fs.writeFileSync(path.join(outputDir, 'package.json'), JSON.stringify(packageJson, null, 2) + '\n');

  for (const name of ['main.js', 'renderer.js', 'index.html']) {
    const filePath = path.join(outputDir, 'build', name);
    const contents = fs.readFileSync(filePath, 'utf8');
    // Keep the published artifact URLs while labeling local windows and menus.
    fs.writeFileSync(filePath, contents.replace(/CHMReaderLight(?!-mac-)/g, LOCAL_APP_NAME));
  }
  const mainPath = path.join(outputDir, 'build', 'main.js');
  const localIdentity = [
    "const localTestApp = require('electron').app;",
    `localTestApp.setName(${JSON.stringify(LOCAL_APP_NAME)});`,
    `localTestApp.setPath('userData', require('node:path').join(localTestApp.getPath('appData'), ${JSON.stringify(LOCAL_APP_NAME)}));`,
  ].join('\n');
  const mainContents = fs.readFileSync(mainPath, 'utf8');
  fs.writeFileSync(mainPath, mainContents.replace(/^("use strict";)/, '$1\n' + localIdentity));
  fs.copyFileSync(
    path.join(rootDir, 'resources', 'macos', 'app-logo-local.svg'),
    path.join(outputDir, 'build', 'assets', 'app-logo.svg'),
  );
}

if (require.main === module) {
  if (process.argv.length !== 3) throw new Error('Usage: prepare-local-package.js <staging-directory>');
  prepareLocalPackage(path.resolve(process.argv[2]));
}

module.exports = { LOCAL_APP_NAME, prepareLocalPackage };
