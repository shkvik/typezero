import { power, readPair } from "../../../shared/shared.js";

const [aliens, modulo] = readPair();

if (modulo > 0) {
  console.log((power(3, aliens, modulo) + modulo - 1) % modulo);
}
