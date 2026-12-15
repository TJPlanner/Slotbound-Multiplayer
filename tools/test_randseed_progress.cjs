const assert = require('node:assert/strict');
const { readFileSync } = require('node:fs');
const { join } = require('node:path');
const { test } = require('node:test');
const { runInNewContext } = require('node:vm');

const createProgress = runInNewContext(`${readFileSync(join(__dirname, 'randseed_progress.js'), 'utf8')}\ncreateSlotboundProgress`);

function element(attributes = {}) {
  return {
    attributes,
    textContent: '',
    dataset: {},
    setAttribute(name, value) { attributes[name] = value; },
    removeAttribute(name) { delete attributes[name]; },
    toggleAttribute(name, present) {
      if (present) this.setAttribute(name, '');
      else this.removeAttribute(name);
    },
    set value(bytes) { this.setAttribute('value', bytes); },
  };
}

function fixture() {
  const reports = [];
  const status = element();
  const percentage = element();
  const meter = element();
  const steps = [element({ 'aria-current': 'step' }), element(), element()];
  const progress = createProgress(status, percentage, meter, steps, 1000, bytes => reports.push(bytes));
  return { status, percentage, meter, steps, reports, progress };
}

function xhr(encoding = null, status = 200) {
  return { status, getResponseHeader: name => name === 'Content-Encoding' ? encoding : null };
}

test('unknown length uses the build total, renders <1 through 99%, and waits for the real load to finish', () => {
  const { progress, status, percentage, meter, reports } = fixture();
  progress.checkPackage();
  progress.selectPackage(false);
  assert.equal(status.textContent, 'Waiting for game files…');
  assert.equal(meter.attributes.value, undefined);
  assert.equal(progress.archiveProgress(xhr(), { loaded: 4, lengthComputable: false, total: 0 }), true);
  assert.equal(percentage.textContent, '<1%');
  assert.equal(meter.attributes.value, 4);
  assert.equal(meter.attributes['data-tiny'], '');
  assert.equal(meter.max, 1000);
  assert.equal(progress.archiveProgress(xhr(), { loaded: 4 }), false);
  assert.equal(progress.archiveProgress(xhr(), { loaded: 2 }), false);
  progress.archiveProgress(xhr(), { loaded: 995, lengthComputable: true, total: 1000 });
  assert.equal(percentage.textContent, '99%');
  assert.equal(meter.attributes['data-tiny'], undefined);
  progress.archiveProgress(xhr(), { loaded: 1000, lengthComputable: true, total: 1000 });
  assert.deepEqual(reports, [4, 995]);
  assert.equal(progress.archiveReceived(1000), true);
  assert.equal(progress.archiveReceived(1000), true);
  assert.equal(percentage.textContent, '');
  assert.equal(meter.attributes.value, undefined);
  assert.deepEqual(reports, [4, 995, 1000]);
});

test('encoded bytes, incompatible totals and partial responses keep the meter indeterminate', () => {
  for (const [request, lengthComputable, total] of [[xhr('gzip'), false, 0],
    [xhr(), true, 800], [xhr(null, 206), true, 1000]]) {
    const { progress, meter, percentage, reports } = fixture();
    progress.selectPackage(false);
    assert.equal(progress.archiveProgress(request, { loaded: 400, lengthComputable, total }), true);
    assert.equal(progress.archiveReceived(800), false);
    assert.deepEqual(reports, []);
    assert.equal(meter.attributes.value, undefined);
    assert.equal(percentage.textContent, '');
    assert.equal(progress.archiveReceived(1000), true);
    assert.deepEqual(reports, [1000]);
  }
});

test('warm and one-shot loads complete real stages without painting a percentage', () => {
  for (const cached of [true, false]) {
    const { progress, status, steps, percentage, meter, reports } = fixture();
    progress.startEngine();
    progress.checkPackage();
    progress.selectPackage(cached);
    assert.equal(steps[0].dataset.complete, '');
    assert.equal(steps[1].attributes['aria-current'], 'step');
    assert.equal(status.textContent, cached ? 'Reading cached game files…' : 'Waiting for game files…');
    if (!cached) {
      progress.archiveProgress(xhr(), { loaded: 1000 });
      progress.archiveReceived(1000);
    }
    progress.startMenu();
    assert.equal(steps[1].dataset.complete, '');
    assert.equal(steps[2].attributes['aria-current'], 'step');
    assert.equal(status.textContent, 'Loading game assets…');
    progress.openMenu();
    progress.selectPackage(true);
    assert.equal(status.textContent, 'Opening the menu…');
    assert.equal(percentage.textContent, '');
    assert.equal(meter.attributes.value, undefined);
    progress.stop();
    assert.equal(progress.archiveReceived(1000), false);
    assert.deepEqual(reports, cached ? [] : [1000]);
  }
});
