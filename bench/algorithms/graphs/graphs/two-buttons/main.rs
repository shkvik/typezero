use shared::read_pair;

fn main() {
    let (start, goal) = read_pair();
    let mut number = goal;
    let mut clicks = 0;

    while number > start {
        number = if number % 2 == 0 { number / 2 } else { number + 1 };
        clicks += 1;
    }

    println!("{}", clicks + start - number);
}
