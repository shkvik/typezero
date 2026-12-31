import { Table, multiply, readPair, readText } from "../../../shared/shared.js";

const kModulo = 1000000007;
const [size, last] = readPair();
const text = readText();

function single(digit) {
  const counts = new Table(size, size, 0);

  for (let place = 0; place < size; place++) {
    counts.set(place, place, text.at(place) === digit ? 1 : 0);
  }

  return counts;
}

function joined(left, right, leftWays, rightWays) {
  const counts = new Table(size, size, 0);

  for (let from = 0; from < size; from++) {
    for (let to = from; to < size; to++) {
      const after = to === size - 1 ? rightWays : 1;
      const before = from === 0 ? leftWays : 1;
      let sum =
        (multiply(left.get(from, to), after, kModulo) +
          multiply(right.get(from, to), before, kModulo)) %
        kModulo;

      for (let middle = from; middle < to; middle++) {
        sum += multiply(
          left.get(from, middle),
          right.get(middle + 1, to),
          kModulo,
        );
      }

      counts.set(from, to, sum % kModulo);
    }
  }

  return counts;
}

function main() {
  let before = single("0");
  let now = single("1");
  let beforeWays = 2;
  let nowWays = 2;

  for (let index = 2; index <= last; index++) {
    const next = joined(now, before, nowWays, beforeWays);
    const ways = multiply(nowWays, beforeWays, kModulo);

    before = now;
    now = next;
    beforeWays = nowWays;
    nowWays = ways;
  }

  console.log((last === 0 ? before : now).get(0, size - 1));
}

main();
