import { readInt, readText } from "../../shared/shared.js";

const length = readInt();
const text = readText();

function fewestOperations() {
  for (let half = Math.trunc(length / 2); half > 0; half--) {
    if (text.startsWith(text.slice(0, half).repeat(2))) {
      return length - half + 1;
    }
  }

  return length;
}

console.log(fewestOperations());
