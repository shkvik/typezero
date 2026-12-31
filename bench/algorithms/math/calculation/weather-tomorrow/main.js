import { readInt, readInts } from "../../../shared/shared.js";

readInt();

const days = readInts();
const step = days[1] - days[0];
const isEven = days.every(
  (day, index) => index === 0 || day - days[index - 1] === step,
);

console.log(days[days.length - 1] + (isEven ? step : 0));
