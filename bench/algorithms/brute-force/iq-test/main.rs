use shared::{read_int, read_ints};

fn main() {
    read_int();
    let numbers = read_ints();
    let odd = numbers.iter().filter(|number| **number % 2 == 1).count();
    let wanted = if odd == 1 { 1 } else { 0 };
    println!("{}", numbers.iter().position(|number| number % 2 == wanted).unwrap() + 1);
}
