import { readPair } from "../../../shared/shared.js";

const MOST = 100000;
const [number, steps] = readPair();
const divisors = [];

for (let divisor = 1; divisor * divisor <= number; divisor++) {
  if (number % divisor === 0) {
    divisors.push(divisor);

    if (divisor * divisor !== number) {
      divisors.push(number / divisor);
    }
  }
}

divisors.sort((a, b) => a - b);

const found = number > 1 && steps >= MOST ? new Array(MOST).fill(1) : [];
const known = new Map();
/** The numbers that are being unfolded: how many steps are left and which divisor goes next. */
const stack = [{ value: number, left: steps, next: 0 }];

while (stack.length > 0 && found.length < MOST) {
  const top = stack.at(-1);

  if (top.left === 0 || top.value === 1) {
    found.push(top.value);
    stack.pop();
    continue;
  }

  if (!known.has(top.value)) {
    known.set(
      top.value,
      divisors.filter((divisor) => top.value % divisor === 0),
    );
  }

  const own = known.get(top.value);

  if (top.next === own.length) {
    stack.pop();
    continue;
  }

  stack.push({ value: own[top.next], left: top.left - 1, next: 0 });
  top.next++;
}

console.log(found.join(" "));
