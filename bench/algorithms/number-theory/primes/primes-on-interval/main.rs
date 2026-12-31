use shared::read_triple;

fn main() {
    let (from, to, needed) = read_triple();
    let (from, to) = (from as usize, to as usize);
    let mut is_prime = vec![true; to + 1];
    let mut sums = vec![0, 0];

    for number in 2..=to {
        sums.push(sums[number - 1] + is_prime[number] as i64);

        if is_prime[number] {
            for other in (number * number..=to).step_by(number) {
                is_prime[other] = false;
            }
        }
    }

    let is_enough = |length: usize| {
        (from..=to + 1 - length).all(|start| sums[start + length - 1] - sums[start - 1] >= needed)
    };

    let mut low = 0;
    let mut high = to + 2 - from;

    while high - low > 1 {
        let middle = (low + high) / 2;

        if is_enough(middle) {
            high = middle;
        } else {
            low = middle;
        }
    }
    if high > to + 1 - from {
        println!("-1");
    } else {
        println!("{high}");
    }
}
