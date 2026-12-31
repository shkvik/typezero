import { readInt, readWords } from "../../../shared/shared.js";

const [start = "", end = ""] = readWords();
const seconds = readInt() % 4;
const kTurns = "v<^>";
const from = kTurns.indexOf(start);
const isRight = kTurns.at((from + seconds) % 4) === end;
const isLeft = kTurns.at((from + 4 - seconds) % 4) === end;

if (isRight === isLeft) {
  console.log("undefined");
} else {
  console.log(isRight ? "cw" : "ccw");
}
