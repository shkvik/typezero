import { readPair, readText } from "../../shared/shared.js";

const [length, wanted] = readPair();
const seen = new Set([readText()]);
const queue = [...seen];

function main() {
  let cost = 0;

  for (let head = 0; head < queue.length && head < wanted; head++) {
    const text = queue[head] ?? "";

    cost += length - text.length;

    for (let place = 0; place < text.length; place++) {
      const shorter = `${text.slice(0, place)}${text.slice(place + 1)}`;

      if (!seen.has(shorter)) {
        seen.add(shorter);
        queue.push(shorter);
      }
    }
  }

  console.log(queue.length >= wanted ? cost : -1);
}

main();
