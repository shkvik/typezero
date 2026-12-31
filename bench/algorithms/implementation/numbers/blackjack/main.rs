use shared::read_int;

fn main() {
    let suits = match read_int() - 10 {
        10 => 15,
        1..=11 => 4,
        _ => 0,
    };

    println!("{suits}");
}
