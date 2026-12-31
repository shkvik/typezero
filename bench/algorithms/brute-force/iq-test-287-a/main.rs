use shared::read_text;

fn main() {
    let rows: Vec<Vec<u8>> = (0..4).map(|_| read_text().into_bytes()).collect();
    let mut passed = false;

    for row in 0..3 {
        for column in 0..3 {
            let square =
                [rows[row][column], rows[row][column + 1], rows[row + 1][column], rows[row + 1][column + 1]];
            passed |= square.iter().filter(|cell| **cell == b'#').count() != 2;
        }
    }

    println!("{}", if passed { "YES" } else { "NO" });
}
