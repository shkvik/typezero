import { readInts } from "../../../shared/shared.js";

const sticks = readInts();
const legs = sticks.find(
  (length) => sticks.filter((other) => other === length).length >= 4,
);

if (legs === undefined) {
  console.log("Alien");
} else {
  const [first, second] = sticks.filter((length) => length !== legs);
  const isSame = sticks.every((length) => length === legs);

  console.log(isSame || first === second ? "Elephant" : "Bear");
}
