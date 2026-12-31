import { readText } from "../../shared/shared.js";

const first = readText().toLowerCase();
const second = readText().toLowerCase();

console.log(first === second ? 0 : first < second ? -1 : 1);
