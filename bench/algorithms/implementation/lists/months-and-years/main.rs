use shared::{read_int, read_ints};

const YEAR: [i64; 12] = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];

fn main() {
    let count = read_int() as usize;
    let wanted = read_ints();
    let mut is_possible = false;

    for start in 0..12 {
        for leap in 0..5 {
            is_possible |= (0..count).all(|index| {
                let month = start + index;
                let extra = if month / 12 == leap && month % 12 == 1 { 1 } else { 0 };
                YEAR[month % 12] + extra == wanted[index]
            });
        }
    }

    println!("{}", if is_possible { "Yes" } else { "No" });
}
