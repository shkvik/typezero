import { readPair } from "../../shared/shared.js";

const [startX, startY] = readPair();
const [turnX, turnY] = readPair();
const [endX, endY] = readPair();
const cross =
  (turnX - startX) * (endY - turnY) - (turnY - startY) * (endX - turnX);

if (cross === 0) {
  console.log("TOWARDS");
} else {
  console.log(cross > 0 ? "LEFT" : "RIGHT");
}
