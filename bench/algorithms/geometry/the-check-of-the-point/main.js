import { readTriple } from "../../shared/shared.js";

const [side, x, y] = readTriple();
const isInside = [x, y].every((place) => place > 0 && place < side);
const isOutside = [x, y].some((place) => place < 0 || place > side);

console.log(isInside ? 0 : isOutside ? 2 : 1);
