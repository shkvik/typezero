use shared::read_int;

fn main() {
    let sum = read_int();

    match (0..=sum / 4).find(|fours| (sum - fours * 4) % 7 == 0) {
        Some(fours) => {
            println!("{}{}", "4".repeat(fours as usize), "7".repeat(((sum - fours * 4) / 7) as usize))
        }

        None => println!("-1"),
    }
}
