import { readText } from "../../shared/shared.js";

readText();

const cards = readText();
const colors = ["B", "G", "R"];
const counts = colors.map((color) => cards.split(color).length - 1);
const different = counts.filter((count) => count > 0).length;
const most = Math.max(0, ...counts);

function possible(count) {
  if (different === 1) {
    return count > 0;
  }

  if (different === 3) {
    return true;
  }

  if (cards.length === 2) {
    return count === 0;
  }

  return most < cards.length - 1 || count < 2;
}

console.log(colors.filter((_, index) => possible(counts[index])).join(""));
