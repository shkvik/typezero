import { readPair } from "../../../shared/shared.js";

const [count, place] = readPair();
const odd = Math.trunc((count + 1) / 2);

console.log(place <= odd ? 2 * place - 1 : 2 * (place - odd));
