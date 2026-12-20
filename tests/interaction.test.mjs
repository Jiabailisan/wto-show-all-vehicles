import test from "node:test";
import assert from "node:assert/strict";
import { readFileSync, writeFileSync, mkdtempSync } from "node:fs";
import { join } from "node:path";
import { execFileSync } from "node:child_process";

const { WTO_SQ, WTO_TEST_OUTPUT } = process.env;
const read = path => readFileSync(join(import.meta.dirname, "..", path), "utf8");

test("grant and refresh callbacks: debounce, timeout, retry and stale response",
  { skip: !WTO_SQ || !WTO_TEST_OUTPUT }, () => {
  const src = read("client/packs/gui.vromfs.bin/scripts/jiabailisan/showallvehicles.nut");
  const body = src.slice(src.indexOf("let pending"), src.lastIndexOf("return { wtoObtain }"));
  const harness = `
let calls = [], tasks = [], notices = [], timers = [], events = []
local successes = 0
local rejectTask = false
let EATT_UPDATE_ENTITLEMENTS = 14
let broadcastEvent = @(name, p = null) events.append({ name, p })
let loc = @(k) k
let showInfoMsgBox = @(s) notices.append(s)
let matchingApiFunc = @(name, cb, args) calls.append({name, cb, args})
let char_send_action_and_load_profile = @(_) 10
let setTimeout = @(_, cb) timers.append(cb)
function clearTimer(cb) {
  let idx = timers.indexof(cb)
  if (idx != null) timers.remove(idx)
}
function addTask(_task, _options, done, failed) {
  if (rejectTask) return false
  tasks.append({done, failed})
  return true
}
${body}
let unit = {unit = "test"}
let skin = {kind = "skin", id = "test/camo"}
function click(p) { wtoObtain(p, function() { successes++ }) }
click(unit)
click(unit)
click(skin)
assert(calls.len() == 2 && calls[1].name == "wto_mod.show_all_vehicles.grant_unlock")
calls[0].cb({ok = true})
calls[0].cb({ok = true})
click(unit)
assert(tasks.len() == 1 && calls.len() == 2)
calls[1].cb({ok = false, error = "UNKNOWN_UNLOCK"})
assert(notices.top() == "wto/showAllVehicles/unknownUnlock")
tasks[0].done()
assert(successes == 1 && timers.len() == 0)
assert(events.len() == 1 && events[0].name == "ProfileUpdated" && events[0].p.transactionType == EATT_UPDATE_ENTITLEMENTS)
click(unit)
let oldTimer = timers.pop()
oldTimer()
assert(notices.top() == "wto/showAllVehicles/timeout")
click(unit)
calls[2].cb({ok = true})
oldTimer()
assert(tasks.len() == 1 && pending.len() == 1)
calls[3].cb({ok = true})
timers.pop()()
assert(notices.top() == "wto/showAllVehicles/refreshFailed")
tasks[1].done()
assert(successes == 1)
click(unit)
calls[4].cb({ok = true})
tasks[2].failed(1)
assert(notices.len() == 4 && pending.len() == 0)
rejectTask = true
click(unit)
calls[5].cb({ok = true})
assert(notices.len() == 5 && timers.len() == 0 && pending.len() == 0)
print("callbacks-ok")
`;
  const path = join(mkdtempSync(join(WTO_TEST_OUTPUT, "callbacks-")), "test.nut");
  writeFileSync(path, harness, { flag: "wx" });
  assert.match(execFileSync(WTO_SQ, [path], { encoding: "utf8" }), /callbacks-ok/);
});
