use shared::{read_int, read_pair};

fn painted(rows: i64, columns: i64, layer: i64) -> i64 {
    let height = rows - 2 * layer;
    let width = columns - 2 * layer;

    if height > 0 && width > 0 {
        (height * width + 1) / 2
    } else {
        0
    }
}

fn main() {
    let (rows, columns) = read_pair();
    let times = read_int();
    println!("{}", painted(rows, columns, times - 1) - painted(rows, columns, times));
}
