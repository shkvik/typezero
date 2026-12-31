use shared::read_triple;

fn main() {
    let (size, row, column) = read_triple();
    let middle = [size / 2, size / 2 + 1];
    println!("{}", if middle.contains(&row) && middle.contains(&column) { "NO" } else { "YES" });
}
