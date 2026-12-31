use shared::read_pair;

fn main() {
    let (size, parts) = read_pair();
    let mut counts = vec![0; parts as usize];

    for rest in 0..parts {
        let extra = rest != 0 && rest <= size % parts;
        counts[(rest * rest % parts) as usize] += size / parts + extra as i64;
    }

    let parts = parts as usize;
    let pairs: i64 = (0..parts).map(|rest| counts[rest] * counts[(parts - rest) % parts]).sum();
    println!("{pairs}");
}
