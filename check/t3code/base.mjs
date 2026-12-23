// what T3 Code's server left behind: its database, whole and with all its tables
import { DatabaseSync } from "node:sqlite"; import fs from "node:fs";
// the largest is the one with the threads
const size = (f) => fs.statSync("/root/.t3/" + f).size, f = fs.readdirSync("/root/.t3", { recursive: true }).filter((f) => /\.sqlite$/.test(f)).sort((a, b) => size(b) - size(a))[0], d = new DatabaseSync("/root/.t3/" + f, { readOnly: true });
console.log("database:", f, JSON.stringify([d.prepare("pragma integrity_check").get(), d.prepare("select count(*) n from sqlite_master").get()]));
