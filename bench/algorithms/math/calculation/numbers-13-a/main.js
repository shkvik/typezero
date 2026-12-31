import { readInt } from "../../../shared/shared.js";

const number = readInt();
function common(a, b) {
  return b === 0 ? a : common(b, a % b);
}

function main() {
  let sum = 0;

  for (let base = 2; base < number; base++) {
    for (let rest = number; rest > 0; rest = Math.trunc(rest / base)) {
      sum += rest % base;
    }
  }

  const shared = Math.max(1, common(sum, number - 2));

  console.log(
    `${Math.trunc(sum / shared)}/${Math.trunc((number - 2) / shared)}`,
  );
}

main();
