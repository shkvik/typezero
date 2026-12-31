use shared::{read_int, read_text};

fn main() {
    let letters = read_text().into_bytes();
    let length = letters.len() + read_int() as usize;
    let is_repeat = |start: usize, half: usize| {
        (start..start + half).all(|place| match letters.get(place + half) {
            Some(other) => letters[place] == *other,
            None => true,
        })
    };

    let mut best = 0;

    for start in 0..length {
        for half in 1..=(length - start) / 2 {
            if is_repeat(start, half) {
                best = best.max(2 * half);
            }
        }
    }

    println!("{best}");
}
