import { readText } from "../../../shared/shared.js";

const heavier = [0, 0, 0];

for (let weighing = 0; weighing < 3; weighing++) {
  const result = readText();
  const winner = result.at(1) === ">" ? result.slice(0, 1) : result.slice(2);

  heavier["ABC".indexOf(winner)] += 1;
}

const order = [0, 1, 2].map((wins) =>
  heavier.includes(wins) ? ("ABC".at(heavier.indexOf(wins)) ?? "") : "",
);
const isFine = order.every((coin) => coin !== "");

console.log(isFine ? order.join("") : "Impossible");
