use shared::read_int;

fn main() {
    let size = read_int();
    println!("{}", (2..size).map(|vertex| vertex * (vertex + 1)).sum::<i64>());
}
