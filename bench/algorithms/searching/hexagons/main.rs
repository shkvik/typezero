use shared::read_int;

fn main() {
    let moves = read_int();
    let mut low = 0;
    let mut high = 1_000_000_000;

    while low < high {
        let ring = (low + high + 1) / 2;

        if 3 * ring * (ring + 1) <= moves {
            low = ring;
        } else {
            high = ring - 1;
        }
    }

    let ring = low + 1;
    let mut left = moves - 3 * low * (low + 1);
    let (mut x, mut y) = (2 * low, 0);
    let legs = [
        (1, 2, 1),
        (-1, 2, ring - 1),
        (-2, 0, ring),
        (-1, -2, ring),
        (1, -2, ring),
        (2, 0, ring),
        (1, 2, ring),
    ];

    for (dx, dy, steps) in legs {
        let taken = left.min(steps);
        x += dx * taken;
        y += dy * taken;
        left -= taken;
    }

    println!("{x} {y}");
}
