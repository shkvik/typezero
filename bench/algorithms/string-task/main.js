function processString(text) {
  let result = "";

  for (const letter of text.toLowerCase()) {
    if (!"aoyeui".includes(letter)) {
      result += `.${letter}`;
    }
  }

  return result;
}
