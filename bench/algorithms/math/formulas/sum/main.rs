use shared::read_pair;

fn main() {
    let (mut one, mut other) = read_pair();
    let largest = format!("{one}{other}").bytes().map(|digit| (digit - b'0') as i64).max().unwrap();
    let base = (largest + 1).max(2);
    let mut length = 0;
    let mut carry = 0;

    while one > 0 || other > 0 || carry > 0 {
        let sum = one % 10 + other % 10 + carry;
        carry = if sum >= base { 1 } else { 0 };
        one /= 10;
        other /= 10;
        length += 1;
    }

    println!("{length}");
}
