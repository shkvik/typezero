import { readInt } from "../../../shared/shared.js";

const steps = readInt();
const half = Math.trunc(steps / 2) + 1;

console.log(steps % 2 === 0 ? half * half : 2 * half * (half + 1));
