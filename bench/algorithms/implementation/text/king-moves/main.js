import { readText } from "../../../shared/shared.js";

const [column = "a", row = "1"] = readText();
const side = (place, edges) => (edges.includes(place) ? 2 : 3);

console.log(side(column, "ah") * side(row, "18") - 1);
