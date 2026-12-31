use shared::read_pair;

fn main() {
    let (rows, columns) = read_pair();
    let width = columns as usize;

    for row in 0..rows {
        match row % 4 {
            1 => println!("{:.>width$}", "#"),
            3 => println!("{:.<width$}", "#"),
            _ => println!("{}", "#".repeat(width)),
        }
    }
}
