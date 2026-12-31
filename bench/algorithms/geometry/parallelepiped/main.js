import { readTriple } from "../../shared/shared.js";

const [first, second, third] = readTriple();

for (let a = 1; a <= first; a++) {
  if (first % a === 0 && second % a === 0) {
    const b = Math.trunc(first / a);
    const c = Math.trunc(second / a);

    if (b * c === third) {
      console.log(4 * (a + b + c));
      break;
    }
  }
}
