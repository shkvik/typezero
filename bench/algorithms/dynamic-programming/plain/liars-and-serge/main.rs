use shared::read_pair;

const MODULO: i64 = 777_777_777;

fn main() {
    let (people, liars) = read_pair();
    let people = people as usize;
    let mut choose = vec![vec![0; people + 1]; people + 1];

    for row in 0..=people {
        choose[row][0] = 1;

        for taken in 1..=row {
            choose[row][taken] = (choose[row - 1][taken - 1] + choose[row - 1][taken]) % MODULO;
        }
    }

    // The ways by the people who have answered and by the liars among them.
    let mut ways = vec![vec![0; people + 1]; people + 1];
    ways[0][0] = 1;

    for answer in 1..=people {
        let mut next = vec![vec![0; people + 1]; people + 1];

        for used in 0..=people {
            for lying in 0..=used {
                let count = ways[used][lying];

                if count == 0 {
                    continue;
                }

                for said in 0..=people - used {
                    let goal = &mut next[used + said][lying + if said == answer { 0 } else { said }];
                    *goal = (*goal + count * choose[people - used][said]) % MODULO;
                }
            }
        }

        ways = next;
    }

    println!("{}", ways[people][liars as usize]);
}
