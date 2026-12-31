use shared::read_pair;

fn main() {
    let (size, modulo) = read_pair();
    let size = size as usize;
    let middle = size * (size - 1) / 2 + size;
    let width = 2 * middle + 1;
    // The pairs of permutations by the difference of their inversions; the middle is no difference.
    let mut counts = vec![0; width];
    let mut answer = 0;
    counts[middle] = 1 % modulo;

    for length in 2..=size {
        let reach = (length - 1) * (length - 2) / 2;
        let most = length * (length - 1) / 2;
        let mut above = 0;
        let mut sum = 0;

        for gap in (1..=reach).rev() {
            if gap < length {
                sum = (sum + (length - gap) as i64 * above) % modulo;
            }

            above = (above + counts[middle + gap]) % modulo;
        }

        answer = (answer * length as i64 + sum) % modulo;
        let mut first = vec![0; width];
        let mut window = 0;

        for place in middle - reach..=middle + most {
            window = (window + counts[place] - counts[place - length] + modulo) % modulo;
            first[place] = window;
        }

        let mut next = vec![0; width];
        window = 0;

        for place in (middle - most..=middle + most).rev() {
            let last = if place + length < width { first[place + length] } else { 0 };
            window = (window + first[place] - last + modulo) % modulo;
            next[place] = window;
        }

        counts = next;
    }

    println!("{answer}");
}
