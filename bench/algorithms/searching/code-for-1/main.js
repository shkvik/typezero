import { readTriple } from "../../shared/shared.js";

const [number, from, to] = readTriple();
function ones(value, start, length) {
  if (value === 0 || length <= 0 || start > to || start + length - 1 < from) {
    return 0;
  }

  if (length === 1) {
    return value;
  }

  const half = Math.trunc(length / 2);
  const middle = start + half;
  const own = middle >= from && middle <= to ? value % 2 : 0;

  return (
    ones(Math.trunc(value / 2), start, half) +
    own +
    ones(Math.trunc(value / 2), middle + 1, half)
  );
}

function main() {
  let whole = 1;

  while (whole <= number) {
    whole *= 2;
  }

  console.log(ones(number, 1, whole - 1));
}

main();
