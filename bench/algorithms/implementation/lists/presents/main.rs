use shared::{read_int, read_ints};

fn main() {
    let size = read_int();
    let givers = read_ints();

    for friend in 1..=size {
        print!("{} ", givers.iter().position(|giver| *giver == friend).unwrap() + 1);
    }

    println!();
}
