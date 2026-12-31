import { readText } from "../../shared/shared.js";

const count = new Set([...readText()]).size;

console.log(count % 2 === 0 ? "CHAT WITH HER!" : "IGNORE HIM!");
