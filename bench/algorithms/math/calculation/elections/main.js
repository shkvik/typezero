import { readInt, readInts } from "../../../shared/shared.js";

const students = readInt();
const votes = readInts();
const total = votes.reduce((sum, vote) => sum + vote, 0);

if (students > 0) {
  console.log(Math.max(...votes, Math.trunc((2 * total) / students) + 1));
}
