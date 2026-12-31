import { readText, readTriple } from "../../../shared/shared.js";

const [friends, items, threshold] = readTriple();
const likes = new Array(items).fill(0);

for (let friend = 0; friend < friends; friend++) {
  for (const [index, letter] of [...readText()].entries()) {
    likes[index] += letter === "Y" ? 1 : 0;
  }
}

console.log(likes.filter((count) => count >= threshold).length);
