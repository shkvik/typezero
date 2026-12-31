use shared::{read_int, read_ints};

fn main() {
    let size = read_int() as usize;
    let middle = size / 2;
    let mut sum = 0;

    for row in 0..size {
        for (column, value) in read_ints().iter().enumerate() {
            if row == column || row + column == size - 1 || row == middle || column == middle {
                sum += value;
            }
        }
    }

    println!("{sum}");
}
