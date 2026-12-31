use shared::read_int;

fn common(a: i64, b: i64) -> i64 {
    if b == 0 {
        a
    } else {
        common(b, a % b)
    }
}

fn main() {
    let size = read_int();
    let mut numbers: Vec<i64> = (1..size).filter(|number| common(*number, size) == 1).collect();
    let product = numbers.iter().fold(1, |product, number| product * number % size);
    numbers.retain(|number| product == 1 || *number != product);
    let texts: Vec<String> = numbers.iter().map(|number| number.to_string()).collect();
    println!("{}\n{}", texts.len(), texts.join(" "));
}
