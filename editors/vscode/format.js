// Formatting of .tz files: Prettier reads them as TypeScript, whose syntax tz
// has. Prettier lies next to this file in `prettier`: install.ps1 copies
// third_party/prettier there. The extension (extension.js) and the test
// tests/cli/format.cmake both format through this file.
"use strict"
const prettier = require("./prettier/standalone.js")
const plugins = [require("./prettier/plugins/typescript.js"), require("./prettier/plugins/estree.js")]

// The text formatted as Prettier formats by default: semicolons, double
// quotes, lines up to 80 characters. Indented by `tabSize` spaces, or by tabs
// when `insertSpaces` is false; lines end as they end in the text. With
// `range` ({ start, end }, offsets in the text), only the statements it
// touches change. A Promise of the whole text; it rejects on a syntax error,
// with "(line:column)" at the end of the first line of its message.
// TypeScript has no `readonly` before a method (docs/ownership.md): Prettier
// reads it as a comment of the same length, so offsets stay as they are.
const kReadonlyMask = "/*@ro_*/"
const kReadonlyMethod =
  /\breadonly(?=[ \t]+(?:[A-Za-z_$][\w$]*|\[[^\]\r\n]*\])[ \t]*(?:<[^\r\n]*?>)?[ \t]*\()/g

function format(text, { tabSize = 2, insertSpaces = true, range } = {}) {
  const options = {
    parser: "typescript",
    plugins,
    tabWidth: tabSize,
    useTabs: !insertSpaces,
    endOfLine: "auto",
  }
  if (range) {
    options.rangeStart = range.start
    options.rangeEnd = range.end
  }
  const masked = text.replace(kReadonlyMethod, kReadonlyMask)
  return prettier.format(masked, options).then(unmask)
}

function unmask(text) {
  return text.replace(/\/\*@ro_\*\/([ \t]*)/g, "readonly ")
}

module.exports = { format }
