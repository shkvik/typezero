import { readText } from "../../../shared/shared.js";

const isMagic = /^(?:144|14|1)+$/.test(readText());

console.log(isMagic ? "YES" : "NO");
