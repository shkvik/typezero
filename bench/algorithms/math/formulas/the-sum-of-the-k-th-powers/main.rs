use shared::{power, read_pair, Factorials};

const MODULO: i64 = 1_000_000_007;

fn main() {
    let (last, degree) = read_pair();
    let size = degree + 2;
    let count = size as usize;
    let mut smallest = vec![0; count + 1];
    let mut powers = vec![if degree == 0 { 1 } else { 0 }, 1];

    for number in 2..=count {
        if smallest[number] == 0 {
            powers.push(power(number as i64, degree, MODULO));

            for multiple in (number..=count).step_by(number) {
                if smallest[multiple] == 0 {
                    smallest[multiple] = number;
                }
            }
        } else {
            let factor: usize = smallest[number];
            powers.push(powers[factor] * powers[number / factor] % MODULO);
        }
    }

    let mut sums = vec![0];

    for number in 1..=count {
        sums.push((sums[number - 1] + powers[number]) % MODULO);
    }
    if last <= size {
        println!("{}", sums[last as usize]);

        return;
    }

    let factorials = Factorials::new(size, MODULO);
    let product = (0..=size).fold(1, |product, number| product * (last - number) % MODULO);
    let mut answer = 0;

    for index in 1..=size {
        let under = factorials.of(index) * factorials.of(size - index) % MODULO;
        let near = under * (last - index) % MODULO;
        let share = sums[index as usize] * power(near, MODULO - 2, MODULO) % MODULO;
        answer += if (size - index) % 2 == 0 { share } else { MODULO - share };
    }

    println!("{}", answer % MODULO * product % MODULO);
}
