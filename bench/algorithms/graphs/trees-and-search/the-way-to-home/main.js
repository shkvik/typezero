import { readPair, readText } from "../../../shared/shared.js";

const [, jump] = readPair();
const lilies = readText();
const steps = [0];

for (let place = 1; place < lilies.length; place++) {
  let best = 1000;

  for (let back = 1; back <= Math.min(jump, place); back++) {
    best = Math.min(best, steps[place - back] + 1);
  }

  steps.push(lilies.at(place) === "1" ? best : 1000);
}

const last = steps[steps.length - 1];

console.log(last >= 1000 ? -1 : last);
