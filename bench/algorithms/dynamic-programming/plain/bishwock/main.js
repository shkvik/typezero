import { readText } from "../../../shared/shared.js";

const top = [...readText()];
const bottom = [...readText()];

function main() {
  let isTopFree = false;
  let isBottomFree = false;
  let count = 0;

  for (const [index, cell] of top.entries()) {
    const isTop = cell === "0";
    const isBottom = bottom[index] === "0";
    const before = (isTopFree ? 1 : 0) + (isBottomFree ? 1 : 0);
    const now = (isTop ? 1 : 0) + (isBottom ? 1 : 0);

    if (before + now >= 3) {
      count++;
      isTopFree = before === 2 && now === 2 ? true : false;
      isBottomFree = false;
    } else {
      isTopFree = isTop;
      isBottomFree = isBottom;
    }
  }

  console.log(count);
}

main();
