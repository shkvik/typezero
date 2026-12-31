use shared::read_int;

fn main() {
    let count = read_int();
    let mut last = -1_000_000;

    for scooter in 1..=count {
        last = (read_int() - scooter).max(last + 1);
        println!("{last}");
    }
}
