import { readInts } from "../../../shared/shared.js";

const [pieces = 0, washers = 1, dryers = 1, folders = 1, ...times] = readInts();
const [wash = 0, dry = 0, fold = 0] = times;
const starts = [];

for (let index = 0; index < pieces; index++) {
  const after = (machines, time) =>
    index >= machines ? starts[index - machines] + time : 0;

  starts.push(
    Math.max(after(washers, wash), after(dryers, dry), after(folders, fold)),
  );
}

console.log(starts[pieces - 1] + wash + dry + fold);
