use shared::read_words;

fn main() {
    let words = read_words();
    let modulo: usize = words[1].parse().unwrap();
    let mut counts = [0; 10];

    for digit in words[0].bytes() {
        counts[(digit - b'0') as usize] += 1;
    }

    // A state is how many of each digit are used, as one number.
    let mut steps = Vec::new();
    let mut states = 1;

    for count in counts {
        steps.push(states);
        states *= count + 1;
    }

    let mut ways = vec![0i64; states * modulo];
    ways[0] = 1;

    for state in 0..states {
        for digit in (state == 0) as usize..10 {
            let step = steps[digit];

            if state / step % (counts[digit] + 1) == counts[digit] {
                continue;
            }

            for rest in 0..modulo {
                ways[(state + step) * modulo + (rest * 10 + digit) % modulo] += ways[state * modulo + rest];
            }
        }
    }

    println!("{}", ways[(states - 1) * modulo]);
}
