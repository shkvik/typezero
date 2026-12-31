import { readTriple } from "../../../shared/shared.js";

const kModulo = 998244353;
const [chips, points, cost] = readTriple();

function fibonacci(most) {
  const numbers = [1, 1];

  while ((numbers.at(-1) ?? 0) <= most) {
    numbers.push((numbers.at(-1) ?? 0) + (numbers.at(-2) ?? 0));
  }

  return numbers;
}

const numbers = fibonacci(55 * chips);
const heaviest = numbers[points - 1];
const width = heaviest * chips + 1;
const cells = new Array(points * width).fill(0);

for (let point = 0; point < points; point++) {
  cells[point * width] = 1;
}

function advance(point, most) {
  const own = point * width;
  const step = numbers[point];

  for (let sum = most; sum >= 0; sum--) {
    const before = point > 0 ? cells[own - width + sum] : 0;
    const moved = sum >= step ? cells[own + sum - step] : 0;
    const total = before + moved;

    cells[own + sum] = total >= kModulo ? total - kModulo : total;
  }
}

for (let taken = 1; taken <= chips; taken++) {
  for (let point = 0; point < points; point++) {
    advance(point, heaviest * taken);
  }
}

function least(sum) {
  let rest = sum;
  let count = 0;

  for (let index = numbers.length - 1; index >= 1; index--) {
    if (numbers[index] <= rest) {
      rest -= numbers[index];
      count++;
    }
  }

  return count;
}

function main() {
  let total = 0;

  for (const [sum, ways] of cells.slice((points - 1) * width).entries()) {
    if (ways > 0 && least(sum) === cost) {
      total = (total + ways) % kModulo;
    }
  }

  console.log(total);
}

main();
