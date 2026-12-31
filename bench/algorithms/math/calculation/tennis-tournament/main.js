import { readTriple } from "../../../shared/shared.js";

const [players, bottles, towels] = readTriple();

console.log(`${(players - 1) * (2 * bottles + 1)} ${players * towels}`);
