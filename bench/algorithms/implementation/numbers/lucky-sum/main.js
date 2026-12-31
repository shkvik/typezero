import { minBig, readBigPair } from "../../../shared/shared.js";

const [from, to] = readBigPair();
const lucky = [];

function build(value, digits) {
  if (digits > 0n) {
    lucky.push(value);
  }

  if (digits < 10n) {
    build(value * 10n + 4n, digits + 1n);
    build(value * 10n + 7n, digits + 1n);
  }
}

build(0n, 0n);
lucky.sort((a, b) => Number(a - b));

function main() {
  let answer = 0n;
  let place = from;

  for (const number of lucky) {
    const last = minBig(number, to);

    if (last >= place) {
      answer += number * (last - place + 1n);
      place = last + 1n;
    }
  }

  console.log(String(answer));
}

main();
