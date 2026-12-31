use shared::read_pair;

fn main() {
    let (order, mut rest) = read_pair();
    let (mut x, mut y) = (0, 0);
    let mut side = 1;

    for _ in 0..order {
        let right = rest / 2 % 2;
        let up = (rest ^ right) & 1;

        if up == 0 {
            if right == 1 {
                (x, y) = (side - 1 - x, side - 1 - y);
            }

            (x, y) = (y, x);
        }

        x += side * right;
        y += side * up;
        rest /= 4;
        side *= 2;
    }

    println!("{x} {y}");
}
