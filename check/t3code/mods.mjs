// each of T3 Code's native modules by itself: ONNX with a small model, foreign calls, a terminal, parsers, speech
import { createRequire } from "node:module"; import fs from "node:fs"; import path from "node:path";
const D = "/root/.t3/runtime/versions/0.1.17", r = createRequire(D + "/node_modules/x.js"), say = (k, v) => console.log(k + ": " + (typeof v === "string" ? v : JSON.stringify(v)));
const step = async (k, f) => { try { say(k, await f()); } catch (e) { say(k, "FAILED " + String(e.message).split("\n")[0]); } };
await step("onnxruntime", async () => { const o = r("onnxruntime-node");
  // a model of one node, y = x * x, written by hand as protobuf
  const v = (n) => { const b = []; while (n > 127) { b.push((n & 127) | 128); n >>>= 7; } b.push(n); return b; }, f = (n, b) => [...v(n * 8 + 2), ...v(b.length), ...b], i = (n, x) => [...v(n * 8), ...v(x)], s = (t) => [...Buffer.from(t)];
  const io = (n) => [...f(1, s(n)), ...f(2, f(1, [...i(1, 1), ...f(2, f(1, i(1, 4)))]))];
  const node = (op, a, b) => [...f(1, s(a[0])), ...(a[1] ? f(1, s(a[1])) : []), ...f(2, s(b)), ...f(4, s(op))];
  const g = [...f(1, node("Mul", ["x", "x"], "m")), ...f(1, node("Exp", ["m"], "e")), ...f(1, node("Tanh", ["e"], "y")), ...f(2, s("g")), ...f(11, io("x")), ...f(12, io("y"))];
  const m = Uint8Array.from([...i(1, 8), ...f(7, g), ...f(8, i(2, 13))]);
  const q = await o.InferenceSession.create(m); const y = await q.run({ x: new o.Tensor("float32", Float32Array.of(0, 0.5, -1, 2), [4]) }); return [...y.y.data].map((x) => x.toFixed(6)); });
await step("koffi", () => { const k = r("koffi"); const l = k.load("libc.so.6"); return [l.func("int abs(int)")(-7), l.func("size_t strlen(const char *)")("hello"), k.load("libm.so.6").func("double pow(double, double)")(2, 10)]; });
await step("ffi-rs", () => { const { open, load, DataType: T } = r("ffi-rs"); open({ library: "c", path: "libc.so.6" }); return load({ library: "c", funcName: "atoi", retType: T.I32, paramsType: [T.String], paramsValue: ["42"] }); });
await step("node-pty", () => new Promise((ok) => { const p = r("node-pty").spawn("/bin/sh", ["-c", "stty size; exit 3"], { cols: 70, rows: 20 }); let t = ""; p.onData((d) => (t += d)); p.onExit((e) => ok([t.trim(), e.exitCode])); }));
for (const n of ["tree-sitter", "tree-sitter-bash"]) await step(n, () => { const m = { exports: {} }; process.dlopen(m, `${D}/node_modules/@cursor/sdk-linux-x64/vendor/${n}/binding.node`); return Object.keys(m.exports).slice(0, 6); });
await step("transcribe", () => { const k = r("koffi"), d = D + "/node_modules/@transcribe-cpp/linux-x64-cpu-vulkan"; const n = []; for (const f of fs.readdirSync(d).filter((f) => /\.so/.test(f) && !/vulkan/.test(f)).sort()) { try { k.load(path.join(d, f), { deep: true }); n.push(f + " ok"); } catch (e) { n.push(f + " " + e.message.slice(0, 90)); } } return n.join(", "); });
for (const f of [D + "/resource-monitor/linux-x64/t3-resource-monitor"]) await step("resource-monitor", async () => { const { spawnSync } = await import("node:child_process"); const x = spawnSync(f, ["--help"], { encoding: "utf8", timeout: 5000 }); return [x.status, (x.stdout + x.stderr).slice(0, 60)]; });
