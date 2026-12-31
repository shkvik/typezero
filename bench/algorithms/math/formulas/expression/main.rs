use shared::read_int;

fn main() {
    let a = read_int();
    let b = read_int();
    let c = read_int();
    println!("{}", (a + b + c).max(a * b * c).max((a + b) * c).max(a * (b + c)));
}
