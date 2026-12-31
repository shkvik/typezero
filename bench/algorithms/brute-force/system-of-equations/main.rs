use shared::read_pair;

fn main() {
    let (first, second) = read_pair();
    let pairs = (0..=first).take_while(|a| a * a <= first).filter(|a| {
        let b = first - a * a;
        a + b * b == second
    });

    println!("{}", pairs.count());
}
