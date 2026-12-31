use shared::read_int;

fn main() {
    let last = read_int() as usize;
    let mut largest = vec![0; last + 1];

    for factor in 2..=last {
        if largest[factor] == 0 {
            for multiple in (2 * factor..=last).step_by(factor) {
                largest[multiple] = factor;
            }
        }
    }

    let best = (last - largest[last] + 1..=last)
        .filter(|middle| largest[*middle] > 0)
        .map(|middle| middle - largest[middle] + 1)
        .min();
    println!("{}", best.unwrap());
}
