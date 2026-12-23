import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { runInNewContext, Script } from 'node:vm';

const html = readFileSync(new URL('./index.html', import.meta.url), 'utf8');
const parts = [...html.matchAll(/<script>([\s\S]*?)<\/script>/g)].map(m => m[1]);
const { cases, snapshot } = runInNewContext(parts[0] + '\n;({cases,snapshot})', {}, {timeout: 1000});
const [scenario] = cases;

test('only synthetic, offline inputs', () => {
  assert.equal(parts.length, 2);
  for (const part of parts) new Script(part);
  assert.equal(cases.length, 1);
  assert.equal(scenario.sim, true);
  assert.equal(scenario.events.length, 4);
  assert.equal(scenario.events.length, scenario.rows.length);
  assert.ok(scenario.events.every(([t]) => t === null));
  assert.doesNotMatch(html, /\b(?:fetch|WebSocket|XMLHttpRequest|sendBeacon|localStorage|historyStudy|historyCopy)\b|<script\s+src=/i);
});
test('waiting is not approval', () => {
  const wait = snapshot(scenario, 1);
  assert.equal(wait.waitingOn, 'review');
  assert.equal(wait.need, false);
  assert.notEqual(wait.nodes.find(n => n.id === 'review').kind, 'done');
});
test('review objection blocks completion', () => {
  assert.equal(snapshot(scenario, 2).need, true);
  assert.equal(snapshot(scenario, 3).need, true);
});
test('rewinding excludes future evidence', () => {
  snapshot(scenario, 3);
  for (let i=0; i<4; i++) {
    for (const n of snapshot(scenario, i).nodes) {
      const expected = scenario.events.slice(0, i+1).filter(e => e[1] === n.id || e[2] === n.id);
      assert.deepEqual(n.previous, expected);
    }
  }
});
