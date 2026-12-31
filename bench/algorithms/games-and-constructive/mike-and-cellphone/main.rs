use shared::{read_int, read_text};

fn main() {
    read_int();
    let place =
        |digit: u8| if digit == b'0' { (3, 1) } else { ((digit as i64 - 49) / 3, (digit as i64 - 49) % 3) };
    let places: Vec<(i64, i64)> = read_text().trim().bytes().map(place).collect();
    let is_key = |row: i64, column: i64| {
        (0..=2).contains(&row) && (0..=2).contains(&column) || row == 3 && column == 1
    };

    let mut numbers = 0;

    for up in -3..=3 {
        for left in -2..=2 {
            numbers += places.iter().all(|(row, column)| is_key(row + up, column + left)) as i64;
        }
    }

    println!("{}", if numbers == 1 { "YES" } else { "NO" });
}
