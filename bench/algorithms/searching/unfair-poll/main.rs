use shared::read_ints;

fn main() {
    let numbers = read_ints();
    let (rows, columns, questions) = (numbers[0], numbers[1], numbers[2]);
    let order: Vec<i64> = (0..rows).chain((1..rows - 1).rev()).collect();
    let period = order.len() as i64 * columns;
    let mut counts = vec![0; (rows * columns) as usize];
    let mut left = questions % period;

    for row in order {
        for column in 0..columns {
            counts[(row * columns + column) as usize] += questions / period + (left > 0) as i64;
            left -= 1;
        }
    }

    let own = counts[((numbers[3] - 1) * columns + numbers[4] - 1) as usize];
    println!("{} {} {}", counts.iter().max().unwrap(), counts.iter().min().unwrap(), own);
}
