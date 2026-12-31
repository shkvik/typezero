import { readInt } from "../../shared/shared.js";

function transformed(size) {
  const result = [];
  let left = size;
  let step = 1;

  while (left > 3) {
    const odd = Math.trunc((left + 1) / 2);

    result.push(...new Array(1000000).fill(step).slice(0, odd));
    left -= odd;
    step *= 2;
  }

  if (left === 3) {
    result.push(step, step, 3 * step);
  } else {
    for (let index = 1; index <= left; index++) {
      result.push(index * step);
    }
  }

  return result;
}

console.log(transformed(readInt()).join(" "));
