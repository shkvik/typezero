use shared::{read_int, read_ints};

fn main() {
    read_int();
    let figures = read_ints();

    if figures.windows(2).any(|pair| pair[0] * pair[1] == 6) {
        println!("Infinite");

        return;
    }

    let points: i64 = figures.windows(2).map(|pair| if pair[0] * pair[1] == 2 { 3 } else { 4 }).sum();
    let common = figures.windows(3).filter(|three| **three == [3, 1, 2]).count() as i64;
    println!("Finite\n{}", points - common);
}
