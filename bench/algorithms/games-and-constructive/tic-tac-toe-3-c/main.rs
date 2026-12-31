use shared::read_text;

const LINES: [[usize; 3]; 8] =
    [[0, 1, 2], [3, 4, 5], [6, 7, 8], [0, 3, 6], [1, 4, 7], [2, 5, 8], [0, 4, 8], [2, 4, 6]];

fn main() {
    let grid: Vec<u8> = (0..3).flat_map(|_| read_text().trim().as_bytes().to_vec()).collect();
    let amount = |mark: u8| grid.iter().filter(|cell| **cell == mark).count() as i64;
    let has_line = |mark: u8| LINES.iter().any(|line| line.iter().all(|place| grid[*place] == mark));
    let (crosses, noughts) = (amount(b'X'), amount(b'0'));
    let (is_first, is_second) = (has_line(b'X'), has_line(b'0'));
    let lead = crosses - noughts;
    let verdict = if !(0..=1).contains(&lead) || is_first && lead == 0 || is_second && lead == 1 {
        "illegal"
    } else if is_first {
        "the first player won"
    } else if is_second {
        "the second player won"
    } else if crosses + noughts == 9 {
        "draw"
    } else if lead == 0 {
        "first"
    } else {
        "second"
    };

    println!("{verdict}");
}
