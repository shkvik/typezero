use shared::read_ints;

fn main() {
    let presses = [read_ints(), read_ints(), read_ints()];

    for row in 0..3usize {
        let mut line = String::new();

        for column in 0..3usize {
            let mut sum = 0;

            for (other, own) in presses.iter().enumerate() {
                for (place, times) in own.iter().enumerate() {
                    if row.abs_diff(other) + column.abs_diff(place) <= 1 {
                        sum += times;
                    }
                }
            }

            line.push(if sum % 2 == 0 { '1' } else { '0' });
        }

        println!("{line}");
    }
}
