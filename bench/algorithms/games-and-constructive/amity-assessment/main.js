import { readText } from "../../shared/shared.js";

function circle() {
  const top = readText();
  const bottom = [...readText()].reverse().join("");

  return [...`${top}${bottom}`].filter((tile) => tile !== "X").join("");
}

const first = circle();
const second = circle();

console.log(`${first}${first}`.includes(second) ? "YES" : "NO");
