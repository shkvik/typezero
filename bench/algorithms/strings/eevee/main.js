import { readText } from "../../shared/shared.js";

const kinds = [
  "vaporeon",
  "jolteon",
  "flareon",
  "espeon",
  "umbreon",
  "leafeon",
  "glaceon",
  "sylveon",
];

readText();

const pattern = [...readText()];
const found = kinds.find((kind) => {
  const same = pattern.every(
    (letter, index) => letter === "." || letter === kind[index],
  );

  return kind.length === pattern.length && same;
});

console.log(found ?? "");
