import { readText, readWords } from "../../shared/shared.js";

const table = readText();
const canPlay = readWords().some(
  (card) =>
    card.slice(0, 1) === table.slice(0, 1) || card.slice(1) === table.slice(1),
);

console.log(canPlay ? "YES" : "NO");
