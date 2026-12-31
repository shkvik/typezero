use shared::{read_int, read_ints};

const FAR: i64 = 1000;

fn main() {
    read_int();
    let (mut rest, mut contest, mut sport) = (0, FAR, FAR);

    for kind in read_ints() {
        (rest, contest, sport) = (
            rest.min(contest).min(sport) + 1,
            if kind % 2 == 1 { rest.min(sport) } else { FAR },
            if kind >= 2 { rest.min(contest) } else { FAR },
        );
    }

    println!("{}", rest.min(contest).min(sport));
}
