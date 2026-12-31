use shared::{read_ints, read_pair};

fn main() {
    let numbers = read_ints();
    let (rows, columns, count, least) = (numbers[0], numbers[1], numbers[2], numbers[3]);
    let violas: Vec<(i64, i64)> = (0..count).map(|_| read_pair()).collect();
    let mut pictures = 0;

    for top in 1..=rows {
        for bottom in top..=rows {
            for left in 1..=columns {
                for right in left..=columns {
                    let is_inside = |(row, column): &&(i64, i64)| {
                        (top..=bottom).contains(row) && (left..=right).contains(column)
                    };

                    if violas.iter().filter(is_inside).count() as i64 >= least {
                        pictures += 1;
                    }
                }
            }
        }
    }

    println!("{pictures}");
}
