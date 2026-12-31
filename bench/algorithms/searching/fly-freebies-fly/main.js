import { readInt, readInts } from "../../shared/shared.js";

readInt();

const times = readInts();
const span = readInt();
const counts = times.map(
  (start) =>
    times.filter((time) => time >= start && time <= start + span).length,
);

console.log(Math.max(0, ...counts));
