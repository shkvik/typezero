import { readText } from "../../../shared/shared.js";

const necklace = readText();
const pearls = [...necklace].filter((part) => part === "o").length;
const links = necklace.length - pearls;

console.log(pearls === 0 || links % pearls === 0 ? "YES" : "NO");
