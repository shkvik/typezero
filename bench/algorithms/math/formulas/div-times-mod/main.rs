use shared::read_pair;

fn main() {
    let (product, base) = read_pair();
    let mut best = product * base + 1;

    for rest in 1..base {
        if product % rest == 0 {
            best = best.min(product / rest * base + rest);
        }
    }

    println!("{best}");
}
