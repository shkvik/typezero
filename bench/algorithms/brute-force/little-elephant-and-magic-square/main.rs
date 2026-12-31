use shared::read_ints;

fn main() {
    let mut lines = [read_ints(), read_ints(), read_ints()];
    let sum = lines.iter().flatten().sum::<i64>() / 2;

    for (index, line) in lines.iter_mut().enumerate() {
        line[index] = sum - line.iter().sum::<i64>();
        println!("{} {} {}", line[0], line[1], line[2]);
    }
}
