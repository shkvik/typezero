import { readTriple } from "../../shared/shared.js";

const [hobbits, pillows, bed] = readTriple();

function side(count, most) {
  if (most > count) {
    return Math.trunc((count * (2 * most - count - 1)) / 2);
  }

  return Math.trunc((most * (most - 1)) / 2) + count - most + 1;
}

function main() {
  let low = 1;
  let high = pillows + 1;

  while (high - low > 1) {
    const middle = Math.trunc((low + high) / 2);
    const needed = middle + side(bed - 1, middle) + side(hobbits - bed, middle);

    if (needed <= pillows) {
      low = middle;
    } else {
      high = middle;
    }
  }

  console.log(low);
}

main();
