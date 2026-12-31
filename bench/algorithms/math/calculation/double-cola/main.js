import { readInt } from "../../../shared/shared.js";

const Friend = {
  Sheldon: "Sheldon",
  Leonard: "Leonard",
  Penny: "Penny",
  Rajesh: "Rajesh",
  Howard: "Howard",
};

const kQueue = [
  Friend.Sheldon,
  Friend.Leonard,
  Friend.Penny,
  Friend.Rajesh,
  Friend.Howard,
];

function drinks(can) {
  let left = can - 1;
  let copies = 1;

  while (left >= copies * kQueue.length) {
    left -= copies * kQueue.length;
    copies *= 2;
  }

  return kQueue[Math.trunc(left / copies)] ?? Friend.Sheldon;
}

console.log(drinks(readInt()));
