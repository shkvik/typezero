import { readText } from "../../../shared/shared.js";

const first = readText();
const second = readText();

function largest() {
  const digits = [...first].sort((first, second) => first - second);

  digits.reverse();

  if (first.length < second.length) {
    return digits.join("");
  }

  let left = digits;
  let answer = "";

  while (left.length > 0) {
    let taken = left.length - 1;

    for (let index = left.length - 1; index >= 0; index--) {
      const rest = left.filter((_, other) => other !== index);

      rest.reverse();

      const least = `${answer}${left[index] ?? ""}${rest.join("")}`;

      if (least <= second) {
        taken = index;
      }
    }

    answer += left[taken] ?? "";
    left = left.filter((_, other) => other !== taken);
  }

  return answer;
}

console.log(largest());
