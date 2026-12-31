import { readInts, readPair } from "../../shared/shared.js";

readPair();

function couples() {
  const numbers = readInts();
  const list = [];

  for (let index = 0; index + 1 < numbers.length; index += 2) {
    list.push([numbers[index], numbers[index + 1]]);
  }

  return list;
}

function shared(one, other) {
  const same = one.filter((number) => other.includes(number));

  return same.length === 1 ? same : [];
}

const first = couples();
const second = couples();
const seen = (own, others) =>
  new Set(others.flatMap((other) => shared(own, other)));
const known = new Set(first.flatMap((own) => [...seen(own, second)]));

if (known.size === 1) {
  console.log([...known].join(""));
} else {
  const isClear =
    first.every((own) => seen(own, second).size <= 1) &&
    second.every((own) => seen(own, first).size <= 1);

  console.log(isClear ? 0 : -1);
}
