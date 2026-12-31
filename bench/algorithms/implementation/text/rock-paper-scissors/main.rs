use shared::read_text;

fn beats(one: &str, other: &str) -> bool {
    matches!((one, other), ("rock", "scissors") | ("scissors", "paper") | ("paper", "rock"))
}

fn main() {
    let gestures = [read_text(), read_text(), read_text()];
    let winner =
        (0..3).find(|own| (0..3).all(|other| other == *own || beats(&gestures[*own], &gestures[other])));
    println!("{}", winner.map_or("?", |own| ["F", "M", "S"][own]));
}
