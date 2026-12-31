use shared::read_triple;

fn square(side: i64, x: i64, y: i64) -> i64 {
    if y % side == 0 {
        return -1;
    }

    let row = y / side;

    if row < 2 || row % 2 == 1 {
        let before = if row < 2 { row } else { 4 + (row - 3) / 2 * 3 };

        return if 2 * x.abs() < side { before + 1 } else { -1 };
    }
    if x == 0 || x.abs() >= side {
        return -1;
    }

    2 + (row - 2) / 2 * 3 + if x < 0 { 1 } else { 2 }
}

fn main() {
    let (side, x, y) = read_triple();
    println!("{}", square(side, x, y));
}
