import { readInt } from "../../../shared/shared.js";

const most = readInt();

function product(value) {
  let result = 1;

  for (let rest = value; rest > 0; rest = Math.trunc(rest / 10)) {
    result *= rest % 10;
  }

  return result;
}

function main() {
  let best = product(most);

  for (let unit = 10; unit <= most * 10; unit *= 10) {
    const other = Math.trunc(most / unit) * unit - 1;

    if (other > 0) {
      best = Math.max(best, product(other));
    }
  }

  console.log(best);
}

main();
