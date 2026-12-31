import { readTriple } from "../../../shared/shared.js";

const [startA, endA, periodA] = readTriple();
const [startB, endB, periodB] = readTriple();

function common(a, b) {
  return b === 0 ? a : common(b, a % b);
}

const step = common(periodA, periodB);
const lengthA = endA - startA + 1;
const lengthB = endB - startB + 1;

if (step > 0) {
  const shift = (((startB - startA) % step) + step) % step;
  const later = Math.min(lengthA - shift, lengthB);
  const earlier = Math.min(lengthB - step + shift, lengthA);

  console.log(Math.max(0, later, earlier));
}
