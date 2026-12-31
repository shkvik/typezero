use shared::read_triple;

fn main() {
    let (a, b, c) = read_triple();
    let (a, b, c) = (a as usize, b as usize, c as usize);
    let most = a * b * c;
    let mut divisors = vec![0i64; most + 1];

    for divisor in 1..=most {
        for number in (divisor..=most).step_by(divisor) {
            divisors[number] += 1;
        }
    }

    let mut sum = 0;

    for i in 1..=a {
        for j in 1..=b {
            for k in 1..=c {
                sum += divisors[i * j * k];
            }
        }
    }

    println!("{}", sum % (1 << 30));
}
