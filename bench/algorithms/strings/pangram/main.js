import { readInt, readText } from "../../shared/shared.js";

readInt();
console.log(new Set([...readText().toLowerCase()]).size === 26 ? "YES" : "NO");
