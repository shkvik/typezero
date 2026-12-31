import { readText } from "../../../shared/shared.js";

readText();

const rows = readText();
const columns = readText();
const border = `${rows[0] ?? ""}${columns.at(-1) ?? ""}${rows.at(-1) ?? ""}${columns[0] ?? ""}`;

console.log(border === ">v<^" || border === "<^>v" ? "YES" : "NO");
