use shared::read_text;

/// The words: top, left, middle, center, right and low.
fn crossword(words: &[&[u8]]) -> Option<String> {
    let [top, left, middle, center, right, low] = words else {
        return None;
    };

    let row = left.len() - 1;
    let column = top.len() - 1;

    if middle.len() != column + low.len() || center.len() != row + right.len() {
        return None;
    }

    let mut field = vec![vec![b'.'; middle.len()]; center.len()];
    let places = [
        (top, 0, 0, false),
        (left, 0, 0, true),
        (middle, row, 0, false),
        (center, 0, column, true),
        (right, row, middle.len() - 1, true),
        (low, center.len() - 1, column, false),
    ];

    for (word, y, x, is_down) in places {
        for (index, letter) in word.iter().enumerate() {
            let cell = if is_down { &mut field[y + index][x] } else { &mut field[y][x + index] };

            if *cell != b'.' && *cell != *letter {
                return None;
            }

            *cell = *letter;
        }
    }

    let lines: Vec<String> = field.into_iter().map(|line| String::from_utf8(line).unwrap()).collect();
    Some(lines.join("\n"))
}

fn arrange<'a>(words: &'a [Vec<u8>], order: &mut Vec<usize>, found: &mut Vec<String>) {
    if order.len() == 6 {
        let chosen: Vec<&'a [u8]> = order.iter().map(|index| words[*index].as_slice()).collect();
        found.extend(crossword(&chosen));

        return;
    }

    for index in 0..6 {
        if !order.contains(&index) {
            order.push(index);
            arrange(words, order, found);
            order.pop();
        }
    }
}

fn main() {
    let words: Vec<Vec<u8>> = (0..6).map(|_| read_text().into_bytes()).collect();
    let mut found = Vec::new();
    arrange(&words, &mut Vec::new(), &mut found);
    println!("{}", found.iter().min().map_or("Impossible", |text| text.as_str()));
}
