import { readTriple } from "../../../shared/shared.js";

const [a, b, c] = readTriple();
const bonds = [a + b - c, b + c - a, a + c - b];

if (bonds.some((bond) => bond < 0 || bond % 2 !== 0)) {
  console.log("Impossible");
} else {
  console.log(bonds.map((bond) => Math.trunc(bond / 2)).join(" "));
}
