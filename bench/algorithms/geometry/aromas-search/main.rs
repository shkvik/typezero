use shared::{read_ints, read_triple};

const FAR: i64 = 40_000_000_000_000_000;

type Node = (i64, i64);

fn distance(one: Node, other: Node) -> i64 {
    (one.0 - other.0).abs() + (one.1 - other.1).abs()
}

fn main() {
    let numbers = read_ints();
    let (start_x, start_y, time) = read_triple();
    let mut nodes: Vec<Node> = Vec::new();
    let (mut x, mut y) = (numbers[0], numbers[1]);

    while x <= FAR && y <= FAR {
        nodes.push((x, y));
        x = x * numbers[2] + numbers[4];
        y = y * numbers[3] + numbers[5];
    }

    let start = (start_x, start_y);
    let mut best = 0;

    for from in 0..nodes.len() {
        for to in from..nodes.len() {
            let near = distance(start, nodes[from]).min(distance(start, nodes[to]));

            if near + distance(nodes[from], nodes[to]) <= time {
                best = best.max(to - from + 1);
            }
        }
    }

    println!("{best}");
}
