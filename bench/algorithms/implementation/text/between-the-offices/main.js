import { readInt, readText } from "../../../shared/shared.js";

readInt();

const days = readText();

console.log(days.startsWith("S") && days.endsWith("F") ? "YES" : "NO");
