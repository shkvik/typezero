import { readPair } from "../../shared/shared.js";

const [count, chosen] = readPair();

if (count === 1) {
  console.log(1);
} else {
  console.log(chosen - 1 >= count - chosen ? chosen - 1 : chosen + 1);
}
