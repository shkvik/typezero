use shared::read_int;

fn main() {
    let pairs = read_int();
    let mut nodes = vec![0];

    for count in 1..=pairs {
        let mut best = 2 * count;
        let mut size = 2;

        while size * (size - 1) / 2 <= count {
            best = best.min(nodes[(count - size * (size - 1) / 2) as usize] + size);
            size += 1;
        }

        nodes.push(best);
    }

    let least = nodes[pairs as usize];
    println!("{least} {}", least * (least - 1) / 2 - pairs);
}
