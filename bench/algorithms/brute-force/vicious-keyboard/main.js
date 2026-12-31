import { readText } from "../../shared/shared.js";

const letters = [...readText()];
const count = (list) => list.join("").split("VK").length - 1;

function main() {
  let best = count(letters);

  for (const [index, letter] of letters.entries()) {
    const changed = letters.map((other, place) =>
      place === index ? (letter === "V" ? "K" : "V") : other,
    );

    best = Math.max(best, count(changed));
  }

  console.log(best);
}

main();
