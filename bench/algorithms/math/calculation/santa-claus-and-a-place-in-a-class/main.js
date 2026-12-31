import { readTriple } from "../../../shared/shared.js";

const [, desks, number] = readTriple();

if (desks > 0) {
  const place = number - 1;
  const lane = Math.trunc(place / (2 * desks)) + 1;
  const desk = Math.trunc((place % (2 * desks)) / 2) + 1;

  console.log(`${lane} ${desk} ${place % 2 === 0 ? "L" : "R"}`);
}
