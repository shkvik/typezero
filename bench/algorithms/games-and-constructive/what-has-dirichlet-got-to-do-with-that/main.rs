use shared::read_triple;

#[derive(Clone, Copy, PartialEq)]
enum Outcome {
    Loses,
    Wins,
    Draws,
}

/// If there are too many ways to put the items into the boxes.
fn is_over(limit: i64, boxes: i64, items: i64) -> bool {
    let mut ways = 1;
    (0..items).any(|_| {
        ways *= boxes;
        ways >= limit
    })
}

/// The outcome when only items can be put: the game goes on until the ways are over.
fn last_line(limit: i64, boxes: i64) -> Outcome {
    if (limit - boxes - 1) % 2 == 0 {
        Outcome::Loses
    } else {
        Outcome::Wins
    }
}

fn outcome(limit: i64, boxes: i64, items: i64) -> Outcome {
    if items == 1 && is_over(limit, boxes, 2) {
        return last_line(limit, boxes);
    }

    let most = (boxes..).find(|boxes| is_over(limit, *boxes, 2)).unwrap();
    // The outcomes for so many boxes, first with one item more and then with the own items; none if the game is over.
    let mut below = vec![None; most as usize + 2];

    for own in (items..=30).rev() {
        let mut row = vec![None; most as usize + 2];

        for boxes in (boxes..=most).rev().filter(|boxes| !is_over(limit, *boxes, own)) {
            let next = [row[boxes as usize + 1], below[boxes as usize]];
            row[boxes as usize] = Some(if boxes == 1 && is_over(limit, 2, own) {
                Outcome::Draws
            } else if own == 1 && boxes == most {
                last_line(limit, boxes)
            } else if next.contains(&Some(Outcome::Loses)) {
                Outcome::Wins
            } else if next.contains(&Some(Outcome::Draws)) {
                Outcome::Draws
            } else {
                Outcome::Loses
            });
        }

        below = row;
    }

    below[boxes as usize].unwrap()
}

fn main() {
    let (boxes, items, limit) = read_triple();
    let name = match outcome(limit, boxes, items) {
        Outcome::Draws => "Missing",
        Outcome::Wins => "Masha",
        Outcome::Loses => "Stas",
    };

    println!("{name}");
}
