use shared::read_pair;

fn main() {
    let (vertices, edges) = read_pair();
    let mut busy = 0;

    while busy * (busy - 1) / 2 < edges {
        busy += 1;
    }

    println!("{} {}", 0.max(vertices - 2 * edges), vertices - busy);
}
