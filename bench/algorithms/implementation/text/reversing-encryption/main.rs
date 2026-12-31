use shared::{read_int, read_text};

fn main() {
    let length = read_int() as usize;
    let mut letters: Vec<char> = read_text().chars().collect();

    for size in 1..=length {
        if length % size == 0 {
            letters[..size].reverse();
        }
    }

    println!("{}", letters.iter().collect::<String>());
}
