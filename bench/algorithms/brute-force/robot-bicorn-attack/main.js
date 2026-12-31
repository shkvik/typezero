import { readText } from "../../shared/shared.js";

const text = readText();
const kMost = 1_000_000;

function points(part) {
  if (
    part === "" ||
    part.length > 7 ||
    (part.length > 1 && part.startsWith("0"))
  ) {
    return -1;
  }

  const value = Number(part);

  return value <= kMost ? value : -1;
}

function main() {
  let most = -1;

  for (let first = 1; first < text.length; first++) {
    for (let second = first + 1; second < text.length; second++) {
      const parts = [
        text.slice(0, first),
        text.slice(first, second),
        text.slice(second),
      ];
      const rounds = parts.map((part) => points(part));

      if (rounds.every((round) => round >= 0)) {
        most = Math.max(
          most,
          rounds.reduce((sum, round) => sum + round, 0),
        );
      }
    }
  }

  console.log(most);
}

main();
