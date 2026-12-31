import { readTriple } from "../../../shared/shared.js";

const [first, wanted, step] = readTriple();

if (step === 0) {
  console.log(first === wanted ? "YES" : "NO");
} else {
  const gap = wanted - first;

  console.log(gap % step === 0 && Math.trunc(gap / step) >= 0 ? "YES" : "NO");
}
