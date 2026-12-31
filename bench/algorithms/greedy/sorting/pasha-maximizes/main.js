import { readWords } from "../../../shared/shared.js";

function largest(text, moves) {
  const digits = [...text];
  let left = moves;

  for (let place = 0; place < digits.length && left > 0; place++) {
    const reach = digits.slice(place, place + left + 1);
    const best =
      [...reach].sort((first, second) => first - second).at(-1) ?? "";
    const offset = reach.indexOf(best);

    digits.splice(place + offset, 1);
    digits.splice(place, 0, best);
    left -= offset;
  }

  return digits.join("");
}

const [text = "", moves = "0"] = readWords();

console.log(largest(text, Number(moves)));
