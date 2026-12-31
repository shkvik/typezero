use shared::read_pair;

fn main() {
    let (size, modulo) = read_pair();
    let size = size as usize;
    let mut blocks = vec![0];
    let mut diagonals = vec![0; 2 * size + 2];
    let mut sums = vec![0; size + 2];
    let mut two = 1;

    for length in 1..=size {
        if length >= 2 {
            let place = length - 2;
            let before = if place > 0 { sums[place - 1] } else { 0 };
            sums[place] = (before + diagonals[place]) % modulo;
        }

        let mut broken = 0;

        for last in 1..=length.saturating_sub(2) / 2 {
            let own = blocks[last] * sums[length - 2 * last - 1] % modulo;
            broken += own;
            diagonals[length + last] += own;
        }
        if length > 2 {
            two = two * 2 % modulo;
        }

        let own = (two - broken).rem_euclid(modulo);
        blocks.push(own);
        diagonals[2 * length] += own;
    }

    println!("{}", blocks[size]);
}
