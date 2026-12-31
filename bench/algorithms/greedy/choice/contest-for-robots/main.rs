use shared::{read_int, read_ints};

fn main() {
    read_int();
    let first = read_ints();
    let second = read_ints();
    let better = first.iter().zip(&second).filter(|(own, other)| own > other).count();
    let worse = first.iter().zip(&second).filter(|(own, other)| own < other).count();

    if better > 0 {
        println!("{}", worse / better + 1);
    } else {
        println!("-1");
    }
}
