use shared::{read_int, read_pair};

fn main() {
    for _ in 0..read_int() {
        let (vertices, extra) = read_pair();
        let pairs =
            (1..=vertices).flat_map(|first| (first + 1..=vertices).map(move |second| (first, second)));
        for (first, second) in pairs.take((2 * vertices + extra) as usize) {
            println!("{first} {second}");
        }
    }
}
