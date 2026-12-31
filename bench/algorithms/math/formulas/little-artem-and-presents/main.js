import { readInt } from "../../../shared/shared.js";

const stones = readInt();

console.log(Math.trunc(stones / 3) * 2 + (stones % 3 === 0 ? 0 : 1));
