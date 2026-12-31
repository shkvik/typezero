import { readTriple } from "../../shared/shared.js";

const [a1, b1, c1] = readTriple();
const [a2, b2, c2] = readTriple();

function common() {
  const isAll1 = a1 === 0 && b1 === 0;
  const isAll2 = a2 === 0 && b2 === 0;

  if ((isAll1 && c1 !== 0) || (isAll2 && c2 !== 0)) {
    return 0;
  }

  if (isAll1 || isAll2) {
    return -1;
  }

  if (a1 * b2 !== a2 * b1) {
    return 1;
  }

  return a1 * c2 === a2 * c1 && b1 * c2 === b2 * c1 ? -1 : 0;
}

console.log(common());
