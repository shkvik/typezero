use shared::{read_int, read_words};

fn main() {
    let words = read_words();
    let seconds = read_int() as usize % 4;
    let place = |toy: &str| "v<^>".find(toy).unwrap();
    let (from, to) = (place(&words[0]), place(&words[1]));
    let is_right = (from + seconds) % 4 == to;
    let is_left = (from + 4 - seconds) % 4 == to;
    println!(
        "{}",
        if is_right == is_left {
            "undefined"
        } else if is_right {
            "cw"
        } else {
            "ccw"
        }
    );
}
