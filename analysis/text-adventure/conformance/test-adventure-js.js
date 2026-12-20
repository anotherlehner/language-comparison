const assert = require("node:assert/strict");
const { spawnSync } = require("node:child_process");
const { readFileSync } = require("node:fs");
const path = require("node:path");
const test = require("node:test");

const folder = path.resolve(__dirname, "..");

const play = (input) => {
  const result = spawnSync(process.execPath, ["adventure.js"], {
    cwd: folder,
    input,
    encoding: "utf8",
  });
  assert.ifError(result.error);
  assert.equal(result.status, 0, result.stderr);
  assert.equal(result.stderr, "");
  return result.stdout;
};

test("matches the shared conformance transcript", () => {
  const input = readFileSync(path.join(__dirname, "script.txt"), "utf8");
  const expected = readFileSync(path.join(__dirname, "expected.txt"), "utf8");
  assert.equal(play(input), expected);
});

test("accepts mixed-case commands and transfers items", () => {
  const output = play(
    "\nGo NORTH\nTAKE oLd kEy\nDROP OLD KEY\nget old key\nI\nexit\nhelp\n",
  );
  assert.equal(
    (output.match(/You picked up the Old Key and added it to your inventory\./g) || []).length,
    2,
  );
  assert.match(output, /You dropped the Old Key\./);
  assert.match(output, /Inventory: Old Key/);
  assert.match(output, /Quitting game\. Goodbye!/);
  assert.doesNotMatch(output, /Available commands:/);
});

test("opens the secret path even when another direction is requested", () => {
  const output = play(
    "go north\nget old key\ngo east\nget machete\ngo west\ngo south\ngo east\ngo west\ngo east\n",
  );
  assert.match(output, /The new path \(east\) is now open\./);
  assert.match(output, /You have secured the Golden Idol!/);
  assert.doesNotMatch(output, /Location: Treasure Chamber/);
});

test("ends cleanly when input is exhausted", () => {
  assert.match(play(""), /What do you do\? $/);
});
