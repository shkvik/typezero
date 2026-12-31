import { readText } from "../../../shared/shared.js";

const garland = readText();

function deadOf(color) {
  const place = garland.indexOf(color) % 4;
  let dead = 0;

  for (let bulb = place; bulb < garland.length; bulb += 4) {
    if (garland[bulb] === "!") {
      dead++;
    }
  }

  return dead;
}

console.log([..."RBYG"].map((color) => deadOf(color)).join(" "));
