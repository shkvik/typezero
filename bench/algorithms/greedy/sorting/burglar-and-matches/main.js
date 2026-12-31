import { readPair } from "../../../shared/shared.js";

const [room, count] = readPair();
const containers = [];

for (let index = 0; index < count; index++) {
  const [boxes, matches] = readPair();

  containers.push({ boxes, matches });
}

function mostMatches() {
  let left = room;

  return containers
    .toSorted((first, second) => second.matches - first.matches)
    .reduce((sum, container) => {
      const taken = Math.min(left, container.boxes);

      left -= taken;

      return sum + taken * container.matches;
    }, 0);
}

console.log(mostMatches());
