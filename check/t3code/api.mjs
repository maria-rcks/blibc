// stands in for the Messages API: the first answer asks for a command, the next one says what came back
import http from "node:http";
http.createServer((q, r) => { let b = ""; q.on("data", (d) => (b += d)); q.on("end", () => {
  if (!q.url.startsWith("/v1/messages") || q.method !== "POST") { r.writeHead(q.method === "HEAD" ? 200 : 404, { "content-type": "application/json" }); return r.end("{}"); }
  if (q.url.includes("count_tokens")) { r.writeHead(200, { "content-type": "application/json" }); return r.end('{"input_tokens":10}'); }
  const m = JSON.parse(b), last = m.messages.at(-1), back = Array.isArray(last.content) && last.content.find((c) => c.type === "tool_result"), can = m.tools?.some((t) => t.name === "Bash");
  const said = back ? "The command said: " + (typeof back.content === "string" ? back.content : back.content.map((c) => c.text).join("")).trim() : "A short title";
  const block = can && !back ? { type: "tool_use", id: "toolu_1", name: "Bash", input: {} } : { type: "text", text: "" };
  const delta = can && !back ? { type: "input_json_delta", partial_json: JSON.stringify({ command: "echo $((6*7)) && wc -c < README.md && uname -s", description: "Count" }) } : { type: "text_delta", text: said };
  const id = "msg_" + Math.floor(performance.now()), msg = { id, type: "message", role: "assistant", model: m.model, content: [], stop_reason: null, stop_sequence: null, usage: { input_tokens: 10, output_tokens: 1 } }, stop = can && !back ? "tool_use" : "end_turn";
  if (!m.stream) { r.writeHead(200, { "content-type": "application/json" }); return r.end(JSON.stringify({ ...msg, content: [{ type: "text", text: said }], stop_reason: stop })); }
  r.writeHead(200, { "content-type": "text/event-stream" }); for (const e of [{ type: "message_start", message: msg }, { type: "content_block_start", index: 0, content_block: block }, { type: "content_block_delta", index: 0, delta }, { type: "content_block_stop", index: 0 }, { type: "message_delta", delta: { stop_reason: stop, stop_sequence: null }, usage: { output_tokens: 9 } }, { type: "message_stop" }]) r.write(`event: ${e.type}\ndata: ${JSON.stringify(e)}\n\n`); r.end();
}); }).listen(4999, "127.0.0.1");
