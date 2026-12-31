import { readText } from "../../../shared/shared.js";

readText();

const canvas = [...readText()];
const wrong = canvas.some(
  (color, index) => color !== "?" && color === canvas[index + 1],
);
const free = canvas.some((color, index) => {
  const before = canvas[index - 1] ?? "?";
  const after = canvas[index + 1] ?? "?";

  return color === "?" && (before === after || before === "?" || after === "?");
});

console.log(!wrong && free ? "Yes" : "No");
