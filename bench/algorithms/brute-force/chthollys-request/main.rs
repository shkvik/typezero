use shared::read_pair;

fn main() {
    let (count, modulo) = read_pair();
    let mut sum = 0;

    for half in 1..=count {
        let mut value = half;
        let mut left = half;

        while left > 0 {
            value = value * 10 + left % 10;
            left /= 10;
        }

        sum += value;
    }

    println!("{}", sum % modulo);
}
