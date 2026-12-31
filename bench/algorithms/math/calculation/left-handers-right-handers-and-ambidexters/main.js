import { readTriple } from "../../../shared/shared.js";

const [left, right, both] = readTriple();
const small = Math.min(left, right);
const large = Math.max(left, right);

console.log(
  2 *
    Math.min(small + both, Math.trunc((left + right + both) / 2), large + both),
);
