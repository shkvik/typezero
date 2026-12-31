use shared::read_text;

const KINDS: [&str; 8] =
    ["vaporeon", "jolteon", "flareon", "espeon", "umbreon", "leafeon", "glaceon", "sylveon"];

fn main() {
    read_text();
    let pattern = read_text();
    let fits = |kind: &&&str| {
        kind.len() == pattern.len()
            && pattern.chars().zip(kind.chars()).all(|(letter, own)| letter == '.' || letter == own)
    };

    println!("{}", KINDS.iter().find(fits).unwrap());
}
