import { readPair } from "../../../shared/shared.js";

const [students, ratio] = readPair();
const diplomas = Math.trunc(
  Math.trunc(students / 2) / (Math.max(0, ratio) + 1),
);
const certificates = diplomas * ratio;

console.log(
  `${diplomas} ${certificates} ${students - diplomas - certificates}`,
);
