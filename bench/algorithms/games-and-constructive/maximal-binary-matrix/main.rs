use shared::read_pair;

fn main() {
    let (size, ones) = read_pair();
    let size = size as usize;
    let mut matrix = vec![vec![0; size]; size];
    let mut left = ones;

    for row in 0..size {
        for column in row..size {
            let price = if row == column { 1 } else { 2 };

            if left >= price {
                matrix[row][column] = 1;
                matrix[column][row] = 1;
                left -= price;
            }
        }
    }
    if left > 0 {
        println!("-1");

        return;
    }

    for line in &matrix {
        println!("{}", line.iter().map(|cell| cell.to_string()).collect::<Vec<_>>().join(" "));
    }
}
