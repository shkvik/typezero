import { readText } from "../../shared/shared.js";

const cells = readText();
const orders = ["ABC", "ACB", "BAC", "BCA", "CAB", "CBA"];

console.log(orders.some((order) => cells.includes(order)) ? "Yes" : "No");
