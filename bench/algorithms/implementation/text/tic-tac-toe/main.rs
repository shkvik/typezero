use shared::{read_pair, read_text};

type Field = Vec<Vec<char>>;

/// Puts "!" on the free cells of a part of the field; false if there are none.
fn mark(field: &mut Field, rows: std::ops::Range<usize>, columns: std::ops::Range<usize>) -> bool {
    let mut has_place = false;

    for row in rows {
        for cell in &mut field[row][columns.clone()] {
            if *cell == '.' {
                *cell = '!';
                has_place = true;
            }
        }
    }

    has_place
}

fn main() {
    let mut field = Field::new();

    while field.len() < 9 {
        let line: Vec<char> = read_text().chars().filter(|cell| *cell != ' ').collect();

        if !line.is_empty() {
            field.push(line);
        }
    }

    let (x, y) = read_pair();
    let row = (x as usize - 1) % 3 * 3;
    let column = (y as usize - 1) % 3 * 3;

    if !mark(&mut field, row..row + 3, column..column + 3) {
        mark(&mut field, 0..9, 0..9);
    }

    for (index, line) in field.iter().enumerate() {
        if index % 3 == 0 && index > 0 {
            println!();
        }

        let parts: Vec<String> = line.chunks(3).map(|part| part.iter().collect()).collect();
        println!("{}", parts.join(" "));
    }
}
