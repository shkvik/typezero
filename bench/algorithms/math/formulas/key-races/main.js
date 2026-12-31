import { readInts } from "../../../shared/shared.js";

const [text = 0, v1 = 0, v2 = 0, t1 = 0, t2 = 0] = readInts();
const first = text * v1 + 2 * t1;
const second = text * v2 + 2 * t2;

if (first === second) {
  console.log("Friendship");
} else {
  console.log(first < second ? "First" : "Second");
}
