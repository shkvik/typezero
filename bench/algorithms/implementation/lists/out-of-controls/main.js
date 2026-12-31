import { Table, readInt, readInts } from "../../../shared/shared.js";

const size = readInt();
const lengths = new Table(size, size, 0);

for (let row = 0; row < size; row++) {
  for (const [column, length] of readInts().entries()) {
    lengths.set(row, column, length);
  }
}

function main() {
  let longest = 0;

  for (let middle = 0; middle < size; middle++) {
    for (let from = 0; from < size; from++) {
      for (let to = 0; to < size; to++) {
        const through = lengths.get(from, middle) + lengths.get(middle, to);

        lengths.set(from, to, Math.min(lengths.get(from, to), through));
      }
    }
  }

  for (let from = 0; from < size; from++) {
    for (let to = 0; to < size; to++) {
      longest = Math.max(longest, lengths.get(from, to));
    }
  }

  console.log(longest);
}

main();
