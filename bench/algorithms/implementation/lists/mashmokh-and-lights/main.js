import { readInts, readPair } from "../../../shared/shared.js";

const [lights] = readPair();
const buttons = readInts();
const turned = [];

for (let light = 1; light <= lights; light++) {
  turned.push(buttons.find((button) => button <= light) ?? 0);
}

console.log(turned.join(" "));
