import { readBigInts } from "../../shared/shared.js";

function bezout(a, b) {
  if (b === 0n) {
    return [a, 1n, 0n];
  }

  const [divisor, x, y] = bezout(b, a % b);

  return [divisor, y, x - (a / b) * y];
}

function pocket(n, m, x, y) {
  const [divisor, inverse] = bezout(n, m);

  if (divisor <= 0n || (x - y) % divisor !== 0n) {
    return undefined;
  }

  const cycle = m / divisor;

  if (cycle <= 0n) {
    return undefined;
  }

  const unit = ((inverse % cycle) + cycle) % cycle;
  const shift = ((((x - y) / divisor) % cycle) + cycle) % cycle;
  let turns = (unit * shift) % cycle;

  if (turns * n <= x) {
    turns += cycle;
  }

  if (m <= 0n) {
    return undefined;
  }

  const sides = (turns * n - x + y) / m;

  return [turns % 2n === 1n ? n : 0n, sides % 2n === 1n ? m : 0n];
}

const [n = 1n, m = 1n, x = 0n, y = 0n, dx = 0n, dy = 0n] = readBigInts();

if (dx === 0n) {
  console.log(String(x === 0n || x === n ? `${x} ${dy > 0n ? m : 0n}` : "-1"));
} else if (dy === 0n) {
  console.log(String(y === 0n || y === m ? `${dx > 0n ? n : 0n} ${y}` : "-1"));
} else {
  const place = pocket(n, m, dx > 0n ? x : n - x, dy > 0n ? y : m - y);

  if (place === undefined) {
    console.log("-1");
  } else {
    const endX = dx > 0n ? place[0n] : n - place[0n];
    const endY = dy > 0n ? place[1n] : m - place[1n];

    console.log(`${endX} ${endY}`);
  }
}
