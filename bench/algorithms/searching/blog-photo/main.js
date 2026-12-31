import { readPair } from "../../shared/shared.js";

function best(height, width) {
  const found = [];

  for (let side = 1; side <= Math.max(height, width); side *= 2) {
    const other = (limit) => Math.min(limit, Math.trunc((side * 5) / 4));
    const isWide = (length) => length * 5 >= side * 4;

    if (side <= height && isWide(other(width))) {
      found.push({ height: side, width: other(width) });
    }
    if (side <= width && isWide(other(height))) {
      found.push({ height: other(height), width: side });
    }
  }

  found.sort((first, second) => {
    const areas = second.height * second.width - first.height * first.width;

    return areas === 0 ? second.height - first.height : areas;
  });

  return found[0] ?? { height: 0, width: 0 };
}

const [height, width] = readPair();
const area = best(height, width);

console.log(area.height, area.width);
