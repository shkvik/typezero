import { readText } from "../../shared/shared.js";

const players = readText();
const dangerous = players.includes("0000000") || players.includes("1111111");

console.log(dangerous ? "YES" : "NO");
