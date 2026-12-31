import { Table, readPair, readText } from "../../../shared/shared.js";

const kModulo = 1000000009;
const [length, count] = readPair();
const words = [];

for (let index = 0; index < count; index++) {
  words.push(readText());
}

const prefixes = [
  ...new Set(
    ["", ...words].flatMap((word) =>
      [...word, ""].map((_, size) => word.slice(0, size)),
    ),
  ),
];
const places = new Map(prefixes.map((prefix, index) => [prefix, index]));

function nodeOf(text) {
  for (let start = 0; start < text.length; start++) {
    const node = places.get(text.slice(start));

    if (node !== undefined) {
      return node;
    }
  }

  return 0;
}

const goals = prefixes.flatMap((prefix) =>
  [..."ACGT"].map((letter) => nodeOf(`${prefix}${letter}`)),
);
const covers = prefixes.map((prefix) =>
  Math.max(
    0,
    ...words.filter((word) => prefix.endsWith(word)).map((word) => word.length),
  ),
);

function main() {
  let ways = new Table(prefixes.length, 11, 0);

  ways.set(0, 0, 1);

  for (let place = 0; place < length; place++) {
    const next = new Table(prefixes.length, 11, 0);

    for (let node = 0; node < prefixes.length; node++) {
      for (let open = 0; open <= 10; open++) {
        const now = ways.get(node, open) % kModulo;

        if (now === 0) {
          continue;
        }

        for (let letter = 0; letter < 4; letter++) {
          const goal = goals[node * 4 + letter];

          if (covers[goal] > open) {
            next.add(goal, 0, now);
          } else if (open < 10) {
            next.add(goal, open + 1, now);
          }
        }
      }
    }

    ways = next;
  }

  let total = 0;

  for (let node = 0; node < prefixes.length; node++) {
    total = (total + ways.get(node, 0)) % kModulo;
  }

  console.log(total);
}

main();
