import { multiply, power, readTriple } from "../../../shared/shared.js";

const kModulo = 1000000009;

function smallestScore(questions, right, row) {
  const wrong = questions - right;
  const doubled =
    row === 0 ? 0 : Math.max(0, Math.trunc(questions / row) - wrong);
  const start =
    multiply(row, power(2, doubled + 1, kModulo) - 2, kModulo) % kModulo;

  return (
    (start + (right - multiply(doubled, row, kModulo)) + kModulo) % kModulo
  );
}

const [questions, right, row] = readTriple();

console.log(smallestScore(questions, right, row));
