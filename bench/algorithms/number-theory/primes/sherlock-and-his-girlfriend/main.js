import { readInt } from "../../../shared/shared.js";

const count = readInt();
const colors = new Array(count + 2).fill(1);

for (let price = 2; price <= count + 1; price++) {
  if (colors[price] === 1) {
    for (let other = price * price; other <= count + 1; other += price) {
      colors[other] = 2;
    }
  }
}

console.log(count <= 2 ? 1 : 2);
console.log(colors.slice(2).join(" "));
