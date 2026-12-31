use shared::read_int;

fn main() {
    let stones = read_int();
    println!("{}", stones / 3 * 2 + (stones % 3).min(1));
}
