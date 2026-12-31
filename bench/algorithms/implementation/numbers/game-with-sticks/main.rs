use shared::read_pair;

fn main() {
    let (rows, columns) = read_pair();
    println!("{}", if rows.min(columns) % 2 == 1 { "Akshat" } else { "Malvika" });
}
