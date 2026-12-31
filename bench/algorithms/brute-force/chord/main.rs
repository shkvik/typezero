use shared::read_words;

const NOTES: [&str; 12] = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "B", "H"];

fn has(places: &[usize], first: usize, second: usize) -> bool {
    places.iter().any(|place| {
        places.contains(&((place + first) % 12)) && places.contains(&((place + first + second) % 12))
    })
}

fn main() {
    let words = read_words();
    let places: Vec<usize> =
        words.iter().map(|word| NOTES.iter().position(|note| note == word).unwrap()).collect();
    let kind = if has(&places, 4, 3) {
        "major"
    } else if has(&places, 3, 4) {
        "minor"
    } else {
        "strange"
    };

    println!("{kind}");
}
