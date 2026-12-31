use shared::read_text;

const KINDS: [(&str, &str); 4] =
    [("byte", "127"), ("short", "32767"), ("int", "2147483647"), ("long", "9223372036854775807")];

fn main() {
    let number = read_text();
    let fits = |(_, most): &&(&str, &str)| (number.len(), number.as_str()) <= (most.len(), *most);
    println!("{}", KINDS.iter().find(fits).map_or("BigInteger", |(name, _)| *name));
}
