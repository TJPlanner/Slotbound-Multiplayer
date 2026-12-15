const assert = require('node:assert/strict');
const { readFileSync } = require('node:fs');
const { join } = require('node:path');
const { test } = require('node:test');
const { runInNewContext } = require('node:vm');

const html = readFileSync(join(__dirname, '../dist/index.html'), 'utf8');
const source = html.match(/<script>([\s\S]*?)<\/script>/g).at(-1).slice(8, -9);

function fixture() {
  const handlers = new Map();
  const buttons = new Map();
  const elements = new Map();
  const scripts = [];
  const operations = [];
  const window = { addEventListener(type, handle) { handlers.set(type, handle); } };
  const document = {
    createElement(type) {
      assert.equal(type, 'script');
      return {};
    },
    body: {
      append(script) {
        assert.equal(script.async, false);
        scripts.push(script);
      },
    },
    querySelector(selector) {
      if (!elements.has(selector)) elements.set(selector, {
        hidden: selector === '#retry' || selector === '#connected-step',
        dataset: {}, addEventListener(type, handle) { buttons.set(`${selector}:${type}`, handle); },
        querySelectorAll: () => [],
      });
      return elements.get(selector);
    },
  };
  runInNewContext(source, {
    window, document, parent: window, console,
    location: { reload() { operations.push('reload'); } },
    setTimeout: () => 1, clearTimeout() {},
    createRandseedRuntime: () => ({}),
    createSlotboundProgress: () => ({
      startEngine() { operations.push('engine phase'); },
      stop() { operations.push('failed'); },
    }),
    Love() { operations.push('start Love'); },
  });
  return { scripts, operations, buttons, elements, start: handlers.get('load') };
}

test('after document load all three scripts are queued before any script settles', async () => {
  const fixtureWithScripts = fixture();
  const { scripts, operations } = fixtureWithScripts;
  assert.equal(scripts.length, 0);
  const done = fixtureWithScripts.start();
  assert.deepEqual(scripts.map(script => script.src), ['web_stage_music.js', 'game.js', 'love.js']);
  // Even when responses complete in reverse order, initialized scripts are required before Love.
  scripts[2].onload();
  scripts[1].onload();
  await Promise.resolve();
  assert.deepEqual(operations, []);
  scripts[0].onload();
  await done;
  assert.deepEqual(operations, ['engine phase', 'start Love']);
});

test('a failed parallel startup leaves the canvas hidden and offers a working retry', async () => {
  const failedStartup = fixture();
  const done = failedStartup.start();
  failedStartup.scripts[1].onerror(new Error('missing package loader'));
  await done;
  assert.deepEqual(failedStartup.operations, ['failed']);
  assert.equal(failedStartup.elements.get('#retry').hidden, false);
  assert.match(failedStartup.elements.get('#status').textContent, /Could not load/);
  assert.equal(failedStartup.elements.get('#canvas').dataset.ready, undefined);
  failedStartup.buttons.get('#retry:click')();
  assert.deepEqual(failedStartup.operations, ['failed', 'reload']);
});
