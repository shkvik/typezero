use shared::read_pair;

fn main() {
    let goal = read_pair();
    let mut place = (0, 0);
    let mut turns = 0;

    if goal == place {
        println!("0");

        return;
    }

    loop {
        let (x, y) = [(1, 0), (0, 1), (-1, 0), (0, -1)][turns % 4];

        for _ in 0..turns / 2 + 1 {
            place = (place.0 + x, place.1 + y);

            if place == goal {
                println!("{turns}");

                return;
            }
        }

        turns += 1;
    }
}
