-- What scripts do most: calls, tables, strings, patterns, formatting, sorting. usage: work.lua PART SIZE
local part, n = arg[1], tonumber(arg[2])
local x = 42
local function rnd(m) x = (x * 1103515245 + 12345) % 2147483648; return x // 65536 % m + 1 end
if part == "tables" then
  local keep = {}
  for i = 1, n do local t = {i, i + 1, name = "n" .. i % 1000}; keep[rnd(5000)] = t end
  local c = 0; for _, t in pairs(keep) do c = c + t[1] end; print(c)
elseif part == "strings" then
  local out = {}
  for i = 1, n do
    local s = string.format("%d:%s:%5.2f:%x", i, "word" .. rnd(100), i / 7, i)
    if s:find("word1", 1, true) then s = s:gsub("%d+", "<%0>") end
    out[#out + 1] = s:upper():sub(3, 40)
  end
  print(#table.concat(out, "\n"))
elseif part == "sort" then
  local t = {}; for i = 1, n do t[i] = tostring(rnd(1000000)) end
  table.sort(t); print(t[1], t[n])
end
