use shared::read_pair;

fn main() {
    let (red, blue) = read_pair();
    let all = red + blue;
    let (mut red_side, mut blue_side) = (1, 1);
    let mut least = 0;
    let mut side = 1;

    while side * side <= all {
        if red % side == 0 {
            red_side = side;
        }
        if blue % side == 0 {
            blue_side = side;
        }

        let other = all / side;

        if all % side == 0 && (red <= other * red_side || blue <= other * blue_side) {
            least = 2 * (side + other);
        }

        side += 1;
    }

    println!("{least}");
}
