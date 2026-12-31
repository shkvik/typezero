import { readInt } from "../../../shared/shared.js";

const liked = [];

for (let number = 1; liked.length < 1000; number++) {
  if (number % 3 !== 0 && number % 10 !== 3) {
    liked.push(number);
  }
}

for (let tests = readInt(); tests > 0; tests--) {
  console.log(liked[readInt() - 1]);
}
