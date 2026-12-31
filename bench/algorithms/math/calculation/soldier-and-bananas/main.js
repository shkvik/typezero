import { readTriple } from "../../../shared/shared.js";

const [price, money, bananas] = readTriple();
const cost = Math.trunc((price * bananas * (bananas + 1)) / 2);

console.log(Math.max(0, cost - money));
