import { readTriple } from "../../../shared/shared.js";

const [count, wave, time] = readTriple();

if (time <= wave) {
  console.log(time);
} else if (time <= count) {
  console.log(wave);
} else {
  console.log(count + wave - time);
}
