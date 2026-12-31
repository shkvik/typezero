use shared::read_int;

fn main() {
    let visits = read_int();
    let a = read_int();
    let b = read_int();
    let c = read_int();
    println!("{}", if visits == 1 { 0 } else { a.min(b) + (visits - 2) * a.min(b).min(c) });
}
