use shared::{read_text, read_triple};

const FAR: usize = 1_000_000;

fn main() {
    let (wagons, start, controller) = read_triple();
    let mut step = if read_text().trim() == "to head" { -1 } else { 1 };
    let line = read_text();
    let states = line.trim().as_bytes();
    let mut places = vec![controller];

    for minute in 0..states.len() {
        let place = places[minute] + step;
        places.push(place);

        if place == 1 || place == wagons {
            step = -step;
        }
    }

    // The latest minute when the stowaway from each wagon is caught.
    let wagons = wagons as usize;
    let mut latest = vec![FAR; wagons + 1];

    for minute in (0..states.len()).rev() {
        let (before, after) = (places[minute] as usize, places[minute + 1] as usize);
        let mut next = vec![0; wagons + 1];

        for own in 1..=wagons {
            next[own] = if states[minute] == b'0' {
                let goals = own.max(2) - 1..=wagons.min(own + 1);
                goals
                    .map(|goal| if goal == before || goal == after { minute + 1 } else { latest[goal] })
                    .max()
                    .unwrap()
            } else if minute == states.len() - 1 {
                FAR
            } else {
                (1..=wagons).filter(|goal| *goal != after).map(|goal| latest[goal]).max().unwrap()
            };
        }

        latest = next;
    }

    match latest[start as usize] {
        FAR => println!("Stowaway"),
        caught => println!("Controller {caught}"),
    }
}
