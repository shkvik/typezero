use shared::{read_int, read_ints};

fn main() {
    read_int();
    let mut columns = read_ints();
    columns.sort();
    let words: Vec<String> = columns.iter().map(|column| column.to_string()).collect();
    println!("{}", words.join(" "));
}
