use shared::read_ints;

fn main() {
    let numbers = read_ints();
    let (x1, x2) = (numbers[0], numbers[1]);
    // The moves are turned so that the longer ones go forward.
    let (turn, low, high) =
        if numbers[3] < 0 { (-1, -numbers[3], -numbers[2]) } else { (1, numbers[2], numbers[3]) };
    let gap = (x2 - x1) * turn;

    if gap >= low && gap <= high {
        println!("FIRST\n{x2}");

        return;
    }
    if low <= 0 || gap < 0 {
        println!("DRAW");

        return;
    }

    let rest = gap % (low + high);

    if rest == 0 {
        println!("SECOND");
    } else if rest >= low && rest <= high {
        println!("FIRST\n{}", x1 + rest * turn);
    } else {
        println!("DRAW");
    }
}
