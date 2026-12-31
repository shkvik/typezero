import { readInts } from "../../../shared/shared.js";

const [people = 1, planes = 1, sheet = 1, pack = 1] = readInts();

if (sheet > 0 && pack > 0) {
  const sheets = Math.trunc((planes + sheet - 1) / sheet) * people;

  console.log(Math.trunc((sheets + pack - 1) / pack));
}
