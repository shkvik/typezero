import { readInt, readPair } from "../../../shared/shared.js";

const size = readInt();
const points = [];

for (let index = 0; index <= 4 * size; index++) {
  const [x, y] = readPair();

  points.push({ x, y });
}

function isAlone(own) {
  const others = points.filter((_, index) => index !== own);
  const left = Math.min(100, ...others.map(({ x }) => x));
  const right = Math.max(0, ...others.map(({ x }) => x));
  const low = Math.min(100, ...others.map(({ y }) => y));
  const high = Math.max(0, ...others.map(({ y }) => y));

  return (
    right - left === high - low &&
    others.every(
      ({ x, y }) => x === left || x === right || y === low || y === high,
    )
  );
}

const alone = points.find((_, index) => isAlone(index));

console.log(`${alone?.x ?? 0} ${alone?.y ?? 0}`);
