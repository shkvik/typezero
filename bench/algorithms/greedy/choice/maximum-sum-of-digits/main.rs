use shared::read_int;

fn digit_sum(value: i64) -> i64 {
    value.to_string().bytes().map(|digit| (digit - b'0') as i64).sum()
}

fn main() {
    let number = read_int();
    let mut nines = 0;

    while nines * 10 + 9 <= number {
        nines = nines * 10 + 9;
    }

    println!("{}", digit_sum(nines) + digit_sum(number - nines));
}
