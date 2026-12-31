import { readInts, readPair } from "../../../shared/shared.js";

function costOf(requests, capacity) {
  const shelf = new Set();
  let cost = 0;

  requests.forEach((book, day) => {
    if (shelf.has(book)) {
      return;
    }

    if (shelf.size === capacity) {
      const nextUse = (other) => {
        const next = requests.slice(day).indexOf(other);

        return next === -1 ? requests.length : next;
      };
      const [farthest] = [...shelf].sort(
        (first, second) => nextUse(second) - nextUse(first),
      );

      if (farthest !== undefined) {
        shelf.delete(farthest);
      }
    }

    shelf.add(book);
    cost++;
  });

  return cost;
}

const [, capacity] = readPair();

console.log(costOf(readInts(), capacity));
