import { readText } from "../../shared/shared.js";

const gems = [...readText()];
const kTurns = [
  [2, 3, 1, 0, 4, 5],
  [0, 1, 4, 5, 3, 2],
];
const orders = new Set();

function arrange(text, rest) {
  if (rest.length === 0) {
    orders.add(text);

    return;
  }

  for (const [index, gem] of rest.entries()) {
    if (rest.indexOf(gem) === index) {
      arrange(
        `${text}${gem}`,
        rest.filter((_, other) => other !== index),
      );
    }
  }
}

arrange("", gems);

const visited = new Set();

function main() {
  let ways = 0;

  for (const order of orders) {
    if (visited.has(order)) {
      continue;
    }

    const queue = [order];

    ways++;
    visited.add(order);

    for (let head = 0; head < queue.length; head++) {
      const text = queue[head] ?? "";

      for (const turn of kTurns) {
        const turned = turn.map((place) => text.at(place) ?? "").join("");

        if (!visited.has(turned)) {
          visited.add(turned);
          queue.push(turned);
        }
      }
    }
  }

  console.log(ways);
}

main();
