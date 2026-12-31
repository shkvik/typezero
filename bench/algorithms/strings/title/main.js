import { readInt, readText } from "../../shared/shared.js";

const count = readInt();
const letters = [...readText()];
const allowed = [..."abcdefghijklmnopqrstuvwxyz"].slice(0, Math.max(0, count));

function title() {
  const last = letters.length - 1;
  const half = letters.map((letter, index) => {
    const other = letters[last - index] ?? "?";

    return letter === "?" ? other : letter;
  });

  if (half.some((letter, index) => letter !== half[last - index])) {
    return "IMPOSSIBLE";
  }

  const missing = allowed.filter((letter) => !half.includes(letter));

  for (let place = Math.trunc(last / 2); place >= 0; place--) {
    if (half[place] === "?") {
      const letter = missing.pop() ?? "a";

      if (place < half.length) {
        half[place] = letter;
      }

      const other = last - place;

      if (other >= 0 && other < half.length) {
        half[other] = letter;
      }
    }
  }

  return missing.length > 0 ? "IMPOSSIBLE" : half.join("");
}

console.log(title());
