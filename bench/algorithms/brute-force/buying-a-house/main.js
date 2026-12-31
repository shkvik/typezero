import { readInts, readTriple } from "../../shared/shared.js";

const [, girl, money] = readTriple();
const distances = readInts()
  .map((price, house) => ({ price, distance: Math.abs(house + 1 - girl) }))
  .filter((house) => house.price > 0 && house.price <= money)
  .map((house) => house.distance * 10);

console.log(Math.min(10000, ...distances));
