function colorString(text) {
  let colors = "";
  let lastFirst = "a";
  let lastSecond = "a";

  for (const letter of text) {
    if (letter >= lastFirst) {
      lastFirst = letter;
      colors += "0";
    } else if (letter >= lastSecond) {
      lastSecond = letter;
      colors += "1";
    } else {
      return "";
    }
  }

  return colors;
}
