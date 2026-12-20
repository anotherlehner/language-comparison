import assert from "node:assert/strict";
import test from "node:test";
import {describe, handle, initialState} from "../src/Game.res.mjs";

test("taking and dropping multiword items updates the room and inventory", () => {
  const [taken, message] = handle(initialState, "  TAKE   old book  ");
  assert.match(message, /pick up the old book/);
  assert.match(describe(taken), /Items: None/);
  assert.match(handle(taken, "inventory")[1], /lantern, old book/);

  const [dropped] = handle(taken, "drop old book");
  assert.match(describe(dropped), /Items: old book/);
  assert.doesNotMatch(handle(dropped, "inventory")[1], /old book/);
  assert.match(describe(initialState), /Items: old book/);
  assert.match(handle(dropped, "drop old book")[1], /aren't carrying/);
});

test("the vault requires the key, even after it has been dropped", () => {
  let state = initialState;
  const command = input => {
    const [next, message] = handle(state, input);
    state = next;
    return message;
  };
  command("go north");
  assert.match(command("go east"), /locked/);
  command("go west");
  command("take rusty key");
  command("drop rusty key");
  command("go east");
  assert.match(command("go east"), /locked/);
  command("go west");
  command("take rusty key");
  command("go east");
  assert.match(command("go east"), /GAME OVER: SUCCESS/);
  assert.match(command("look"), /The Vault Interior/);
});

test("invalid commands and quit are reported", () => {
  assert.match(handle(initialState, "go nowhere")[1], /can't go/);
  assert.match(handle(initialState, "take")[1], /Take what/);
  assert.match(handle(initialState, "help")[1], /drop/);
  assert.equal(handle(initialState, "quit")[2], true);
});
