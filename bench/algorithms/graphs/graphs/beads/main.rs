use shared::read_pair;

const FREE: i64 = -1;

/// The ways to fill the free beads so that the row is above neither its turned nor its inverted form.
fn strings(beads: &[i64]) -> i64 {
    let size = beads.len();
    let mut ways = [1; 4];

    for place in (0..size.div_ceil(2)).rev() {
        let other = size - 1 - place;
        let mut next = [0; 4];

        for (state, own) in next.iter_mut().enumerate() {
            for (left, right) in [(0, 0), (0, 1), (1, 0), (1, 1)] {
                let (is_less, is_less_turned) = (state >= 2, state % 2 == 1);
                let is_free = [(place, left), (other, right)]
                    .iter()
                    .all(|(at, bead)| [FREE, *bead].contains(&beads[*at]));
                let is_right = (is_less || left <= right) && (is_less_turned || left <= 1 - right);

                if is_free && is_right && (place < other || left == right) {
                    let less = (is_less || left < right) as usize;
                    let turned = (is_less_turned || left < 1 - right) as usize;
                    *own += ways[less * 2 + turned];
                }
            }
        }

        ways = next;
    }

    ways[0]
}

fn main() {
    let (size, index) = read_pair();
    let mut beads = vec![FREE; size as usize];
    let mut rank = index + 1;
    beads[0] = 0;

    if strings(&beads) < rank {
        println!("-1");

        return;
    }

    for place in 1..beads.len() {
        beads[place] = 0;
        let own = strings(&beads);

        if own < rank {
            rank -= own;
            beads[place] = 1;
        }
    }

    println!("{}", beads.iter().map(i64::to_string).collect::<String>());
}
