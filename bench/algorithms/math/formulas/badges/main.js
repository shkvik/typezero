import { readInt } from "../../../shared/shared.js";

const boys = readInt();
const girls = readInt();
const players = readInt();

console.log(Math.min(boys, players) - Math.max(0, players - girls) + 1);
