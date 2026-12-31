import { readInts } from "../../../shared/shared.js";

const [sections = 1, nuts = 0, dividers = 0, room = 1] = readInts();

function main() {
  let left = nuts;
  let spare = dividers;
  let boxes = 0;

  while (left > 0) {
    const used = Math.min(sections - 1, spare);

    spare -= used;
    left -= (used + 1) * room;
    boxes++;
  }

  console.log(boxes);
}

main();
