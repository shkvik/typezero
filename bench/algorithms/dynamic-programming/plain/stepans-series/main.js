import { readPair, readText } from "../../../shared/shared.js";

const [, wanted] = readPair();
const text = readText();

function longest(marks) {
  return Math.max(0, ...marks.split("Y").map((part) => part.length));
}

function canBe() {
  for (let start = 0; start + wanted <= text.length; start++) {
    const middle = text.slice(start, start + wanted);

    if (middle.includes("Y")) {
      continue;
    }

    const before = text.slice(0, start).replaceAll("?", "Y");
    const after = text.slice(start + wanted).replaceAll("?", "Y");
    const marks = `${before}${"N".repeat(Math.max(0, wanted))}${after}`;

    if (longest(marks) === wanted) {
      return true;
    }
  }

  return false;
}

console.log(canBe() ? "YES" : "NO");
