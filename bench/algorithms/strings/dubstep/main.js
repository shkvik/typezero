import { readText } from "../../shared/shared.js";

console.log(
  readText()
    .split("WUB")
    .filter((word) => word !== "")
    .join(" "),
);
