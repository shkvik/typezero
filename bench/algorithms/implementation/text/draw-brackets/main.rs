use shared::{read_int, read_text};

fn main() {
    read_int();
    let brackets = read_text().into_bytes();
    let mut level = 0;
    let mut deepest = 0;

    for bracket in &brackets {
        level += if *bracket == b'[' { 1 } else { -1 };
        deepest = deepest.max(level);
    }

    let last = 2 * deepest;
    let mut field = vec![vec![b' '; 4 * brackets.len()]; last as usize + 1];
    let mut column = 0;
    level = 0;

    for (index, bracket) in brackets.iter().enumerate() {
        let is_open = *bracket == b'[';

        if !is_open {
            level -= 1;
        }

        let side = if is_open { column + 1 } else { column - 1 };

        for row in level..=last - level {
            let line = &mut field[row as usize];
            line[column] = b'|';

            if row == level || row == last - level {
                line[column] = b'+';
                line[side] = b'-';
            }
        }
        if is_open {
            level += 1;
        }

        column += if is_open && brackets[index + 1] == b']' { 4 } else { 1 };
    }

    for line in field {
        println!("{}", String::from_utf8(line).unwrap().trim_end());
    }
}
