use shared::read_ints;

fn is_right(points: &[i64]) -> bool {
    let squared = |one: usize, other: usize| {
        let (x, y) = (points[2 * one] - points[2 * other], points[2 * one + 1] - points[2 * other + 1]);
        x * x + y * y
    };

    let mut sides = [squared(0, 1), squared(1, 2), squared(0, 2)];
    sides.sort();
    sides[0] > 0 && sides[0] + sides[1] == sides[2]
}

fn main() {
    let mut points = read_ints();

    if is_right(&points) {
        println!("RIGHT");

        return;
    }

    for index in 0..6 {
        for step in [1, -1] {
            points[index] += step;

            if is_right(&points) {
                println!("ALMOST");

                return;
            }

            points[index] -= step;
        }
    }

    println!("NEITHER");
}
