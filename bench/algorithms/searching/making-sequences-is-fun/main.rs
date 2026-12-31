use shared::read_triple;

fn main() {
    let (money, start, price) = read_triple();
    let mut left = money / price;
    let mut number = start;
    let mut length = 0;

    loop {
        let digits = number.to_string().len();
        let next = 10i64.pow(digits as u32);
        let count = (next - number).min(left / digits as i64);
        length += count;
        left -= count * digits as i64;

        if number + count < next {
            break;
        }

        number = next;
    }

    println!("{length}");
}
