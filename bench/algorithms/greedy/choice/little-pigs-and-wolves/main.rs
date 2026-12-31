use shared::{read_pair, read_text};

fn main() {
    let (rows, _) = read_pair();
    let grid: Vec<Vec<u8>> = (0..rows).map(|_| read_text().into_bytes()).collect();
    let is_pig = |row: usize, column: usize| grid.get(row).and_then(|line| line.get(column)) == Some(&b'P');
    let mut eaten = 0;

    for (row, line) in grid.iter().enumerate() {
        for (column, cell) in line.iter().enumerate() {
            let has_pig = is_pig(row.wrapping_sub(1), column)
                || is_pig(row + 1, column)
                || is_pig(row, column.wrapping_sub(1))
                || is_pig(row, column + 1);
            if *cell == b'W' && has_pig {
                eaten += 1;
            }
        }
    }

    println!("{eaten}");
}
