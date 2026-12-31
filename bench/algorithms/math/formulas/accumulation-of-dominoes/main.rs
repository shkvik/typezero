use shared::read_pair;

fn main() {
    let (rows, columns) = read_pair();
    println!("{}", if columns == 1 { rows - 1 } else { rows * (columns - 1) });
}
