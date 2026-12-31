use shared::read_text;

fn main() {
    let letters = read_text();
    let mut last = 0;
    let mut jump = 0;

    for (letter, place) in letters.chars().zip(1..) {
        if "AEIOUY".contains(letter) {
            jump = jump.max(place - last);
            last = place;
        }
    }

    println!("{}", jump.max(letters.len() + 1 - last));
}
