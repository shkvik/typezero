use shared::read_text;

const STEPS: [(i64, i64); 4] = [(0, 1), (1, 0), (1, 1), (1, -1)];

fn main() {
    let field: Vec<Vec<u8>> = (0..4).map(|_| read_text().into_bytes()).collect();
    let cell = |row: i64, column: i64| field.get(row as usize)?.get(column as usize).copied();
    let mut can_win = false;

    for row in 0..4 {
        for column in 0..4 {
            for (step_row, step_column) in STEPS {
                let line: Vec<u8> = (0..3)
                    .filter_map(|index| cell(row + index * step_row, column + index * step_column))
                    .collect();
                let crosses = line.iter().filter(|letter| **letter == b'x').count();
                can_win |= crosses == 2 && line.contains(&b'.');
            }
        }
    }

    println!("{}", if can_win { "YES" } else { "NO" });
}
